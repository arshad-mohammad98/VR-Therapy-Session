<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="System Health & Database Connectivity" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">System Health &amp; Database Connectivity</h1>
        <p class="page-subtitle">
            Live JDBC connection pool diagnostics, JVM runtime telemetry, Filter latency metrics, and security audit logs.
        </p>
    </div>
</div>

<!-- Live JDBC Database Connectivity Card -->
<section class="card" aria-labelledby="db-health-heading">
    <div class="card-header-row">
        <div>
            <h2 id="db-health-heading" class="card-title">Live JDBC Database Health Check</h2>
            <p class="stat-subtext" style="margin-top: 0.2rem;">
                Executes <code>SELECT 1</code> via <code>DbHealthCheck</code> and <code>ConnectionManager</code> pool.
            </p>
        </div>
        <div class="btn-group">
            <span id="dbConnectedBadge" class="badge ${dbHealth.connected ? 'badge-success' : 'badge-danger'}">
                Database connected: ${dbHealth.connectedLabel}
            </span>
            <button type="button" id="btnTestDbHealth" class="btn btn-primary btn-sm" onclick="refreshDbHealth()">
                🔄 Test Connection Now
            </button>
        </div>
    </div>

    <div class="db-health-grid">
        <div class="db-health-item">
            <div class="db-health-label">Database Connected</div>
            <div id="dbConnectedVal" class="db-health-val" style="color: ${dbHealth.connected ? 'var(--success)' : 'var(--danger)'};">
                ${dbHealth.connectedLabel}
            </div>
        </div>
        <div class="db-health-item">
            <div class="db-health-label">Pool Size (Max / Total)</div>
            <div id="dbPoolSizeVal" class="db-health-val">
                ${dbHealth.totalPoolConnections} / ${dbHealth.maxPoolSize}
            </div>
        </div>
        <div class="db-health-item">
            <div class="db-health-label">Active / Idle Connections</div>
            <div id="dbActiveVal" class="db-health-val">
                ${dbHealth.activeConnections} active &bull; ${dbHealth.availableConnections} idle
            </div>
        </div>
        <div class="db-health-item">
            <div class="db-health-label">Ping Latency</div>
            <div id="dbLatencyVal" class="db-health-val">${dbHealth.responseTimeMs} ms</div>
        </div>
        <div class="db-health-item">
            <div class="db-health-label">Engine &amp; Mode</div>
            <div id="dbEngineVal" class="db-health-val" style="font-size: 0.95rem;">
                ${not empty dbHealth.databaseProduct ? dbHealth.databaseProduct : dbHealth.poolMode} (${dbHealth.poolMode})
            </div>
        </div>
    </div>

    <div id="dbHealthMessage" class="stat-subtext" style="margin-top: 0.85rem;" aria-live="polite">
        <strong>Status:</strong> ${dbHealth.statusMessage} &bull; Checked at ${dbHealth.checkedAt}
    </div>
</section>

<!-- JVM & Filter Metrics Overview -->
<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">Average Filter Latency</div>
        <div class="stat-value">${systemStatus.averageResponseTimeMs} ms</div>
        <div class="stat-subtext">ResponseTimeFilter calculation</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Requests Served</div>
        <div class="stat-value stat-value-teal">${systemStatus.totalRequestsServed}</div>
        <div class="stat-subtext">Throughput counter</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">JVM Heap Memory</div>
        <div class="stat-value stat-value-accent">${systemStatus.heapMemoryUsedMb} MB</div>
        <div class="stat-subtext">of ${systemStatus.heapMemoryMaxMb} MB max (${systemStatus.heapMemoryUsagePercent}%)</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">CPU Cores</div>
        <div class="stat-value stat-value-green">${systemStatus.availableProcessors}</div>
        <div class="stat-subtext">Runtime available processors</div>
    </div>
</div>

<!-- Mobile & VR Headset Network Access with QR Code -->
<section class="card qr-card-grid" aria-labelledby="lan-access-heading">
    <div class="qr-box">
        <c:choose>
            <c:when test="${not empty applicationScope.QR_CODE_URL}">
                <img src="${applicationScope.QR_CODE_URL}" alt="QR Code for Phone or Meta Quest WebXR Launch" />
            </c:when>
            <c:otherwise>
                <div style="width: 156px; height: 156px; display: flex; align-items: center; justify-content: center; font-size: 2rem;" aria-hidden="true">📱</div>
            </c:otherwise>
        </c:choose>
        <div class="stat-subtext" style="margin-top: 0.5rem; font-weight: 600;">Scan with Phone / Headset</div>
    </div>
    <div>
        <div class="card-header-row" style="margin-bottom: 0.6rem;">
            <h2 id="lan-access-heading" class="card-title">Connected Device Access (Local Area Network)</h2>
            <span class="badge badge-success">🔒 HTTPS Ready (:8443)</span>
        </div>
        <p class="page-subtitle" style="margin-bottom: 0.9rem;">
            WebXR stereoscopic rendering and phone gyroscope/accelerometer sensors require HTTPS on local networks.
            Share these endpoints with your phone or Meta Quest headset on the same Wi-Fi:
        </p>
        <div class="endpoint-box">
            <div><strong style="color: var(--primary);">Secure WebXR (Port 8443):</strong> <a href="${applicationScope.VR_LAUNCH_URL}" target="_blank" rel="noopener">${applicationScope.VR_LAUNCH_URL}</a></div>
            <div><strong>Standard HTTP (Port 8080):</strong> <a href="${applicationScope.HTTP_URL}" target="_blank" rel="noopener">${applicationScope.HTTP_URL}</a></div>
        </div>
        <div class="stat-subtext" style="margin-top: 0.75rem;">
            💡 Self-signed certificate notice: On your phone or Quest browser, tap <strong>"Advanced" &rarr; "Proceed"</strong> to accept the local certificate.
        </div>
    </div>
</section>

<!-- Audit Log Feed -->
<section class="card" aria-labelledby="audit-logs-heading">
    <div class="card-header-row">
        <h2 id="audit-logs-heading" class="card-title">Recent Security &amp; Clinical Audit Logs (${fn:length(recentAuditLogs)})</h2>
    </div>

    <div class="table-responsive">
        <table class="table">
            <thead>
                <tr>
                    <th>Timestamp</th>
                    <th>Actor</th>
                    <th>Action</th>
                    <th>Details</th>
                    <th>Client IP</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="log" items="${recentAuditLogs}">
                    <tr>
                        <td style="font-family: monospace; white-space: nowrap;">${log.timestamp}</td>
                        <td><strong>${log.actorUsername}</strong></td>
                        <td><span class="badge badge-info">${log.action}</span></td>
                        <td>${log.details}</td>
                        <td style="font-family: monospace;">${log.ipAddress}</td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</section>

<script>
function refreshDbHealth() {
    const btn = document.getElementById('btnTestDbHealth');
    window.setButtonLoading(btn, true, 'Checking DB...');

    fetch('${pageContext.request.contextPath}/admin/db-health', {
        headers: { 'X-Requested-With': 'XMLHttpRequest' }
    })
    .then(res => {
        if (!res.ok) throw new Error('HTTP ' + res.status);
        return res.json();
    })
    .then(data => {
        const connected = Boolean(data.connected);
        const label = connected ? 'Yes' : 'No';
        const badge = document.getElementById('dbConnectedBadge');
        badge.textContent = 'Database connected: ' + label;
        badge.className = 'badge ' + (connected ? 'badge-success' : 'badge-danger');

        const valEl = document.getElementById('dbConnectedVal');
        valEl.textContent = label;
        valEl.style.color = connected ? 'var(--success)' : 'var(--danger)';

        document.getElementById('dbPoolSizeVal').textContent = data.totalPoolConnections + ' / ' + data.maxPoolSize;
        document.getElementById('dbActiveVal').textContent = data.activeConnections + ' active \u2022 ' + data.availableConnections + ' idle';
        document.getElementById('dbLatencyVal').textContent = data.responseTimeMs + ' ms';
        document.getElementById('dbEngineVal').textContent = (data.databaseProduct || data.poolMode) + ' (' + data.poolMode + ')';
        document.getElementById('dbHealthMessage').innerHTML =
            '<strong>Status:</strong> ' + data.statusMessage + ' &bull; Checked at ' + data.checkedAt;
    })
    .catch(err => {
        document.getElementById('dbHealthMessage').innerHTML =
            '<strong style="color: var(--danger);">Error:</strong> Failed to run live DB health check (' + err.message + ').';
    })
    .finally(() => {
        window.setButtonLoading(btn, false);
    });
}
</script>

<jsp:include page="../layout/footer.jsp" />
