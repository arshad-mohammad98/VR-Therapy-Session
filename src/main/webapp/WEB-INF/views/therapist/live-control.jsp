<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Live Session Control Room" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Live Remote-Guided Control Room</h1>
        <p class="page-subtitle">
            Real-time biometric telemetry, procedural stimulus steering, and crisis safety override.
        </p>
    </div>
    <c:if test="${not empty activeSession}">
        <div class="btn-group">
            <span class="badge ${activeSession.state == 'ACTIVE' ? 'badge-success' : 'badge-danger'}" style="font-size: 0.85rem; padding: 0.4rem 0.85rem;">
                ● STATE: ${activeSession.state}
            </span>
            <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="display: inline;"
                  onsubmit="return confirm('Trigger emergency abort? This will halt VR and alert safety teams.');">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                <input type="hidden" name="action" value="emergencyStop" />
                <input type="hidden" name="sessionId" value="${activeSession.id}" />
                <button type="submit" class="btn btn-danger">🛑 EMERGENCY STOP</button>
            </form>
        </div>
    </c:if>
</div>

<c:choose>
    <c:when test="${not empty activeSession}">
        <div class="stat-grid">
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Heart Rate</div>
                <div id="liveBpm" class="stat-value stat-value-danger">-- bpm</div>
                <div class="stat-subtext">Target: 60 - 90 bpm</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Stress Index</div>
                <div id="liveStress" class="stat-value stat-value-warning">-- / 10</div>
                <div class="stat-subtext">GSR / Subjective Gauge</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Current Intensity</div>
                <div id="liveIntensity" class="stat-value">${activeSession.currentIntensity} / 5</div>
                <div class="stat-subtext">Stimulus Exposure Tier</div>
            </div>
            <div class="stat-card" style="text-align: center;">
                <div class="stat-label">Elapsed Timer</div>
                <div id="liveTimer" class="stat-value stat-value-green">00:00</div>
                <div class="stat-subtext">Active Immersion Time</div>
            </div>
        </div>

        <div class="split-layout-wide">
            <section class="card" style="margin-bottom: 0;">
                <div class="card-header-row">
                    <h2 class="card-title">Physiological Vitals Stream (2s AJAX Polling)</h2>
                    <span id="streamStatus" class="badge badge-info" aria-live="polite">⏳ Connecting...</span>
                </div>
                <div class="chart-box">
                    <canvas id="telemetryChart"></canvas>
                </div>
            </section>

            <section class="card stack-col" style="margin-bottom: 0;">
                <h2 class="card-title">Live Parameter Steering</h2>

                <div>
                    <span class="form-label" style="margin-bottom: 0.5rem;">Adjust Intensity (Tier 1 - 5)</span>
                    <div class="btn-group">
                        <c:forEach var="lvl" begin="1" end="5">
                            <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="flex: 1; min-width: 44px;">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                <input type="hidden" name="action" value="changeIntensity" />
                                <input type="hidden" name="sessionId" value="${activeSession.id}" />
                                <input type="hidden" name="intensity" value="${lvl}" />
                                <button type="submit" class="btn btn-sm btn-block ${activeSession.currentIntensity == lvl ? 'btn-primary' : 'btn-outline'}">
                                    ${lvl}
                                </button>
                            </form>
                        </c:forEach>
                    </div>
                </div>

                <div>
                    <label for="liveEnvironment" class="form-label" style="margin-bottom: 0.45rem;">Switch Environment</label>
                    <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="display: flex; gap: 0.5rem;">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                        <input type="hidden" name="action" value="changeEnvironment" />
                        <input type="hidden" name="sessionId" value="${activeSession.id}" />
                        <select id="liveEnvironment" name="environment" class="form-control" style="flex: 1;">
                            <c:forEach var="env" items="${environments}">
                                <option value="${env.name()}" ${activeSession.currentEnvironment == env ? 'selected' : ''}>${env.displayName}</option>
                            </c:forEach>
                        </select>
                        <button type="submit" class="btn btn-secondary">Switch</button>
                    </form>
                </div>

                <div class="list-item-card card-header-row" style="margin-bottom: 0;">
                    <div>
                        <div class="form-label">Guided Breathing Sphere</div>
                        <div class="stat-subtext">Status: ${activeSession.breathingGuideActive ? 'Active Pulsing' : 'Off'}</div>
                    </div>
                    <form action="${pageContext.request.contextPath}/therapist/live-control" method="post">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                        <input type="hidden" name="action" value="toggleBreathing" />
                        <input type="hidden" name="sessionId" value="${activeSession.id}" />
                        <input type="hidden" name="active" value="${!activeSession.breathingGuideActive}" />
                        <button type="submit" class="btn btn-sm ${activeSession.breathingGuideActive ? 'btn-warning' : 'btn-success'}">
                            ${activeSession.breathingGuideActive ? 'Stop Guide' : 'Start Guide'}
                        </button>
                    </form>
                </div>

                <div>
                    <label for="promptText" class="form-label" style="margin-bottom: 0.45rem;">Transmit Prompt to Patient VR HUD</label>
                    <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="display: flex; gap: 0.5rem;" data-validate="true">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                        <input type="hidden" name="action" value="sendPrompt" />
                        <input type="hidden" name="sessionId" value="${activeSession.id}" />
                        <input type="text" id="promptText" name="promptText" class="form-control" style="flex: 1;"
                               placeholder="e.g. Focus on your exhalation..." required />
                        <button type="submit" class="btn btn-accent">Send</button>
                    </form>
                </div>

                <div class="btn-group">
                    <c:choose>
                        <c:when test="${activeSession.state == 'ACTIVE'}">
                            <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="flex: 1;">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                <input type="hidden" name="action" value="pause" />
                                <input type="hidden" name="sessionId" value="${activeSession.id}" />
                                <button type="submit" class="btn btn-warning btn-block">⏸ Pause</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="flex: 1;">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                <input type="hidden" name="action" value="resume" />
                                <input type="hidden" name="sessionId" value="${activeSession.id}" />
                                <button type="submit" class="btn btn-success btn-block">▶ Resume</button>
                            </form>
                        </c:otherwise>
                    </c:choose>

                    <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" style="flex: 1;">
                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                        <input type="hidden" name="action" value="complete" />
                        <input type="hidden" name="sessionId" value="${activeSession.id}" />
                        <button type="submit" class="btn btn-primary btn-block">✓ Conclude Session</button>
                    </form>
                </div>
            </section>
        </div>

        <script>
        const ctx = document.getElementById('telemetryChart').getContext('2d');
        const telemetryChart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: [],
                datasets: [
                    {
                        label: 'Heart Rate (bpm)',
                        data: [],
                        borderColor: '#b91c1c',
                        backgroundColor: 'rgba(185, 28, 28, 0.1)',
                        tension: 0.3,
                        yAxisID: 'y'
                    },
                    {
                        label: 'Stress Index (1-10)',
                        data: [],
                        borderColor: '#b45309',
                        backgroundColor: 'rgba(180, 83, 9, 0.1)',
                        tension: 0.3,
                        yAxisID: 'y1'
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { type: 'linear', position: 'left', min: 40, max: 160, title: { display: true, text: 'BPM' } },
                    y1: { type: 'linear', position: 'right', min: 0, max: 10, grid: { drawOnChartArea: false }, title: { display: true, text: 'Stress' } }
                }
            }
        });

        let elapsedSeconds = 0;
        setInterval(() => {
            elapsedSeconds++;
            const m = String(Math.floor(elapsedSeconds / 60)).padStart(2, '0');
            const s = String(elapsedSeconds % 60).padStart(2, '0');
            document.getElementById('liveTimer').innerText = m + ':' + s;
        }, 1000);

        function pollTelemetry() {
            const statusEl = document.getElementById('streamStatus');
            fetch('${pageContext.request.contextPath}/api/telemetry?liveSessionId=${activeSession.id}')
                .then(res => {
                    if (!res.ok) throw new Error('HTTP ' + res.status);
                    return res.json();
                })
                .then(data => {
                    const hr = data.currentHeartRate || data.heartRate;
                    const stress = data.currentStressScore || data.stressRating;
                    if (hr) {
                        document.getElementById('liveBpm').innerText = hr + ' bpm';
                        document.getElementById('liveStress').innerText = stress + ' / 10';
                        statusEl.textContent = '● Live Stream Active';
                        statusEl.className = 'badge badge-success';

                        const now = new Date().toLocaleTimeString();
                        if (telemetryChart.data.labels.length > 20) {
                            telemetryChart.data.labels.shift();
                            telemetryChart.data.datasets[0].data.shift();
                            telemetryChart.data.datasets[1].data.shift();
                        }
                        telemetryChart.data.labels.push(now);
                        telemetryChart.data.datasets[0].data.push(hr);
                        telemetryChart.data.datasets[1].data.push(stress);
                        telemetryChart.update();
                    }
                })
                .catch(err => {
                    statusEl.textContent = '⚠️ Reconnecting...';
                    statusEl.className = 'badge badge-warning';
                    console.error('Telemetry polling error:', err);
                });
        }
        setInterval(pollTelemetry, 2000);
        pollTelemetry();
        </script>
    </c:when>
    <c:otherwise>
        <section class="auth-card auth-card-wide" style="text-align: center;">
            <div style="font-size: 3rem; margin-bottom: 0.75rem;" aria-hidden="true">⚡</div>
            <h2 style="font-size: 1.4rem; font-weight: 700;">No Live Session In Progress</h2>
            <p class="page-subtitle" style="margin-bottom: 1.75rem;">
                Select a patient and a configured protocol template to initiate a remote-guided live session.
            </p>

            <form action="${pageContext.request.contextPath}/therapist/live-control" method="post" class="form-stack" style="text-align: left;" data-validate="true">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                <input type="hidden" name="action" value="startNew" />

                <div class="form-group">
                    <label for="patientId" class="form-label">Patient</label>
                    <select id="patientId" name="patientId" class="form-control" required>
                        <c:forEach var="p" items="${patients}">
                            <option value="${p.id}">${p.fullName} (${p.username})</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label for="templateId" class="form-label">Protocol Template</label>
                    <select id="templateId" name="templateId" class="form-control" required onchange="syncTemplateDefaults(this)">
                        <c:forEach var="tpl" items="${sessionTemplates}">
                            <option value="${tpl.id}" data-env="${tpl.vrEnvironment.name()}" data-intensity="${tpl.intensityLevel}">${tpl.title} (${tpl.conditionType.displayName})</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-row-2">
                    <div class="form-group">
                        <label for="environment" class="form-label">Starting Environment</label>
                        <select id="environment" name="environment" class="form-control" required>
                            <c:forEach var="env" items="${environments}">
                                <option value="${env.name()}">${env.displayName}</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="intensity" class="form-label">Starting Intensity</label>
                        <select id="intensity" name="intensity" class="form-control" required>
                            <option value="1">1 - Minimal</option>
                            <option value="2" selected>2 - Mild</option>
                            <option value="3">3 - Moderate</option>
                            <option value="4">4 - High</option>
                            <option value="5">5 - Maximum</option>
                        </select>
                    </div>
                </div>

                <button type="submit" class="btn btn-warning btn-block" data-loading-text="Starting live session...">
                    🚀 Launch Live Remote Session
                </button>
            </form>
            <script>
            function syncTemplateDefaults(selectElem) {
                if (!selectElem || selectElem.selectedIndex < 0) return;
                const opt = selectElem.options[selectElem.selectedIndex];
                if (opt) {
                    const env = opt.getAttribute('data-env');
                    const intensity = opt.getAttribute('data-intensity');
                    if (env) {
                        const envSelect = document.getElementById('environment');
                        if (envSelect) envSelect.value = env;
                    }
                    if (intensity) {
                        const intSelect = document.getElementById('intensity');
                        if (intSelect) intSelect.value = intensity;
                    }
                }
            }
            document.addEventListener('DOMContentLoaded', function() {
                const tplSelect = document.getElementById('templateId');
                if (tplSelect && tplSelect.options.length > 0) {
                    syncTemplateDefaults(tplSelect);
                }
            });
            </script>
        </section>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp" />
