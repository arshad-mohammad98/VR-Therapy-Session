<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Feedback & Clinical Suggestions" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Session Feedback &amp; Algorithmic Suggestions</h1>
        <p class="page-subtitle">
            Patient subjective feedback analyzed by Java clinical rules engines to suggest protocol tunings.
        </p>
    </div>
</div>

<c:if test="${param.applied eq 'true'}">
    <div class="alert alert-success" role="status">
        ✓ Clinical suggestion adjustment successfully applied to session parameters!
    </div>
</c:if>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Java Rule-Based Suggestions</h2>
            <span class="badge badge-info">Automated Strategy</span>
        </div>

        <c:choose>
            <c:when test="${not empty sessions}">
                <div class="list-stack">
                    <c:forEach var="s" items="${sessions}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0.75rem;">
                                <h3 style="font-size: 1.02rem; font-weight: 700;">${s.title}</h3>
                                <span class="badge badge-info">Intensity: ${s.intensityLevel}/5</span>
                            </div>

                            <c:set var="suggestions" value="${suggestionsMap[s.id]}" />
                            <c:choose>
                                <c:when test="${not empty suggestions}">
                                    <div class="stack-col-sm">
                                        <c:forEach var="sug" items="${suggestions}">
                                            <div class="list-item-card-white">
                                                <div style="font-weight: 700; font-size: 0.94rem;">${sug.title}</div>
                                                <p class="stat-subtext" style="margin-top: 0.25rem; color: var(--text-body);">${sug.recommendationText}</p>
                                                <div class="stat-subtext" style="margin-top: 0.3rem; font-style: italic;">
                                                    Rationale: ${sug.clinicalRationale}
                                                </div>
                                                <form action="${pageContext.request.contextPath}/therapist/feedback" method="post" style="margin-top: 0.75rem; text-align: right;">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                                    <input type="hidden" name="action" value="applyAdjustment" />
                                                    <input type="hidden" name="sessionId" value="${s.id}" />
                                                    <input type="hidden" name="intensity" value="${sug.targetIntensity}" />
                                                    <input type="hidden" name="duration" value="${sug.targetDurationMinutes}" />
                                                    <button type="submit" class="btn btn-success btn-sm">⚡ Apply Adjustment</button>
                                                </form>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <p class="stat-subtext">No active adjustments needed. Current telemetry is within stable limits.</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No sessions available to analyze.</p>
            </c:otherwise>
        </c:choose>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Recent Patient Feedback (${fn:length(feedbacks)})</h2>

        <c:choose>
            <c:when test="${not empty feedbacks}">
                <div class="list-stack">
                    <c:forEach var="fb" items="${feedbacks}">
                        <div class="list-item-card-white">
                            <div class="card-header-row" style="margin-bottom: 0.35rem;">
                                <div class="btn-group">
                                    <strong>Rating:</strong>
                                    <span style="color: var(--warning); font-weight: 700;">
                                        <c:forEach begin="1" end="${fb.rating}">★</c:forEach>
                                    </span>
                                </div>
                                <div class="stat-subtext">
                                    Comfort: <strong>${fb.comfortScore}/5</strong> &bull; Nausea: <strong>${fb.nauseaScore}/5</strong>
                                </div>
                            </div>
                            <c:if test="${not empty fb.comments}">
                                <p class="list-item-card" style="margin-top: 0.5rem; padding: 0.75rem; font-size: 0.875rem;">
                                    &ldquo;${fb.comments}&rdquo;
                                </p>
                            </c:if>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No feedback entries submitted yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
