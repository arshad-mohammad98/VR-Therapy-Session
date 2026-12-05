<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="CBT Thought Restructuring" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">CBT Thought Restructuring Record</h1>
        <p class="page-subtitle">
            Identify automatic distressing thoughts, recognize cognitive distortions, and construct evidence-based rational alternatives.
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">New Thought Log</h2>

        <form action="${pageContext.request.contextPath}/patient/thought-record" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

            <div class="form-group">
                <label for="situation" class="form-label">1. Triggering Situation / Context</label>
                <input type="text" id="situation" name="situation" class="form-control" required
                       data-error-required="Describe the situation that triggered this thought."
                       placeholder="e.g. Stepping onto the high VR deck..." />
            </div>

            <div class="form-group">
                <label for="automaticThought" class="form-label">2. Automatic Negative Thought</label>
                <textarea id="automaticThought" name="automaticThought" class="form-control" required rows="2"
                          data-error-required="Record the automatic thought you experienced."
                          placeholder="e.g. I am going to lose control and fall..."></textarea>
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="emotion" class="form-label">3. Dominant Emotion</label>
                    <input type="text" id="emotion" name="emotion" class="form-control" required
                           data-error-required="Enter the primary emotion."
                           placeholder="e.g. Panic, Dread" />
                </div>
                <div class="form-group">
                    <label for="cognitiveDistortion" class="form-label">4. Cognitive Distortion</label>
                    <select id="cognitiveDistortion" name="cognitiveDistortion" class="form-control" required>
                        <option value="Catastrophizing">Catastrophizing</option>
                        <option value="All-or-Nothing Thinking">All-or-Nothing Thinking</option>
                        <option value="Emotional Reasoning">Emotional Reasoning</option>
                        <option value="Fortune Telling">Fortune Telling</option>
                        <option value="Overgeneralization">Overgeneralization</option>
                    </select>
                </div>
            </div>

            <div class="form-group">
                <label for="rationalResponse" class="form-label">5. Rational Evidence &amp; Alternative View</label>
                <textarea id="rationalResponse" name="rationalResponse" class="form-control" required rows="2"
                          data-error-required="Provide a balanced, rational alternative thought."
                          placeholder="e.g. I am standing safely in a room wearing a headset. The feeling will peak and subside."></textarea>
            </div>

            <div class="form-group">
                <label for="outcomeBelief" class="form-label">6. Belief in Negative Thought Now (0 - 100%)</label>
                <div class="range-row">
                    <span id="beliefVal" class="range-value" style="color: var(--secondary); min-width: 62px;">25%</span>
                    <input type="range" id="outcomeBelief" name="outcomeBelief" min="0" max="100" value="25" class="range-input"
                           style="accent-color: var(--secondary);"
                           oninput="document.getElementById('beliefVal').innerText = this.value + '%'" />
                </div>
            </div>

            <button type="submit" class="btn btn-secondary btn-block" data-loading-text="Saving CBT record...">
                Record Thought Structure
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Saved CBT Records (${fn:length(records)})</h2>

        <c:choose>
            <c:when test="${not empty records}">
                <div class="list-stack" style="max-height: 580px; overflow-y: auto;">
                    <c:forEach var="r" items="${records}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0.5rem;">
                                <div class="btn-group">
                                    <span class="badge badge-danger">${r.cognitiveDistortion}</span>
                                    <span class="badge badge-info">${r.emotion}</span>
                                </div>
                                <span class="stat-subtext">${r.recordedAt}</span>
                            </div>

                            <div style="margin-top: 0.5rem;">
                                <strong class="stat-label">Trigger:</strong>
                                <p style="font-size: 0.9rem; margin-top: 0.15rem;">${r.situation}</p>
                            </div>

                            <div class="list-item-card-white" style="margin-top: 0.5rem; padding: 0.75rem;">
                                <strong style="font-size: 0.78rem; color: var(--danger);">Automatic Thought:</strong>
                                <p style="font-size: 0.85rem; margin-top: 0.15rem; font-style: italic;">&ldquo;${r.automaticThought}&rdquo;</p>
                            </div>

                            <div class="card-safe" style="margin-top: 0.5rem; padding: 0.75rem;">
                                <strong style="font-size: 0.78rem;">Rational Replacement:</strong>
                                <p style="font-size: 0.85rem; margin-top: 0.15rem;">${r.rationalAlternative}</p>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No CBT records created yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
