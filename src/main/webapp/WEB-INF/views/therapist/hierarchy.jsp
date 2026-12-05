<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Exposure Hierarchy Ladder" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <a href="${pageContext.request.contextPath}/therapist/plan" class="back-link">&larr; Back to Treatment Plans</a>
        <h1 class="page-title">Exposure Hierarchy: ${plan.title}</h1>
        <p class="page-subtitle">
            Graduated exposure ladder. <strong>Algorithmic safety rule:</strong> Tier N+1 unlocks only when patient post-session distress drops &le; threshold.
        </p>
    </div>
</div>

<c:if test="${not empty sessionScope.flashMessage}">
    <div class="alert alert-success" role="status">🎉 ${sessionScope.flashMessage}</div>
    <% session.removeAttribute("flashMessage"); %>
</c:if>
<c:if test="${not empty sessionScope.flashError}">
    <div class="alert alert-danger" role="alert">⚠️ ${sessionScope.flashError}</div>
    <% session.removeAttribute("flashError"); %>
</c:if>

<div class="split-layout-wide">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Graduated Exposure Hierarchy (${fn:length(levels)} Tiers)</h2>

        <div class="list-stack">
            <c:forEach var="lvl" items="${levels}">
                <div class="list-item-card" style="border: 2px solid ${lvl.unlocked ? 'var(--success)' : 'var(--border-strong)'}; background: ${lvl.unlocked ? '#f0fdf4' : 'var(--bg-subtle)'};">
                    <div class="card-header-row" style="align-items: flex-start; margin-bottom: 0;">
                        <div style="flex: 1; min-width: 220px;">
                            <div class="btn-group" style="margin-bottom: 0.45rem;">
                                <span style="display: inline-flex; align-items: center; justify-content: center; width: 30px; height: 30px; border-radius: 50%; background: ${lvl.unlocked ? 'var(--success)' : 'var(--text-muted)'}; color: white; font-weight: 700; font-size: 0.85rem;">
                                    ${lvl.levelOrder}
                                </span>
                                <h3 style="font-size: 1.08rem; font-weight: 700;">${lvl.title}</h3>
                                <c:choose>
                                    <c:when test="${lvl.unlocked}">
                                        <span class="badge badge-success">UNLOCKED</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-secondary">🔒 LOCKED</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <p class="stat-subtext" style="color: var(--text-body);">${lvl.description}</p>
                            <div class="stat-subtext" style="margin-top: 0.4rem;">
                                <strong>Unlock Condition:</strong> Post-Session Distress &le; <strong>${lvl.distressRatingThreshold} / 10</strong>
                            </div>
                        </div>

                        <c:if test="${lvl.unlocked}">
                            <div class="list-item-card-white" style="min-width: 210px;">
                                <div class="stat-label" style="margin-bottom: 0.5rem;">Test Tier Evaluation</div>
                                <form action="${pageContext.request.contextPath}/therapist/hierarchy" method="post" class="form-stack" style="gap: 0.55rem;">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                    <input type="hidden" name="action" value="evaluateUnlock" />
                                    <input type="hidden" name="planId" value="${plan.id}" />
                                    <input type="hidden" name="currentLevelId" value="${lvl.id}" />

                                    <div style="display: flex; align-items: center; gap: 0.5rem;">
                                        <label for="postStress-${lvl.id}" class="form-help">Post Stress:</label>
                                        <input type="number" id="postStress-${lvl.id}" name="postStress" min="1" max="10"
                                               value="${lvl.distressRatingThreshold}" class="form-control" style="width: 74px; padding: 0.35rem 0.5rem;" />
                                    </div>
                                    <button type="submit" class="btn btn-primary btn-sm btn-block">Evaluate Unlock</button>
                                </form>
                            </div>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </div>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Add Hierarchy Level</h2>

        <form action="${pageContext.request.contextPath}/therapist/hierarchy" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="action" value="addLevel" />
            <input type="hidden" name="planId" value="${plan.id}" />

            <div class="form-group">
                <label for="levelOrder" class="form-label">Tier Rank</label>
                <input type="number" id="levelOrder" name="levelOrder" class="form-control" value="${fn:length(levels) + 1}" min="1" required />
            </div>

            <div class="form-group">
                <label for="title" class="form-label">Tier Title</label>
                <input type="text" id="title" name="title" class="form-control" required
                       data-error-required="Enter a tier title."
                       placeholder="e.g. Tier 3: High Balcony Overlook" />
            </div>

            <div class="form-group">
                <label for="environment" class="form-label">VR Environment</label>
                <select id="environment" name="environment" class="form-control" required>
                    <c:forEach var="env" items="${environments}">
                        <option value="${env.name()}">${env.displayName}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="intensity" class="form-label">Intensity (1-5)</label>
                    <input type="number" id="intensity" name="intensity" class="form-control" min="1" max="5" value="3" required />
                </div>
                <div class="form-group">
                    <label for="threshold" class="form-label">Max Distress (&le;)</label>
                    <input type="number" id="threshold" name="threshold" class="form-control" min="1" max="10" value="4" required />
                </div>
            </div>

            <div class="form-group">
                <label for="description" class="form-label">Clinical Description</label>
                <textarea id="description" name="description" class="form-control" rows="3" placeholder="Target exposure cues..."></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Adding tier...">
                Append Tier to Ladder
            </button>
        </form>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
