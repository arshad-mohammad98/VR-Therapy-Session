package com.vrtherapy.servlet;

import com.vrtherapy.dto.SystemStatusDto;
import com.vrtherapy.service.AuditLogService;
import com.vrtherapy.service.SystemMetricsService;
import com.vrtherapy.service.impl.AuditLogServiceImpl;
import com.vrtherapy.service.impl.SystemMetricsServiceImpl;
import com.vrtherapy.util.DbHealthCheck;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

/**
 * Administrator system health and diagnostics controller serving runtime JVM metrics,
 * live JDBC connection-pool health checks ({@link DbHealthCheck}), LAN WebXR URLs, and audit logs.
 */
@WebServlet(name = "AdminStatusServlet", urlPatterns = {"/admin/status", "/admin/db-health"})
public class AdminStatusServlet extends BaseServlet {

    private final SystemMetricsService metricsService = new SystemMetricsServiceImpl();
    private final AuditLogService auditLogService = new AuditLogServiceImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        DbHealthCheck.DbHealthStatus dbHealth = DbHealthCheck.check();
        String path = req.getServletPath();
        if ("/admin/db-health".equals(path) || "json".equalsIgnoreCase(req.getParameter("format"))) {
            sendJson(resp, dbHealth);
            return;
        }

        SystemStatusDto status = metricsService.getSystemStatus();
        req.setAttribute("systemStatus", status);
        req.setAttribute("dbHealth", dbHealth);
        req.setAttribute("recentAuditLogs", auditLogService.getRecentLogs());
        forward(req, resp, "admin/status");
    }
}
