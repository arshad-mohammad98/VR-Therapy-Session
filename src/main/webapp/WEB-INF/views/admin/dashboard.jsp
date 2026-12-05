<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="System Administrator Cockpit" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Platform Administration &amp; Telemetry Cockpit</h1>
        <p class="page-subtitle">
            Global health monitoring, JDBC connection pool status, hardware fleet registry, and security access logs.
        </p>
    </div>
    <a href="${pageContext.request.contextPath}/admin/status" class="btn btn-secondary">
        📈 System &amp; DB Health Check
    </a>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">Database Connected</div>
        <div class="stat-value ${dbHealth.connected ? 'stat-value-green' : 'stat-value-danger'}">
            ${dbHealth.connectedLabel}
        </div>
        <div class="stat-subtext">Pool: ${dbHealth.availableConnections} idle / ${dbHealth.maxPoolSize} max (${dbHealth.poolMode})</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">System Uptime</div>
        <div class="stat-value stat-value-teal">${systemStatus.uptimeFormatted}</div>
        <div class="stat-subtext">JVM Uptime Monitor</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Total Users</div>
        <div class="stat-value">${systemStatus.totalUsers}</div>
        <div class="stat-subtext">Active RBAC accounts</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Connected Hardware</div>
        <div class="stat-value stat-value-accent">${systemStatus.connectedDevices}</div>
        <div class="stat-subtext">Active VR sessions: ${systemStatus.activeLiveSessions}</div>
    </div>
</div>

<div class="split-layout-wide">
    <div class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Platform Accounts (${fn:length(allUsers)})</h2>
            <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-outline btn-sm">View All &rarr;</a>
        </div>
        <div class="table-responsive">
            <table class="table">
                <thead>
                    <tr>
                        <th>User</th>
                        <th>Role</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="u" items="${allUsers}" begin="0" end="4">
                        <tr>
                            <td>
                                <strong>${u.fullName}</strong>
                                <div class="stat-subtext">@${u.username}</div>
                            </td>
                            <td><span class="badge badge-info">${u.role}</span></td>
                            <td>
                                <span class="badge ${u.active ? 'badge-success' : 'badge-danger'}">
                                    ${u.active ? 'ACTIVE' : 'DEACTIVATED'}
                                </span>
                            </td>
                            <td>
                                <form action="${pageContext.request.contextPath}/admin/users" method="post" style="display: inline;">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                    <input type="hidden" name="action" value="toggleActive" />
                                    <input type="hidden" name="userId" value="${u.id}" />
                                    <button type="submit" class="btn btn-outline btn-sm">
                                        ${u.active ? 'Deactivate' : 'Activate'}
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>

    <div class="stack-col">
        <div class="card" style="margin-bottom: 0;">
            <h3 class="card-title" style="margin-bottom: 1rem;">Management Panels</h3>
            <div class="stack-col-sm">
                <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-primary btn-block">👥 User Directory &amp; RBAC</a>
                <a href="${pageContext.request.contextPath}/admin/devices" class="btn btn-secondary btn-block">📱 Hardware &amp; Disconnect Controls</a>
                <a href="${pageContext.request.contextPath}/admin/settings" class="btn btn-accent btn-block">⚙️ Platform Configuration</a>
                <a href="${pageContext.request.contextPath}/admin/status" class="btn btn-success btn-block">📈 JVM, DB Health &amp; Audit Logs</a>
                <a href="${pageContext.request.contextPath}/tickets" class="btn btn-warning btn-block">🎫 Technical Support Desk</a>
            </div>
        </div>

        <div class="card-subtle">
            <h4 style="font-size: 0.95rem; font-weight: 700; margin-bottom: 0.35rem;">Security &amp; Audit</h4>
            <p class="stat-subtext" style="line-height: 1.5;">
                Every administrative configuration change and forced hardware termination is logged to JDBC Audit Logs with client IP and timestamps.
            </p>
        </div>
    </div>
</div>

<jsp:include page="../layout/footer.jsp" />
