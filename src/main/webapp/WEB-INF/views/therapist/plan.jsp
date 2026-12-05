<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Therapy Plans" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Multi-Week Therapy Treatment Plans</h1>
        <p class="page-subtitle">Orchestrate multi-week clinical trajectories with ordered exposure ladders.</p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">New Therapy Plan</h2>

        <form action="${pageContext.request.contextPath}/therapist/plan" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

            <div class="form-group">
                <label for="patientId" class="form-label">Select Patient</label>
                <select id="patientId" name="patientId" class="form-control" required>
                    <c:forEach var="p" items="${patients}">
                        <option value="${p.id}">${p.fullName} (${p.username})</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group">
                <label for="title" class="form-label">Plan Name</label>
                <input type="text" id="title" name="title" class="form-control" required minlength="3"
                       data-error-required="Enter a treatment plan title."
                       placeholder="e.g. 6-Week Acrophobia Desensitization" />
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="conditionType" class="form-label">Condition</label>
                    <select id="conditionType" name="conditionType" class="form-control" required>
                        <c:forEach var="c" items="${conditions}">
                            <option value="${c.name()}">${c.displayName}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label for="totalWeeks" class="form-label">Duration (Weeks)</label>
                    <input type="number" id="totalWeeks" name="totalWeeks" class="form-control" min="1" max="52" value="6" required />
                </div>
            </div>

            <div class="form-group">
                <label for="goals" class="form-label">Clinical Objectives</label>
                <textarea id="goals" name="goals" class="form-control" rows="3"
                          placeholder="Expected desensitization milestones..."></textarea>
            </div>

            <button type="submit" class="btn btn-secondary btn-block" data-loading-text="Creating plan...">
                Create Plan &amp; Configure Ladder &rarr;
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Active Treatment Plans (${fn:length(plans)})</h2>
        </div>

        <c:choose>
            <c:when test="${not empty plans}">
                <div class="list-stack">
                    <c:forEach var="p" items="${plans}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0.45rem; align-items: flex-start;">
                                <div>
                                    <div class="btn-group" style="margin-bottom: 0.35rem;">
                                        <h3 style="font-size: 1.08rem; font-weight: 700;">${p.title}</h3>
                                        <span class="badge badge-info">${p.conditionType.displayName}</span>
                                        <span class="badge badge-accent">${p.totalWeeks} Weeks</span>
                                    </div>
                                    <p class="stat-subtext"><strong>Goal:</strong> ${p.goals}</p>
                                </div>
                                <a href="${pageContext.request.contextPath}/therapist/hierarchy?planId=${p.id}"
                                   class="btn btn-primary btn-sm">
                                    🪜 Manage Hierarchy Ladder &rarr;
                                </a>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No plans created yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
