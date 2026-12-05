<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
            <c:set var="pageTitle" value="Patient Wellbeing Portal" />
            <jsp:include page="../layout/header.jsp" />

            <div class="page-header">
                <div>
                    <h1 class="page-title">Patient Wellness Hub</h1>
                    <p class="page-subtitle">
                        Welcome, <strong>${sessionScope.currentUser.fullName}</strong>. Track your progress, launch VR
                        desensitization, and view earned achievements.
                    </p>
                </div>
                <a href="${pageContext.request.contextPath}/vr/launch" class="btn btn-secondary">
                    🥽 Launch VR Session
                </a>
            </div>

            <div class="stat-grid">
                <div class="stat-card">
                    <div class="stat-label">Completed Sessions</div>
                    <div class="stat-value">${fn:length(completedResults)}</div>
                    <div class="stat-subtext" style="color: var(--success);">Total VR exposures</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Connected Devices</div>
                    <div class="stat-value stat-value-teal">${fn:length(devices)}</div>
                    <div class="stat-subtext">
                        <a href="${pageContext.request.contextPath}/patient/device-pairing">Pair New Headset &rarr;</a>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Earned Badges</div>
                    <div class="stat-value stat-value-warning">${fn:length(badges)}</div>
                    <div class="stat-subtext">Milestones achieved</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">Due Homework</div>
                    <div class="stat-value stat-value-accent">${fn:length(homeworkList)}</div>
                    <div class="stat-subtext">Active assignments</div>
                </div>
            </div>

            <section class="card" aria-labelledby="badges-heading">
                <h2 id="badges-heading" class="card-title" style="margin-bottom: 1rem;">Achievement Badges &amp;
                    Milestones</h2>
                <c:choose>
                    <c:when test="${not empty badges}">
                        <div class="btn-group" style="gap: 0.9rem;">
                            <c:forEach var="b" items="${badges}">
                                <div
                                    style="background: #fefce8; border: 1px solid #fde047; padding: 0.9rem 1.15rem; border-radius: 10px; display: flex; align-items: center; gap: 0.75rem;">
                                    <span style="font-size: 1.55rem;" aria-hidden="true">🏅</span>
                                    <div>
                                        <div style="font-weight: 700; color: #713f12; font-size: 0.95rem;">${b.title}
                                        </div>
                                        <div style="color: #854d0e; font-size: 0.8rem;">${b.description}</div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <p class="stat-subtext">Complete your first VR session to unlock your initial milestone badge!
                        </p>
                    </c:otherwise>
                </c:choose>
            </section>

            <div class="split-layout-wide">
                <section class="card" style="margin-bottom: 0;">
                    <h2 class="card-title" style="margin-bottom: 1rem;">Recent Session Log</h2>
                    <c:choose>
                        <c:when test="${not empty completedResults}">
                            <div class="table-responsive">
                                <table class="table">
                                    <thead>
                                        <tr>
                                            <th>Date</th>
                                            <th>Duration</th>
                                            <th>Stress (Pre &rarr; Post)</th>
                                            <th>Mitigation</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="res" items="${completedResults}">
                                            <tr>
                                                <td>${res.completedAt}</td>
                                                <td><strong>${res.durationSeconds / 60} min</strong></td>
                                                <td>
                                                    <span
                                                        style="color: var(--danger); font-weight: 700;">${res.preStressScore}</span>
                                                    &rarr;
                                                    <span
                                                        style="color: var(--success); font-weight: 700;">${res.postStressScore}</span>
                                                </td>
                                                <td style="font-weight: 700; color: var(--primary);">
                                                    -${res.preStressScore - res.postStressScore} pts
                                                    (${res.improvementPercentage}%)
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No completed sessions
                                recorded yet.</p>
                        </c:otherwise>
                    </c:choose>
                </section>

                <div class="stack-col">
                    <section class="card" style="margin-bottom: 0;">
                        <h3 class="card-title" style="margin-bottom: 1rem;">Self-Care &amp; Practice</h3>
                        <div class="stack-col-sm">
                            <a href="${pageContext.request.contextPath}/patient/mood-journal"
                                class="btn btn-primary btn-block">📝 Daily Mood Journal</a>
                            <a href="${pageContext.request.contextPath}/patient/thought-record"
                                class="btn btn-secondary btn-block">🧠 CBT Thought Record</a>
                            <a href="${pageContext.request.contextPath}/patient/device-pairing"
                                class="btn btn-accent btn-block">📱 VR Headset Pairing</a>
                            <a href="${pageContext.request.contextPath}/patient/emergency-grounding"
                                class="btn btn-danger btn-block">🛑 Emergency Grounding</a>
                        </div>
                    </section>

                    <div class="card-safe">
                        <h4 style="font-size: 0.92rem; font-weight: 700; margin-bottom: 0.25rem;">Comfort First</h4>
                        <p style="font-size: 0.83rem; line-height: 1.5;">
                            Remember you can remove your VR headset or press the in-VR red distress button at any
                            second. Your safety is paramount.
                        </p>
                    </div>
                </div>
            </div>

            <jsp:include page="../layout/footer.jsp" />