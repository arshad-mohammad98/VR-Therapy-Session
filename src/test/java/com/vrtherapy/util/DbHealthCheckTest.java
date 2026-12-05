package com.vrtherapy.util;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.concurrent.atomic.AtomicBoolean;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Unit and integration tests for {@link DbHealthCheck}.
 */
class DbHealthCheckTest {

    @Test
    @DisplayName("Returns disconnected status when ConnectionManager is null")
    void testNullConnectionManager() {
        DbHealthCheck.DbHealthStatus status = DbHealthCheck.check(null);
        assertFalse(status.isConnected());
        assertEquals("No", status.getConnectedLabel());
        assertNotNull(status.getCheckedAt());
        assertNotNull(status.getStatusMessage());
    }

    @Test
    @DisplayName("Validates live JDBC connection via PreparedStatement and releases back to pool")
    void testHealthyPoolAccessor() {
        AtomicBoolean released = new AtomicBoolean(false);
        AtomicBoolean stmtClosed = new AtomicBoolean(false);
        AtomicBoolean rsClosed = new AtomicBoolean(false);
        AtomicBoolean borrowed = new AtomicBoolean(false);

        ResultSet rsProxy = (ResultSet) Proxy.newProxyInstance(
                ResultSet.class.getClassLoader(),
                new Class<?>[]{ResultSet.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "next" -> true;
                    case "getInt" -> 1;
                    case "close" -> {
                        rsClosed.set(true);
                        yield null;
                    }
                    default -> null;
                });

        PreparedStatement stmtProxy = (PreparedStatement) Proxy.newProxyInstance(
                PreparedStatement.class.getClassLoader(),
                new Class<?>[]{PreparedStatement.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "executeQuery" -> rsProxy;
                    case "close" -> {
                        stmtClosed.set(true);
                        yield null;
                    }
                    default -> null;
                });

        DatabaseMetaData metaProxy = (DatabaseMetaData) Proxy.newProxyInstance(
                DatabaseMetaData.class.getClassLoader(),
                new Class<?>[]{DatabaseMetaData.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "getDatabaseProductName" -> "MySQL";
                    case "getDatabaseProductVersion" -> "8.0.36";
                    default -> null;
                });

        Connection connProxy = (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class},
                (proxy, method, args) -> switch (method.getName()) {
                    case "prepareStatement" -> stmtProxy;
                    case "isValid" -> true;
                    case "getMetaData" -> metaProxy;
                    default -> null;
                });

        DbHealthCheck.PoolAccessor accessor = new DbHealthCheck.PoolAccessor() {
            @Override
            public String getPoolMode() {
                return "mysql";
            }

            @Override
            public String getJdbcUrl() {
                return "jdbc:mysql://localhost:3306/vrtherapy_db";
            }

            @Override
            public int getInitialPoolSize() {
                return 5;
            }

            @Override
            public int getMaxPoolSize() {
                return 20;
            }

            @Override
            public int getAvailablePoolConnections() {
                return borrowed.get() ? 4 : 5;
            }

            @Override
            public int getTotalPoolConnections() {
                return 5;
            }

            @Override
            public int getActiveBorrowedConnections() {
                return borrowed.get() ? 1 : 0;
            }

            @Override
            public Connection getConnection() {
                borrowed.set(true);
                return connProxy;
            }

            @Override
            public void releaseConnection(Connection conn) {
                borrowed.set(false);
                released.set(conn == connProxy);
            }
        };

        DbHealthCheck.DbHealthStatus status = DbHealthCheck.checkWithAccessor(accessor);

        assertTrue(status.isConnected());
        assertEquals("Yes", status.getConnectedLabel());
        assertEquals("mysql", status.getPoolMode());
        assertEquals("MySQL 8.0.36", status.getDatabaseProduct());
        assertEquals(5, status.getAvailableConnections());
        assertEquals(0, status.getActiveConnections());
        assertEquals(20, status.getMaxPoolSize());
        assertTrue(status.getResponseTimeMs() >= 1);
        assertTrue(released.get(), "Borrowed connection must be released back to the pool");
        assertTrue(stmtClosed.get(), "PreparedStatement must be closed via try-with-resources");
        assertTrue(rsClosed.get(), "ResultSet must be closed via try-with-resources");
    }

    @Test
    @DisplayName("Releases borrowed connection and reports disconnected when validation query throws SQLException")
    void testFailedValidationReleasesConnection() {
        AtomicBoolean released = new AtomicBoolean(false);
        Connection failingConn = (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[]{Connection.class},
                (proxy, method, args) -> {
                    if ("prepareStatement".equals(method.getName())) {
                        throw new SQLException("DB offline");
                    }
                    return null;
                });

        DbHealthCheck.PoolAccessor accessor = new DbHealthCheck.PoolAccessor() {
            @Override
            public String getPoolMode() {
                return "mysql";
            }

            @Override
            public String getJdbcUrl() {
                return "jdbc:mysql://localhost:3306/vrtherapy_db";
            }

            @Override
            public int getInitialPoolSize() {
                return 5;
            }

            @Override
            public int getMaxPoolSize() {
                return 20;
            }

            @Override
            public int getAvailablePoolConnections() {
                return 5;
            }

            @Override
            public int getTotalPoolConnections() {
                return 5;
            }

            @Override
            public int getActiveBorrowedConnections() {
                return 0;
            }

            @Override
            public Connection getConnection() {
                return failingConn;
            }

            @Override
            public void releaseConnection(Connection conn) {
                released.set(conn == failingConn);
            }
        };

        DbHealthCheck.DbHealthStatus status = DbHealthCheck.checkWithAccessor(accessor);

        assertFalse(status.isConnected());
        assertEquals("No", status.getConnectedLabel());
        assertTrue(status.getStatusMessage().contains("DB offline"));
        assertTrue(released.get(), "Connection must be returned to pool even on SQL error");
    }

    @Test
    @DisplayName("Integration check succeeds against live embedded ConnectionManager pool")
    void testEmbeddedPoolHealthCheck() {
        DbHealthCheck.DbHealthStatus status = DbHealthCheck.check();
        assertTrue(status.isConnected(), "Expected embedded pool to be connected: " + status.getStatusMessage());
        assertEquals("Yes", status.getConnectedLabel());
        assertEquals(0, status.getActiveConnections(), "Borrowed connection should return to pool after check");
        assertTrue(status.getMaxPoolSize() >= status.getInitialPoolSize());
        assertTrue(status.getAvailableConnections() >= 1);
    }
}
