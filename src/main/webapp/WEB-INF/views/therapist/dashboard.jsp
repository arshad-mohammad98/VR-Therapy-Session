<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Therapist Command Center" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Therapist Clinical Command Center</h1>
        <p class="page-subtitle">Welcome back, <strong>${sessionScope.currentUser.fullName}</strong>. Manage active sessions, exposure hierarchies, and patient telemetry.</p>
    </div>
    <a href="${pageContext.request.contextPath}/therapist/live-control" class="btn btn-warning">
        ⚡ Open Live Control Room
    </a>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">Assigned Patients</div>
        <div class="stat-value">${fn:length(patients)}</div>
        <div class="stat-subtext" style="color: var(--success);">Enrolled in VR programs</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Session Templates</div>
        <div class="stat-value stat-value-teal">${fn:length(sessions)}</div>
        <div class="stat-subtext">Custom WebXR environments</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Active Therapy Plans</div>
        <div class="stat-value stat-value-accent">${fn:length(plans)}</div>
        <div class="stat-subtext">Graduated hierarchies</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">Live VR Sessions</div>
        <div class="stat-value stat-value-warning">${fn:length(activeLiveSessions)}</div>
        <div class="stat-subtext">
            <a href="${pageContext.request.contextPath}/therapist/live-control">Open Live Control Room &rarr;</a>
        </div>
    </div>
</div>

<div class="split-layout-wide">
    <section class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Assigned Patients</h2>
            <span class="stat-subtext">Clinical Monitoring</span>
        </div>

        <c:choose>
            <c:when test="${not empty patients}">
                <div class="table-responsive">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>Patient Name</th>
                                <th>Username</th>
                                <th>Email</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="p" items="${patients}">
                                <tr>
                                    <td><strong>${p.fullName}</strong></td>
                                    <td>${p.username}</td>
                                    <td>${p.email}</td>
                                    <td>
                                        <a href="${pageContext.request.contextPath}/therapist/progress?patientId=${p.id}"
                                           class="btn btn-outline btn-sm">
                                            Analytics &rarr;
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 1.5rem 0;">No patients assigned yet. Check back soon.</p>
            </c:otherwise>
        </c:choose>
    </section>

    <div class="stack-col">
        <section class="card" style="margin-bottom: 0;">
            <h3 class="card-title" style="margin-bottom: 1rem;">Clinical Actions</h3>
            <div class="stack-col-sm">
                <a href="${pageContext.request.contextPath}/therapist/session-design" class="btn btn-primary btn-block">➕ Design New Session</a>
                <a href="${pageContext.request.contextPath}/therapist/plan" class="btn btn-secondary btn-block">📋 Build Therapy Plan</a>
                <a href="${pageContext.request.contextPath}/therapist/live-control" class="btn btn-warning btn-block">⚡ Open Live Session Room</a>
                <a href="${pageContext.request.contextPath}/therapist/feedback" class="btn btn-accent btn-block">💡 Rule-Based Adjustments</a>
            </div>
        </section>

        <div class="card-subtle">
            <h4 style="font-size: 0.92rem; font-weight: 700; margin-bottom: 0.4rem;">Safety Monitoring</h4>
            <p class="stat-subtext" style="line-height: 1.5;">
                Automated crisis detection triggers when heart-rate surges past 135 bpm or consecutive stress spikes occur. Emergency stop is accessible live at all times.
            </p>
        </div>
    </div>
</div>

<jsp:include page="../layout/footer.jsp" />
