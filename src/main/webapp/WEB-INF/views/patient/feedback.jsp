<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Session Feedback & Rating" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Session Experience &amp; Simulation Feedback</h1>
        <p class="page-subtitle">
            Provide feedback on comfort, presence, and motion sickness so your therapist can adjust protocol intensity.
        </p>
    </div>
</div>

<c:if test="${param.submitted eq 'true'}">
    <div class="alert alert-success" role="status">
        ✓ Thank you! Your feedback has been saved and analyzed by clinical recommendation rules.
    </div>
</c:if>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Submit Experience Rating</h2>

        <form action="${pageContext.request.contextPath}/feedback" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="sessionId" value="${not empty sessionId ? sessionId : 1}" />

            <div class="form-group">
                <label for="rating" class="form-label">Overall Session Rating (1 to 5 Stars)</label>
                <select id="rating" name="rating" class="form-control" required>
                    <option value="5" selected>★★★★★ - 5 Stars (Excellent Comfort &amp; Flow)</option>
                    <option value="4">★★★★☆ - 4 Stars (Good Experience)</option>
                    <option value="3">★★★☆☆ - 3 Stars (Acceptable / Neutral)</option>
                    <option value="2">★★☆☆☆ - 2 Stars (Somewhat Uncomfortable / Intense)</option>
                    <option value="1">★☆☆☆☆ - 1 Star (Distressing / Too Challenging)</option>
                </select>
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="comfortScore" class="form-label">Immersion Comfort</label>
                    <select id="comfortScore" name="comfortScore" class="form-control" required>
                        <option value="5" selected>5 - Completely Serene</option>
                        <option value="4">4 - High Comfort</option>
                        <option value="3">3 - Moderate</option>
                        <option value="2">2 - Low Comfort</option>
                        <option value="1">1 - Highly Uncomfortable</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="nauseaScore" class="form-label">Simulation Sickness</label>
                    <select id="nauseaScore" name="nauseaScore" class="form-control" required>
                        <option value="1" selected>1 - Zero Nausea / Crisp</option>
                        <option value="2">2 - Very Mild Sensation</option>
                        <option value="3">3 - Noticeable Motion Blur</option>
                        <option value="4">4 - Uncomfortable Dizziness</option>
                        <option value="5">5 - Severe Simulation Sickness</option>
                    </select>
                </div>
            </div>

            <div class="form-group">
                <label for="comments" class="form-label">Notes for Therapist</label>
                <textarea id="comments" name="comments" class="form-control" rows="3"
                          placeholder="Describe how the environment felt or any physical sensations you noticed..."></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Submitting feedback...">
                Submit Feedback
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Your Feedback History (${fn:length(feedbacks)})</h2>

        <c:choose>
            <c:when test="${not empty feedbacks}">
                <div class="list-stack">
                    <c:forEach var="fb" items="${feedbacks}">
                        <div class="list-item-card">
                            <div class="btn-group">
                                <span style="color: var(--warning); font-weight: 700;">
                                    <c:forEach begin="1" end="${fb.rating}">★</c:forEach>
                                </span>
                                <span class="stat-subtext">
                                    Comfort: ${fb.comfortScore}/5 &bull; Motion Sickness: ${fb.nauseaScore}/5
                                </span>
                            </div>
                            <c:if test="${not empty fb.comments}">
                                <p class="stat-subtext" style="color: var(--text-body); margin-top: 0.45rem; font-style: italic;">
                                    &ldquo;${fb.comments}&rdquo;
                                </p>
                            </c:if>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No feedback submitted yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
