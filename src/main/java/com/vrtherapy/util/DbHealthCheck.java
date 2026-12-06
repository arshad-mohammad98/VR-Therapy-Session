package com.vrtherapy.util;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * Live JDBC database connectivity and connection-pool health verifier.
 *
 * <p>Borrows a connection from {@link ConnectionManager}, executes a parameterized
 * validation query ({@code SELECT 1}) inside try-with-resources, inspects JDBC metadata,
 * measures round-trip ping latency, and always releases the connection back to the pool.</p>
 */
public final class DbHealthCheck {

    private static final Logger logger = LoggerFactory.getLogger(DbHealthCheck.class);
    private static final DateTimeFormatter TS_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private DbHealthCheck() {
    }

    /**
     * Performs a live database health check using {@link ConnectionManager#getInstance()}.
     *
     * @return populated {@link DbHealthStatus} snapshot
     */
    public static DbHealthStatus check() {
        return check(ConnectionManager.getInstance());
    }

    /**
     * Performs a live database health check against the supplied {@link ConnectionManager}.
     *
     * @param connectionManager pool manager to probe
     * @return populated {@link DbHealthStatus} snapshot
     */
    public static DbHealthStatus check(ConnectionManager connectionManager) {
        if (connectionManager == null) {
            return checkWithAccessor(null);
        }
        return checkWithAccessor(new PoolAccessor() {
            @Override
            public String getPoolMode() {
                return connectionManager.getPoolMode();
            }

            @Override
            public String getJdbcUrl() {
                return connectionManager.getJdbcUrl();
            }

            @Override
            public int getInitialPoolSize() {
                return connectionManager.getInitialPoolSize();
            }

            @Override
            public int getMaxPoolSize() {
                return connectionManager.getMaxPoolSize();
            }

            @Override
            public int getAvailablePoolConnections() {
                return connectionManager.getAvailablePoolConnections();
            }

            @Override
            public int getTotalPoolConnections() {
                return connectionManager.getTotalPoolConnections();
            }

            @Override
            public int getActiveBorrowedConnections() {
                return connectionManager.getActiveBorrowedConnections();
            }

            @Override
            public Connection getConnection() {
                return connectionManager.getConnection();
            }

            @Override
            public void releaseConnection(Connection conn) {
                connectionManager.releaseConnection(conn);
            }

            @Override
            public boolean isFallbackActive() {
                return connectionManager.isFallbackActive();
            }

            @Override
            public String getFallbackReason() {
                return connectionManager.getFallbackReason();
            }
        });
    }

    /**
     * Package-private seam allowing unit tests to probe connectivity and pool return behavior
     * without bytecode-mocking the singleton {@link ConnectionManager}.
     */
    static DbHealthStatus checkWithAccessor(PoolAccessor pool) {
        DbHealthStatus status = new DbHealthStatus();
        status.setCheckedAt(LocalDateTime.now().format(TS_FORMAT));

        if (pool == null) {
            status.setConnected(false);
            status.setStatusMessage("ConnectionManager is unavailable.");
            return status;
        }

        status.setPoolMode(pool.getPoolMode());
        status.setJdbcUrl(pool.getJdbcUrl());
        status.setInitialPoolSize(pool.getInitialPoolSize());
        status.setMaxPoolSize(pool.getMaxPoolSize());
        status.setAvailableConnections(pool.getAvailablePoolConnections());
        status.setTotalPoolConnections(pool.getTotalPoolConnections());
        status.setActiveConnections(pool.getActiveBorrowedConnections());

        long startNanos = System.nanoTime();
        Connection conn = null;
        try {
            conn = pool.getConnection();
            // Refresh pool counters while one connection is actively borrowed
            status.setAvailableConnections(pool.getAvailablePoolConnections());
            status.setTotalPoolConnections(pool.getTotalPoolConnections());
            status.setActiveConnections(pool.getActiveBorrowedConnections());

            try (PreparedStatement stmt = conn.prepareStatement("SELECT 1");
                 ResultSet rs = stmt.executeQuery()) {
                boolean querySucceeded = rs.next() && rs.getInt(1) == 1;
                long elapsedMs = Math.max(1L, (System.nanoTime() - startNanos) / 1_000_000L);
                status.setResponseTimeMs(elapsedMs);
                status.setConnected(querySucceeded && conn.isValid(2));

                DatabaseMetaData meta = conn.getMetaData();
                if (meta != null) {
                    status.setDatabaseProduct(meta.getDatabaseProductName() + " " + meta.getDatabaseProductVersion());
                }
                if (status.isConnected()) {
                    String suffix = pool.isFallbackActive()
                            ? " (H2 fallback active: " + pool.getFallbackReason() + ")"
                            : "";
                    status.setStatusMessage("Database connection pool is healthy and responsive." + suffix);
                } else {
                    status.setStatusMessage("Validation query did not return expected result.");
                }
            }
        } catch (Exception ex) {
            long elapsedMs = Math.max(1L, (System.nanoTime() - startNanos) / 1_000_000L);
            status.setConnected(false);
            status.setResponseTimeMs(elapsedMs);
            status.setStatusMessage("Database connectivity check failed: " + ex.getMessage());
            logger.warn("Database health check failed: {}", ex.getMessage());
        } finally {
            if (conn != null) {
                pool.releaseConnection(conn);
                // Snapshot post-release idle/active counts so UI reflects clean return to pool
                status.setAvailableConnections(pool.getAvailablePoolConnections());
                status.setTotalPoolConnections(pool.getTotalPoolConnections());
                status.setActiveConnections(pool.getActiveBorrowedConnections());
            }
        }

        return status;
    }

    /**
     * Internal pool abstraction used by {@link #check(ConnectionManager)}.
     */
    interface PoolAccessor {
        String getPoolMode();
        String getJdbcUrl();
        int getInitialPoolSize();
        int getMaxPoolSize();
        int getAvailablePoolConnections();
        int getTotalPoolConnections();
        int getActiveBorrowedConnections();
        Connection getConnection();
        void releaseConnection(Connection conn);
        default boolean isFallbackActive() {
            return false;
        }
        default String getFallbackReason() {
            return null;
        }
    }

    /**
     * Immutable-style value object capturing database health and connection pool metrics
     * for rendering in the Administrator Status UI and JSON diagnostics endpoint.
     */
    public static class DbHealthStatus {
        private boolean connected;
        private String poolMode;
        private String jdbcUrl;
        private String databaseProduct;
        private int initialPoolSize;
        private int maxPoolSize;
        private int totalPoolConnections;
        private int availableConnections;
        private int activeConnections;
        private long responseTimeMs;
        private String checkedAt;
        private String statusMessage;

        public boolean isConnected() {
            return connected;
        }

        public void setConnected(boolean connected) {
            this.connected = connected;
        }

        public String getConnectedLabel() {
            return connected ? "Yes" : "No";
        }

        public String getPoolMode() {
            return poolMode;
        }

        public void setPoolMode(String poolMode) {
            this.poolMode = poolMode;
        }

        public String getJdbcUrl() {
            return jdbcUrl;
        }

        public void setJdbcUrl(String jdbcUrl) {
            this.jdbcUrl = jdbcUrl;
        }

        public String getDatabaseProduct() {
            return databaseProduct;
        }

        public void setDatabaseProduct(String databaseProduct) {
            this.databaseProduct = databaseProduct;
        }

        public int getInitialPoolSize() {
            return initialPoolSize;
        }

        public void setInitialPoolSize(int initialPoolSize) {
            this.initialPoolSize = initialPoolSize;
        }

        public int getMaxPoolSize() {
            return maxPoolSize;
        }

        public void setMaxPoolSize(int maxPoolSize) {
            this.maxPoolSize = maxPoolSize;
        }

        public int getTotalPoolConnections() {
            return totalPoolConnections;
        }

        public void setTotalPoolConnections(int totalPoolConnections) {
            this.totalPoolConnections = totalPoolConnections;
        }

        public int getAvailableConnections() {
            return availableConnections;
        }

        public void setAvailableConnections(int availableConnections) {
            this.availableConnections = availableConnections;
        }

        public int getActiveConnections() {
            return activeConnections;
        }

        public void setActiveConnections(int activeConnections) {
            this.activeConnections = activeConnections;
        }

        public long getResponseTimeMs() {
            return responseTimeMs;
        }

        public void setResponseTimeMs(long responseTimeMs) {
            this.responseTimeMs = responseTimeMs;
        }

        public String getCheckedAt() {
            return checkedAt;
        }

        public void setCheckedAt(String checkedAt) {
            this.checkedAt = checkedAt;
        }

        public String getStatusMessage() {
            return statusMessage;
        }

        public void setStatusMessage(String statusMessage) {
            this.statusMessage = statusMessage;
        }
    }
}
