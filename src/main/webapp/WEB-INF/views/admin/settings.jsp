<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="System Settings" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Global Platform &amp; Safety Thresholds</h1>
        <p class="page-subtitle">
            Configure heartbeat watchdog timeouts, crisis stress limits, session durations, and maintenance flags.
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Modify System Parameter</h2>

        <form action="${pageContext.request.contextPath}/admin/settings" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

            <div class="form-group">
                <label for="settingKey" class="form-label">Configuration Key</label>
                <select id="settingKey" name="settingKey" class="form-control" required>
                    <option value="max_session_duration_minutes">max_session_duration_minutes</option>
                    <option value="maintenance_mode">maintenance_mode (true/false)</option>
                    <option value="stress_alert_threshold">stress_alert_threshold (1-10)</option>
                    <option value="heartbeat_timeout_seconds">heartbeat_timeout_seconds</option>
                </select>
            </div>

            <div class="form-group">
                <label for="settingValue" class="form-label">New Parameter Value</label>
                <input type="text" id="settingValue" name="settingValue" class="form-control" required
                       data-error-required="Please enter a setting value."
                       placeholder="e.g. 45 or false" />
            </div>

            <div class="form-group">
                <label for="description" class="form-label">Administrative Rationale</label>
                <textarea id="description" name="description" class="form-control" rows="2"
                          placeholder="Reason for adjusting this threshold..."></textarea>
            </div>

            <button type="submit" class="btn btn-accent btn-block" data-loading-text="Saving setting...">
                Update Setting in Database
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Database Config Parameters (${fn:length(settings)})</h2>
        </div>

        <c:choose>
            <c:when test="${not empty settings}">
                <div class="list-stack">
                    <c:forEach var="s" items="${settings}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0.35rem;">
                                <strong style="font-family: monospace; font-size: 0.94rem;">${s.settingKey}</strong>
                                <span class="badge badge-info" style="font-family: monospace; font-size: 0.85rem;">${s.settingValue}</span>
                            </div>
                            <c:if test="${not empty s.description}">
                                <p class="stat-subtext">${s.description}</p>
                            </c:if>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No system settings configured in database.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
