<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Mood Journal & Affect Tracker" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Daily Mood &amp; Affect Journal</h1>
        <p class="page-subtitle">
            Track valence, somatic energy, and cognitive mood patterns alongside your virtual reality therapy.
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Record Current Mood</h2>

        <form action="${pageContext.request.contextPath}/patient/mood-journal" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

            <div class="form-group">
                <label for="scoreInput" class="form-label">Mood Rating (1 - 10)</label>
                <div class="range-row">
                    <span id="scoreVal" class="range-value">7</span>
                    <input type="range" id="scoreInput" name="score" min="1" max="10" value="7" class="range-input"
                           oninput="document.getElementById('scoreVal').innerText = this.value" />
                </div>
            </div>

            <div class="form-group">
                <label for="energyInput" class="form-label">Energy Level (1 - 10)</label>
                <div class="range-row">
                    <span id="energyVal" class="range-value" style="color: var(--success);">6</span>
                    <input type="range" id="energyInput" name="energy" min="1" max="10" value="6" class="range-input"
                           style="accent-color: var(--success);"
                           oninput="document.getElementById('energyVal').innerText = this.value" />
                </div>
            </div>

            <div class="form-group">
                <label for="primaryEmotion" class="form-label">Primary Affect / Emotion</label>
                <select id="primaryEmotion" name="primaryEmotion" class="form-control" required>
                    <option value="Calm & Grounded">Calm &amp; Grounded</option>
                    <option value="Hopeful & Optimistic">Hopeful &amp; Optimistic</option>
                    <option value="Mild Anxiety">Mild Anxiety</option>
                    <option value="Elevated Stress">Elevated Stress</option>
                    <option value="Exhausted / Low Energy">Exhausted / Low Energy</option>
                    <option value="Agitated / Tense">Agitated / Tense</option>
                </select>
            </div>

            <div class="form-group">
                <label for="notes" class="form-label">Reflective Journal Notes</label>
                <textarea id="notes" name="notes" class="form-control" rows="3"
                          placeholder="What factors or thoughts are influencing how you feel right now?"></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Saving mood entry...">
                Save Mood Entry
            </button>
        </form>
    </section>

    <div class="stack-col">
        <section class="card" style="margin-bottom: 0;">
            <h3 class="card-title" style="margin-bottom: 1rem;">Valence &amp; Energy Trends</h3>
            <div class="chart-box chart-box-sm">
                <canvas id="moodChart"></canvas>
            </div>
        </section>

        <section class="card" style="margin-bottom: 0;">
            <h3 class="card-title" style="margin-bottom: 1rem;">Past Entries (${fn:length(entries)})</h3>
            <c:choose>
                <c:when test="${not empty entries}">
                    <div class="list-stack" style="max-height: 360px; overflow-y: auto;">
                        <c:forEach var="m" items="${entries}">
                            <div class="list-item-card">
                                <div class="card-header-row" style="margin-bottom: 0.35rem;">
                                    <div class="btn-group">
                                        <strong>${m.primaryEmotion}</strong>
                                        <span class="badge badge-info">Score: ${m.score}/10</span>
                                        <span class="badge badge-success">Energy: ${m.energyLevel}/10</span>
                                    </div>
                                    <span class="stat-subtext">${m.recordedAt}</span>
                                </div>
                                <c:if test="${not empty m.notes}">
                                    <p class="stat-subtext" style="color: var(--text-body); margin-top: 0.35rem;">${m.notes}</p>
                                </c:if>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <p class="stat-subtext" style="text-align: center; padding: 1.5rem 0;">No mood entries recorded yet.</p>
                </c:otherwise>
            </c:choose>
        </section>
    </div>
</div>

<script>
const ctxM = document.getElementById('moodChart').getContext('2d');
new Chart(ctxM, {
    type: 'line',
    data: {
        labels: [
            <c:forEach var="m" items="${entries}" varStatus="st">
                "${m.recordedAt}"<c:if test="${!st.last}">,</c:if>
            </c:forEach>
        ],
        datasets: [
            {
                label: 'Mood Score (1-10)',
                data: [
                    <c:forEach var="m" items="${entries}" varStatus="st">
                        ${m.score}<c:if test="${!st.last}">,</c:if>
                    </c:forEach>
                ],
                borderColor: '#0369a1',
                backgroundColor: 'rgba(3, 105, 161, 0.12)',
                tension: 0.3
            },
            {
                label: 'Energy (1-10)',
                data: [
                    <c:forEach var="m" items="${entries}" varStatus="st">
                        ${m.energyLevel}<c:if test="${!st.last}">,</c:if>
                    </c:forEach>
                ],
                borderColor: '#047857',
                backgroundColor: 'rgba(4, 120, 87, 0.12)',
                tension: 0.3
            }
        ]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        scales: { y: { min: 0, max: 10 } }
    }
});
</script>

<jsp:include page="../layout/footer.jsp" />
