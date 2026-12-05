<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Clinical Progress Analytics" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Patient Clinical Analytics Dashboard</h1>
        <p class="page-subtitle">
            Longitudinal biometrics, pre/post autonomic stress mitigation curves, and formal clinical reports.
        </p>
    </div>

    <c:if test="${not empty selectedPatient}">
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/therapist/report?patientId=${selectedPatient.id}&format=csv"
               class="btn btn-primary btn-sm">📥 Download CSV Log</a>
            <a href="${pageContext.request.contextPath}/therapist/report?patientId=${selectedPatient.id}&format=txt"
               class="btn btn-secondary btn-sm">📄 Download Clinical Summary</a>
        </div>
    </c:if>
</div>

<section class="card" style="padding: 1rem 1.25rem;">
    <form action="${pageContext.request.contextPath}/therapist/progress" method="get" class="btn-group">
        <label for="patientSelector" class="form-label" style="margin: 0;">Active Patient:</label>
        <select id="patientSelector" name="patientId" class="form-control" style="max-width: 340px;" onchange="this.form.submit()">
            <c:forEach var="p" items="${patients}">
                <option value="${p.id}" ${p.id == selectedPatient.id ? 'selected' : ''}>${p.fullName} (${p.username})</option>
            </c:forEach>
        </select>
    </form>
</section>

<c:choose>
    <c:when test="${not empty progress}">
        <div class="stat-grid-5">
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Completion Rate</div>
                <div class="stat-value">${progress.completionRate}%</div>
                <div class="stat-subtext">${progress.totalCompleted} / ${progress.totalAssigned} Sessions</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Average Pre-Stress</div>
                <div class="stat-value stat-value-danger">${progress.averagePreStress}</div>
                <div class="stat-subtext">Baseline Distress (/10)</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Average Post-Stress</div>
                <div class="stat-value stat-value-green">${progress.averagePostStress}</div>
                <div class="stat-subtext">Post-Session State (/10)</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Mean Improvement</div>
                <div class="stat-value stat-value-accent">${progress.improvementPercentage}%</div>
                <div class="stat-subtext">Autonomic Mitigation</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Clinical Trend</div>
                <div class="stat-value stat-value-teal" style="font-size: 1.15rem; margin-top: 0.65rem;">${progress.overallTrend}</div>
                <div class="stat-subtext">Algorithmic Classification</div>
            </div>
        </div>

        <section class="card">
            <h2 class="card-title" style="margin-bottom: 1.25rem;">Pre vs Post Session Stress Trajectory</h2>
            <div class="chart-box chart-box-lg">
                <canvas id="progressChart"></canvas>
            </div>
        </section>

        <script>
        const ctxP = document.getElementById('progressChart').getContext('2d');
        new Chart(ctxP, {
            type: 'bar',
            data: {
                labels: [
                    <c:forEach var="lbl" items="${progress.chartLabels}" varStatus="st">
                        "${lbl}"<c:if test="${!st.last}">,</c:if>
                    </c:forEach>
                ],
                datasets: [
                    {
                        label: 'Pre-Session Stress (1-10)',
                        data: [
                            <c:forEach var="pt" items="${progress.preStressPoints}" varStatus="st">
                                ${pt}<c:if test="${!st.last}">,</c:if>
                            </c:forEach>
                        ],
                        backgroundColor: 'rgba(185, 28, 28, 0.65)',
                        borderColor: '#b91c1c',
                        borderWidth: 1
                    },
                    {
                        label: 'Post-Session Stress (1-10)',
                        data: [
                            <c:forEach var="pt" items="${progress.postStressPoints}" varStatus="st">
                                ${pt}<c:if test="${!st.last}">,</c:if>
                            </c:forEach>
                        ],
                        backgroundColor: 'rgba(4, 120, 87, 0.65)',
                        borderColor: '#047857',
                        borderWidth: 1
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { min: 0, max: 10, title: { display: true, text: 'Subjective Units of Distress (SUDs)' } }
                }
            }
        });
        </script>

        <section class="card">
            <h2 class="card-title" style="margin-bottom: 1.25rem;">Completed Session Log</h2>
            <c:choose>
                <c:when test="${not empty progress.results}">
                    <div class="table-responsive">
                        <table class="table">
                            <thead>
                                <tr>
                                    <th>Date</th>
                                    <th>Duration</th>
                                    <th>Pre-Stress</th>
                                    <th>Post-Stress</th>
                                    <th>Delta</th>
                                    <th>Improvement</th>
                                    <th>Vitals (Avg/Peak)</th>
                                    <th>Status</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="res" items="${progress.results}">
                                    <tr>
                                        <td>${res.completedAt}</td>
                                        <td><strong>${res.durationSeconds / 60} mins</strong></td>
                                        <td style="color: var(--danger); font-weight: 700;">${res.preStressScore} / 10</td>
                                        <td style="color: var(--success); font-weight: 700;">${res.postStressScore} / 10</td>
                                        <td style="font-weight: 700; color: ${res.stressDelta <= 0 ? 'var(--success)' : 'var(--danger)'};">
                                            -${res.preStressScore - res.postStressScore}
                                        </td>
                                        <td style="font-weight: 700; color: var(--primary);">${res.improvementPercentage}%</td>
                                        <td>${res.averageHeartRate} / ${res.peakHeartRate} bpm</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${res.emergencyStopped}">
                                                    <span class="badge badge-danger">ABORTED</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="badge badge-success">COMPLETED</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:when>
                <c:otherwise>
                    <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No completed sessions recorded yet for this patient.</p>
                </c:otherwise>
            </c:choose>
        </section>
    </c:when>
    <c:otherwise>
        <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No patient selected.</p>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp" />
