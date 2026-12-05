<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="VR Headset Simulator & Virtual Biometrics" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Virtual Reality Headset &amp; Biometric Simulator</h1>
        <p class="page-subtitle">
            Emulate physical Meta Quest / WebXR client biometrics, test 6-digit code pairing, and receive live therapist commands without physical hardware.
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card stack-col" style="margin-bottom: 0;">
        <h2 class="card-title">Virtual Client Controller</h2>

        <!-- Step 1: Pair with 6-Digit Code -->
        <div class="list-item-card">
            <label for="simPairCode" class="form-label" style="margin-bottom: 0.5rem;">Step 1: Pair Simulated Device (6-Digit Code)</label>
            <div style="display: flex; flex-wrap: wrap; gap: 0.5rem;">
                <input type="text" id="simPairCode" class="form-control" placeholder="e.g. 842910" maxlength="6"
                       style="flex: 1; min-width: 140px; font-size: 1.05rem; letter-spacing: 2px; font-weight: 700; text-align: center;" />
                <button type="button" id="btnPairHeadset" class="btn btn-primary" onclick="pairSimulatedDevice()">
                    Pair Headset
                </button>
            </div>
            <div id="simPairStatus" class="stat-subtext" style="margin-top: 0.5rem;" aria-live="polite">Not paired yet.</div>
        </div>

        <!-- Step 2: Live Biometric Injection -->
        <div class="list-item-card">
            <div class="form-label" style="margin-bottom: 0.75rem;">Step 2: Biometric Stream Injection</div>

            <div class="form-group" style="margin-bottom: 0.9rem;">
                <label for="simBpm" class="form-label" style="display: flex; justify-content: space-between;">
                    <span>Heart Rate (bpm)</span>
                    <span id="simBpmVal" style="color: var(--danger); font-weight: 800;">76 bpm</span>
                </label>
                <input type="range" id="simBpm" min="50" max="150" value="76" class="range-input"
                       style="accent-color: var(--danger);"
                       oninput="document.getElementById('simBpmVal').innerText = this.value + ' bpm'" />
            </div>

            <div class="form-group" style="margin-bottom: 1rem;">
                <label for="simStress" class="form-label" style="display: flex; justify-content: space-between;">
                    <span>Subjective Stress (SUDs 1-10)</span>
                    <span id="simStressVal" style="color: var(--warning); font-weight: 800;">4 / 10</span>
                </label>
                <input type="range" id="simStress" min="1" max="10" value="4" class="range-input"
                       style="accent-color: var(--warning);"
                       oninput="document.getElementById('simStressVal').innerText = this.value + ' / 10'" />
            </div>

            <button type="button" id="telemetryToggleBtn" class="btn btn-success btn-block" onclick="toggleTelemetryStream()">
                ▶ Start 2s Background Heartbeat
            </button>
        </div>

        <!-- In-VR HUD Command Receiver -->
        <div class="sim-hud">
            <div class="stat-label" style="color: #cbd5e1;">Simulated Headset In-VR Display</div>
            <div id="simHudDisplay" class="sim-hud-screen" aria-live="polite">
                [VR Headset Ready - No Active Commands]
            </div>
        </div>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Active Therapist Live Sessions (${fn:length(activeLiveSessions)})</h2>

        <c:choose>
            <c:when test="${not empty activeLiveSessions}">
                <div class="list-stack">
                    <c:forEach var="ls" items="${activeLiveSessions}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0;">
                                <div>
                                    <h3 style="font-size: 1.05rem; font-weight: 700;">Live Session #${ls.id}</h3>
                                    <div class="stat-subtext" style="margin-top: 0.25rem;">
                                        State: <strong>${ls.state}</strong> &bull; Environment: <strong>${ls.currentEnvironment}</strong> &bull; Intensity: <strong>${ls.currentIntensity}/5</strong>
                                    </div>
                                </div>
                                <button type="button" class="btn btn-primary btn-sm" onclick="bindToLiveSession(${ls.id}, this)">
                                    Connect &rarr;
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div style="text-align: center; padding: 2rem 0; color: var(--text-muted);">
                    <p style="margin-bottom: 0.75rem;">No live sessions currently created by a therapist.</p>
                    <a href="${pageContext.request.contextPath}/therapist/live-control" style="font-weight: 600;">
                        Go to Live Control Room to launch a live session &rarr;
                    </a>
                </div>
            </c:otherwise>
        </c:choose>

        <div class="demo-box" style="margin-top: 1.5rem; line-height: 1.6;">
            <strong>How to Demo in Presentation:</strong>
            <ol style="margin-left: 1.25rem; margin-top: 0.5rem;">
                <li>Open this page (<code>/simulator</code>) in one browser tab or window.</li>
                <li>Log in as therapist (<code>therapist1</code> / <code>therapist123</code>) in another window and launch a session in the <strong>Live Control Room</strong>.</li>
                <li>Click <strong>Connect</strong> on the active live session above and start the heartbeat stream.</li>
                <li>Send prompts, change intensity, switch environments, or press Emergency Stop in the therapist view and watch them appear live!</li>
            </ol>
        </div>
    </section>
</div>

<script>
let boundLiveSessionId = null;
let telemetryTimer = null;
let commandTimer = null;

function pairSimulatedDevice() {
    const codeInput = document.getElementById('simPairCode');
    const statusEl = document.getElementById('simPairStatus');
    const btn = document.getElementById('btnPairHeadset');
    const code = codeInput.value.trim();

    if (!/^\d{6}$/.test(code)) {
        codeInput.classList.add('is-invalid');
        statusEl.textContent = 'Please enter a valid 6-digit numeric pairing code.';
        statusEl.style.color = 'var(--danger)';
        codeInput.focus();
        return;
    }
    codeInput.classList.remove('is-invalid');
    window.setButtonLoading(btn, true, 'Pairing...');

    fetch('${pageContext.request.contextPath}/api/device/pair', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'pairingCode=' + encodeURIComponent(code) + '&clientName=Simulated+Headset+Client'
    })
    .then(r => r.json())
    .then(data => {
        if (data.success) {
            statusEl.textContent = '✅ Paired successfully as ' + data.deviceName + ' (ID #' + data.deviceId + ')';
            statusEl.style.color = 'var(--success)';
        } else {
            statusEl.textContent = '❌ ' + (data.error || 'Failed to pair code.');
            statusEl.style.color = 'var(--danger)';
        }
    })
    .catch(() => {
        statusEl.textContent = '❌ Error contacting pairing endpoint.';
        statusEl.style.color = 'var(--danger)';
    })
    .finally(() => {
        window.setButtonLoading(btn, false);
    });
}

function bindToLiveSession(sessionId, btn) {
    boundLiveSessionId = sessionId;
    const display = document.getElementById('simHudDisplay');
    display.textContent = '✅ Connected to Live Session #' + sessionId + ' — Waiting for therapist steering...';
    display.style.color = '#7dd3fc';
    if (btn) {
        btn.textContent = '✓ Connected';
        btn.className = 'btn btn-success btn-sm';
    }
    startCommandListener();
}

function toggleTelemetryStream() {
    const btn = document.getElementById('telemetryToggleBtn');
    if (telemetryTimer) {
        clearInterval(telemetryTimer);
        telemetryTimer = null;
        btn.textContent = '▶ Start 2s Background Heartbeat';
        btn.className = 'btn btn-success btn-block';
    } else {
        telemetryTimer = setInterval(sendTelemetryTick, 2000);
        sendTelemetryTick();
        btn.textContent = '⏹ Stop Heartbeat Telemetry';
        btn.className = 'btn btn-danger btn-block';
    }
}

function sendTelemetryTick() {
    const bpm = document.getElementById('simBpm').value;
    const stress = document.getElementById('simStress').value;
    const liveParam = boundLiveSessionId ? '&liveSessionId=' + boundLiveSessionId : '';

    fetch('${pageContext.request.contextPath}/api/telemetry', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'heartRate=' + encodeURIComponent(bpm) + '&stressScore=' + encodeURIComponent(stress) + liveParam
    }).catch(console.error);
}

function startCommandListener() {
    if (commandTimer) {
        clearInterval(commandTimer);
    }
    commandTimer = setInterval(() => {
        if (!boundLiveSessionId) return;
        fetch('${pageContext.request.contextPath}/api/commands?liveSessionId=' + boundLiveSessionId)
            .then(r => r.json())
            .then(data => {
                const cmds = Array.isArray(data) ? data : (data.commands || []);
                cmds.forEach(cmd => {
                    const display = document.getElementById('simHudDisplay');
                    if (cmd.type === 'SHOW_MESSAGE' || cmd.type === 'PROMPT') {
                        display.textContent = '💬 Therapist Prompt: "' + cmd.payload + '"';
                    } else if (cmd.type === 'EMERGENCY_STOP') {
                        display.textContent = '🛑 EMERGENCY STOP ACTIVATED: ' + cmd.payload;
                        display.style.color = '#fca5a5';
                    } else if (cmd.type === 'CHANGE_INTENSITY' || cmd.type === 'SET_INTENSITY') {
                        display.textContent = '⚡ Intensity adjusted to ' + cmd.payload + '/5';
                    } else if (cmd.type === 'CHANGE_ENVIRONMENT') {
                        display.textContent = '🌍 Environment switched to ' + cmd.payload;
                    } else if (cmd.type === 'START_BREATHING' || cmd.type === 'STOP_BREATHING') {
                        display.textContent = '🫧 Guided Breathing Orb: ' + cmd.payload;
                    } else if (cmd.type === 'PAUSE_SESSION' || cmd.type === 'RESUME_SESSION') {
                        display.textContent = '⏯ Session State: ' + cmd.type.replace('_', ' ');
                    }
                });
            })
            .catch(console.error);
    }, 2000);
}
</script>

<jsp:include page="../layout/footer.jsp" />
