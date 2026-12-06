package com.vrtherapy.util;

import com.vrtherapy.exception.DatabaseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Locale;
import java.util.Properties;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.locks.ReentrantLock;

/**
 * Thread-safe Singleton JDBC Connection Manager implementing a bounded connection pool
 * backed by an {@link ArrayBlockingQueue} and guarded by a {@link ReentrantLock}.
 *
 * <p>Architectural Responsibilities:</p>
 * <ul>
 *   <li>Loads database configuration from {@code db.properties} (or system/environment overrides
 *       {@code vr.db.mode} / {@code VR_DB_MODE}, {@code vr.db.url} / {@code VR_DB_URL},
 *       {@code vr.db.user} / {@code VR_DB_USER}, {@code vr.db.password} / {@code VR_DB_PASSWORD},
 *       {@code vr.db.autoFallback} / {@code VR_DB_AUTO_FALLBACK}) without embedding hard-coded database credentials.</li>
 *   <li>Uses MySQL 8 ({@code db.mode=mysql}) as the primary default, with automatic fallback
 *       ({@code db.autoFallback=true}) to embedded H2 ({@code db.mode=embedded}) when MySQL credentials
 *       are still placeholders or a local MySQL server is unavailable.</li>
 *   <li>Manages connection borrowing, liveness validation, pool growth up to {@code pool.maxSize},
 *       deterministic connection return via {@link #releaseConnection(Connection)}, and
 *       atomic multi-statement transactions via {@link #executeTransaction(TransactionCallback)}.</li>
 *   <li>Bootstraps {@code schema.sql} and {@code seed.sql} automatically when core tables are absent.</li>
 * </ul>
 */
public class ConnectionManager {

    private static final Logger logger = LoggerFactory.getLogger(ConnectionManager.class);
    private static volatile ConnectionManager instance;
    private static final Object LOCK = new Object();

    private static final String DEFAULT_EMBEDDED_DRIVER = "org.h2.Driver";
    private static final String DEFAULT_EMBEDDED_URL =
            "jdbc:h2:mem:vrtherapy_db;MODE=MySQL;DATABASE_TO_LOWER=TRUE;CASE_INSENSITIVE_IDENTIFIERS=TRUE;DB_CLOSE_DELAY=-1";

    private final Properties props = new Properties();
    private final BlockingQueue<Connection> pool;
    private final AtomicInteger totalAllocatedConnections = new AtomicInteger(0);
    private final ReentrantLock poolLock = new ReentrantLock();

    private String dbMode;
    private String dbDriver;
    private String dbUrl;
    private String dbUser;
    private String dbPassword;
    private boolean autoFallback = true;
    private boolean fallbackActive = false;
    private String fallbackReason;
    private int initialSize = 5;
    private int maxSize = 20;
    private long connectionTimeoutMs = 5000;
    private volatile boolean isShutdown = false;

    private ConnectionManager() {
        loadConfiguration();
        this.pool = new ArrayBlockingQueue<>(maxSize);
        initializeWithFallbackSupport();
        bootstrapDatabaseIfNecessary();
    }

    /**
     * Retrieves the thread-safe Singleton {@link ConnectionManager} instance using
     * double-checked locking.
     *
     * @return singleton ConnectionManager instance
     */
    public static ConnectionManager getInstance() {
        if (instance == null) {
            synchronized (LOCK) {
                if (instance == null) {
                    instance = new ConnectionManager();
                }
            }
        }
        return instance;
    }

    /**
     * Loads JDBC configuration from external {@code db.properties} (if present in working directory)
     * or classpath {@code db.properties}, allowing environment variable overrides.
     */
    private void loadConfiguration() {
        boolean loaded = false;
        File externalFile = new File("db.properties");
        if (externalFile.isFile()) {
            try (InputStream in = new FileInputStream(externalFile)) {
                props.load(in);
                loaded = true;
                logger.info("Loaded database configuration from external file: {}", externalFile.getAbsolutePath());
            } catch (IOException e) {
                logger.warn("Could not read external db.properties ({}); falling back to classpath.", e.getMessage());
            }
        }

        if (!loaded) {
            try (InputStream in = getClass().getClassLoader().getResourceAsStream("db.properties")) {
                if (in != null) {
                    props.load(in);
                    loaded = true;
                    logger.info("Loaded db.properties successfully from classpath.");
                } else {
                    logger.warn("db.properties not found on classpath; using embedded H2 fallback settings.");
                }
            } catch (IOException e) {
                throw new DatabaseException("Failed to read db.properties configuration file.", e);
            }
        }

        String sysMode = System.getProperty("vr.db.mode");
        String envMode = System.getenv("VR_DB_MODE");
        this.dbMode = firstNonBlank(sysMode, envMode, props.getProperty("db.mode"), "mysql");
        this.autoFallback = Boolean.parseBoolean(firstNonBlank(
                System.getProperty("vr.db.autoFallback"),
                System.getenv("VR_DB_AUTO_FALLBACK"),
                props.getProperty("db.autoFallback"),
                "true"));

        if ("mysql".equalsIgnoreCase(dbMode)) {
            this.dbDriver = firstNonBlank(
                    props.getProperty("db.mysql.driver"),
                    props.getProperty("db.driver"),
                    "com.mysql.cj.jdbc.Driver");
            this.dbUrl = firstNonBlank(
                    System.getProperty("vr.db.url"),
                    System.getenv("VR_DB_URL"),
                    props.getProperty("db.mysql.url"),
                    props.getProperty("db.url"),
                    null);
            this.dbUser = firstNonBlank(
                    System.getProperty("vr.db.user"),
                    System.getenv("VR_DB_USER"),
                    props.getProperty("db.mysql.user"),
                    props.getProperty("db.username"),
                    props.getProperty("db.user"));
            this.dbPassword = firstNonNull(
                    System.getProperty("vr.db.password"),
                    System.getenv("VR_DB_PASSWORD"),
                    props.getProperty("db.mysql.password"),
                    props.getProperty("db.password"));

            String missingReason = validateMysqlSettings();
            if (missingReason != null) {
                if (autoFallback) {
                    logger.warn("{} Falling back automatically to embedded H2 database so the app starts cleanly.", missingReason);
                    this.fallbackActive = true;
                    this.fallbackReason = missingReason;
                    applyEmbeddedSettings();
                } else {
                    throw new DatabaseException(missingReason);
                }
            }
        } else {
            applyEmbeddedSettings();
        }

        this.initialSize = parseIntProperty("pool.initialSize", 5, 1);
        this.maxSize = Math.max(initialSize, parseIntProperty("pool.maxSize", 20, initialSize));
        this.connectionTimeoutMs = parseLongProperty("pool.connectionTimeoutMs", 5000L, 500L);
        logger.info("Database pool configured in [{}] mode (initialSize={}, maxSize={}, url={}).",
                dbMode, initialSize, maxSize, sanitizeJdbcUrl(dbUrl));
    }

    private String validateMysqlSettings() {
        if (dbUrl == null || dbUrl.isBlank()) {
            return "MySQL mode is enabled, but 'db.mysql.url' is missing in db.properties.";
        }
        if (isPlaceholderOrBlank(dbUser, "your_username", "your_mysql_user")) {
            return "MySQL credentials are not configured in db.properties ('db.mysql.user' is unset/placeholder).";
        }
        if (dbPassword == null || isPlaceholder(dbPassword, "your_password")) {
            return "MySQL credentials are not configured in db.properties ('db.mysql.password' is unset/placeholder).";
        }
        return null;
    }

    private void applyEmbeddedSettings() {
        this.dbMode = "embedded";
        this.dbDriver = firstNonBlank(props.getProperty("db.embedded.driver"), DEFAULT_EMBEDDED_DRIVER);
        this.dbUrl = firstNonBlank(
                System.getProperty("vr.db.url"),
                System.getenv("VR_DB_URL"),
                props.getProperty("db.embedded.url"),
                DEFAULT_EMBEDDED_URL);
        this.dbUser = firstNonNull(
                System.getProperty("vr.db.user"),
                System.getenv("VR_DB_USER"),
                props.getProperty("db.embedded.user"),
                "");
        this.dbPassword = firstNonNull(
                System.getProperty("vr.db.password"),
                System.getenv("VR_DB_PASSWORD"),
                props.getProperty("db.embedded.password"),
                "");
    }

    private void initializeWithFallbackSupport() {
        try {
            initializeDriver();
            initializePool();
        } catch (DatabaseException ex) {
            if ("mysql".equalsIgnoreCase(dbMode) && autoFallback) {
                drainPoolQuietly();
                String reason = "Unable to reach MySQL server (" + ex.getMessage() + ")";
                logger.warn("{}. Automatically falling back to zero-setup embedded H2 database.", reason);
                this.fallbackActive = true;
                this.fallbackReason = reason;
                applyEmbeddedSettings();
                initializeDriver();
                initializePool();
                return;
            }
            throw ex;
        }
    }

    private void drainPoolQuietly() {
        Connection conn;
        while ((conn = pool.poll()) != null) {
            closeQuietly(conn);
        }
        totalAllocatedConnections.set(0);
    }

    private static boolean isPlaceholderOrBlank(String value, String... placeholders) {
        return value == null || value.isBlank() || isPlaceholder(value, placeholders);
    }

    private static boolean isPlaceholder(String value, String... placeholders) {
        String trimmed = value.trim();
        for (String placeholder : placeholders) {
            if (placeholder.equalsIgnoreCase(trimmed)) {
                return true;
            }
        }
        return false;
    }

    private void initializeDriver() {
        try {
            Class.forName(dbDriver);
            logger.info("Registered JDBC driver: {}", dbDriver);
        } catch (ClassNotFoundException e) {
            throw new DatabaseException("Failed to load JDBC driver class: " + dbDriver
                    + ". Verify driver dependency on classpath.", e);
        }
    }

    private void initializePool() {
        poolLock.lock();
        try {
            for (int i = 0; i < initialSize; i++) {
                Connection conn = createNewConnection();
                if (pool.offer(conn)) {
                    totalAllocatedConnections.incrementAndGet();
                } else {
                    closeQuietly(conn);
                }
            }
            logger.info("Connection pool initialized with {} idle connections (max {}).", pool.size(), maxSize);
        } catch (SQLException e) {
            throw new DatabaseException(
                    "Unable to initialize database connection pool in [" + dbMode + "] mode: " + e.getMessage(), e);
        } finally {
            poolLock.unlock();
        }
    }

    private Connection createNewConnection() throws SQLException {
        return DriverManager.getConnection(dbUrl, dbUser, dbPassword);
    }

    /**
     * Borrows a validated {@link Connection} from the pool, growing the pool up to {@code maxSize}
     * or waiting up to {@code pool.connectionTimeoutMs} when all connections are busy.
     *
     * @return open, valid JDBC connection (must be returned via {@link #releaseConnection(Connection)})
     * @throws DatabaseException if the pool is shut down, exhausted, or database connectivity fails
     */
    public Connection getConnection() {
        if (isShutdown) {
            throw new DatabaseException("Cannot borrow connection: JDBC connection pool has been shut down.");
        }
        try {
            Connection conn = pool.poll(500, TimeUnit.MILLISECONDS);
            if (conn != null) {
                if (isConnectionHealthy(conn)) {
                    return conn;
                }
                closeStalePooledConnection(conn);
            }

            poolLock.lock();
            try {
                if (totalAllocatedConnections.get() < maxSize) {
                    Connection newConn = createNewConnection();
                    totalAllocatedConnections.incrementAndGet();
                    return newConn;
                }
            } finally {
                poolLock.unlock();
            }

            conn = pool.poll(connectionTimeoutMs, TimeUnit.MILLISECONDS);
            if (conn == null) {
                throw new DatabaseException("Database connection timeout after " + connectionTimeoutMs
                        + " ms: pool exhausted (" + totalAllocatedConnections.get() + "/" + maxSize + " allocated).");
            }
            if (!isConnectionHealthy(conn)) {
                closeStalePooledConnection(conn);
                Connection replacement = createNewConnection();
                totalAllocatedConnections.incrementAndGet();
                return replacement;
            }
            return conn;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new DatabaseException("Interrupted while waiting for an available database connection.", e);
        } catch (SQLException e) {
            throw new DatabaseException("Failed to acquire JDBC connection in [" + dbMode + "] mode: " + e.getMessage(), e);
        }
    }

    /**
     * Returns a borrowed {@link Connection} back to the connection pool, restoring auto-commit mode.
     * Should always be invoked inside a {@code finally} block by callers.
     *
     * @param connection connection previously borrowed from {@link #getConnection()}
     */
    public void releaseConnection(Connection connection) {
        if (connection == null) {
            return;
        }
        if (isShutdown) {
            closeQuietly(connection);
            return;
        }
        try {
            if (!connection.isClosed()) {
                if (!connection.getAutoCommit()) {
                    connection.setAutoCommit(true);
                }
                boolean returned = pool.offer(connection);
                if (!returned) {
                    closeQuietly(connection);
                    decrementAllocated();
                }
            } else {
                decrementAllocated();
            }
        } catch (SQLException e) {
            logger.warn("Error resetting connection state during release; discarding connection: {}", e.getMessage());
            closeQuietly(connection);
            decrementAllocated();
        }
    }

    /**
     * Executes multi-statement database work inside an explicit ACID transaction boundary,
     * committing on success and rolling back automatically on exception.
     *
     * @param action callback receiving the transactional {@link Connection}
     * @param <T>    return type produced by the callback
     * @return result returned by {@code action}
     * @throws DatabaseException if the callback or commit/rollback fails
     */
    public <T> T executeTransaction(TransactionCallback<T> action) {
        Connection conn = getConnection();
        try {
            conn.setAutoCommit(false);
            T result = action.doInTransaction(conn);
            conn.commit();
            return result;
        } catch (Exception e) {
            try {
                conn.rollback();
                logger.warn("JDBC transaction rolled back due to error: {}", e.getMessage());
            } catch (SQLException rollbackEx) {
                logger.error("Failed to rollback JDBC transaction: {}", rollbackEx.getMessage(), rollbackEx);
            }
            throw new DatabaseException("Transaction execution failed: " + e.getMessage(), e);
        } finally {
            releaseConnection(conn);
        }
    }

    /**
     * Bootstraps {@code schema.sql} and {@code seed.sql} automatically when core schema tables are absent.
     */
    private void bootstrapDatabaseIfNecessary() {
        Connection conn = null;
        try {
            conn = getConnection();
            boolean tablesExist = false;
            try (PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM users");
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    tablesExist = true;
                }
            } catch (SQLException ignored) {
                // Table does not yet exist; proceed to execute schema.sql and seed.sql
            }

            if (!tablesExist) {
                logger.info("Database tables not found. Bootstrapping schema.sql and seed.sql...");
                executeSqlScript(conn, "schema.sql");
                executeSqlScript(conn, "seed.sql");
                logger.info("Database schema and seed records bootstrapped successfully.");
            }
        } catch (Exception e) {
            logger.warn("Notice during database bootstrap check: {}", e.getMessage());
        } finally {
            releaseConnection(conn);
        }
    }

    private void executeSqlScript(Connection conn, String scriptName) {
        try (InputStream in = getClass().getClassLoader().getResourceAsStream(scriptName)) {
            if (in == null) {
                logger.warn("SQL bootstrap script '{}' not found in classpath.", scriptName);
                return;
            }
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = reader.readLine()) != null) {
                    String trimmed = line.trim();
                    if (trimmed.isEmpty() || trimmed.startsWith("--")) {
                        continue;
                    }
                    sb.append(trimmed).append(' ');
                    if (trimmed.endsWith(";")) {
                        String sql = sb.toString();
                        sql = sql.substring(0, sql.length() - 1).trim();
                        String upperSql = sql.toUpperCase(Locale.ROOT);
                        if (!sql.isEmpty()) {
                            // H2 connects directly to its own schema URL and does not accept MySQL CREATE DATABASE / USE syntax
                            if ("embedded".equalsIgnoreCase(dbMode)
                                    && (upperSql.startsWith("CREATE DATABASE") || upperSql.startsWith("USE "))) {
                                sb.setLength(0);
                                continue;
                            }
                            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                                stmt.execute();
                            } catch (SQLException sqlEx) {
                                logger.debug("Bootstrap statement notice ({}): {}", scriptName, sqlEx.getMessage());
                            }
                        }
                        sb.setLength(0);
                    }
                }
            }
        } catch (IOException e) {
            logger.error("Failed to read SQL script '{}': {}", scriptName, e.getMessage(), e);
        }
    }

    /**
     * Gracefully closes all pooled connections during web application shutdown.
     */
    public void shutdown() {
        isShutdown = true;
        poolLock.lock();
        try {
            Connection conn;
            while ((conn = pool.poll()) != null) {
                closeQuietly(conn);
            }
            totalAllocatedConnections.set(0);
            logger.info("JDBC connection pool shut down cleanly.");
        } finally {
            poolLock.unlock();
        }
    }

    /**
     * Returns the configured database mode ({@code embedded} or {@code mysql}).
     */
    public String getPoolMode() {
        return dbMode;
    }

    /**
     * Returns a credential-safe representation of the configured JDBC URL.
     */
    public String getJdbcUrl() {
        return sanitizeJdbcUrl(dbUrl);
    }

    /**
     * Returns the configured baseline connection count created at pool startup.
     */
    public int getInitialPoolSize() {
        return initialSize;
    }

    /**
     * Returns the configured maximum connection pool capacity.
     */
    public int getMaxPoolSize() {
        return maxSize;
    }

    /**
     * Returns the number of idle connections currently waiting in the pool queue.
     */
    public int getAvailablePoolConnections() {
        return pool.size();
    }

    /**
     * Returns the total number of live allocated connections managed by this pool.
     */
    public int getTotalPoolConnections() {
        return totalAllocatedConnections.get();
    }

    /**
     * Returns the number of connections currently checked out and active across callers.
     */
    public int getActiveBorrowedConnections() {
        return Math.max(0, totalAllocatedConnections.get() - pool.size());
    }

    /**
     * Returns whether automatic H2 fallback was triggered instead of connecting to MySQL.
     */
    public boolean isFallbackActive() {
        return fallbackActive;
    }

    /**
     * Returns the reason automatic H2 fallback was activated, or {@code null} when primary mode succeeded.
     */
    public String getFallbackReason() {
        return fallbackReason;
    }

    /**
     * Returns whether the pool has been shut down.
     */
    public boolean isShutdown() {
        return isShutdown;
    }

    private boolean isConnectionHealthy(Connection conn) {
        try {
            return conn != null && !conn.isClosed() && conn.isValid(2);
        } catch (SQLException e) {
            return false;
        }
    }

    private void closeStalePooledConnection(Connection conn) {
        closeQuietly(conn);
        decrementAllocated();
    }

    private void decrementAllocated() {
        totalAllocatedConnections.updateAndGet(val -> Math.max(0, val - 1));
    }

    private void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException ignored) {
                // Ignored during cleanup
            }
        }
    }

    private int parseIntProperty(String key, int defaultValue, int minValue) {
        try {
            int val = Integer.parseInt(props.getProperty(key, String.valueOf(defaultValue)).trim());
            return Math.max(minValue, val);
        } catch (NumberFormatException e) {
            logger.warn("Invalid integer for property '{}'; using default {}.", key, defaultValue);
            return defaultValue;
        }
    }

    private long parseLongProperty(String key, long defaultValue, long minValue) {
        try {
            long val = Long.parseLong(props.getProperty(key, String.valueOf(defaultValue)).trim());
            return Math.max(minValue, val);
        } catch (NumberFormatException e) {
            logger.warn("Invalid long for property '{}'; using default {}.", key, defaultValue);
            return defaultValue;
        }
    }

    private static String firstNonBlank(String... candidates) {
        for (String c : candidates) {
            if (c != null && !c.isBlank()) {
                return c.trim();
            }
        }
        return null;
    }

    private static String firstNonNull(String... candidates) {
        for (String c : candidates) {
            if (c != null) {
                return c;
            }
        }
        return null;
    }

    private static String sanitizeJdbcUrl(String url) {
        if (url == null) {
            return "";
        }
        int queryIdx = url.indexOf('?');
        return queryIdx > 0 ? url.substring(0, queryIdx) : url;
    }

    /**
     * Functional interface representing work executed inside a managed JDBC transaction.
     *
     * @param <T> result type
     */
    @FunctionalInterface
    public interface TransactionCallback<T> {
        T doInTransaction(Connection connection) throws Exception;
    }
}
