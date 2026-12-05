<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${sessionTemplate.title} - Virtual Reality Session</title>
    <script src="https://aframe.io/releases/1.5.0/aframe.min.js"></script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
    <style>
        body {
            margin: 0;
            overflow: hidden;
            background: #020617;
            font-family: 'Inter', system-ui, -apple-system, sans-serif;
        }
        .hud-overlay {
            position: fixed;
            top: 16px;
            left: 16px;
            z-index: 999;
            background: rgba(15, 23, 42, 0.88);
            backdrop-filter: blur(8px);
            padding: 0.9rem 1.25rem;
            border-radius: 12px;
            color: #ffffff;
            border: 1px solid rgba(255, 255, 255, 0.16);
            max-width: min(360px, calc(100vw - 32px));
            pointer-events: auto;
        }
        .emergency-btn {
            position: fixed;
            bottom: 24px;
            right: 24px;
            z-index: 999;
            background: #b91c1c;
            color: #ffffff;
            border: 2px solid #f87171;
            padding: 0.9rem 1.5rem;
            border-radius: 9999px;
            font-size: 1rem;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 10px 25px -5px rgba(185, 28, 28, 0.55);
            transition: transform 0.15s ease, background-color 0.15s ease;
        }
        .emergency-btn:hover { background: #991b1b; transform: scale(1.04); }
        .modal-overlay {
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, 0.84);
            backdrop-filter: blur(6px);
            z-index: 1000;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 1rem;
        }
        .modal-card {
            background: #ffffff;
            border-radius: 16px;
            padding: 2rem;
            max-width: 520px;
            width: 100%;
            text-align: center;
            color: #0f172a;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.35);
            max-height: 92vh;
            overflow-y: auto;
        }
        .readiness-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 0.75rem;
            margin: 1.25rem 0;
            text-align: left;
        }
        .readiness-item {
            background: #f8fafc;
            border: 1px solid #d8e2ec;
            padding: 0.75rem;
            border-radius: 8px;
            font-size: 0.8rem;
        }
        .readiness-label {
            font-weight: 700;
            color: #334155;
            display: block;
            margin-bottom: 0.2rem;
        }
        .readiness-val {
            font-weight: 700;
        }
        @media (max-width: 540px) {
            .modal-card { padding: 1.35rem 1.1rem; }
            .readiness-grid { grid-template-columns: 1fr; }
            .hud-overlay { top: 10px; left: 10px; right: 10px; max-width: none; padding: 0.75rem 1rem; }
            .emergency-btn { left: 16px; right: 16px; bottom: 16px; width: calc(100vw - 32px); text-align: center; }
        }
    </style>
</head>
<body>

<!-- INSECURE ORIGIN MODAL (shown if HTTP on LAN) -->
<div id="insecureOriginModal" class="modal-overlay" style="display: none;" role="dialog" aria-modal="true" aria-labelledby="insecureHeading">
    <div class="modal-card" style="border-top: 5px solid #b45309;">
        <div style="font-size: 2.75rem; margin-bottom: 0.5rem;" aria-hidden="true">🔒</div>
        <h2 id="insecureHeading" style="font-size: 1.35rem; font-weight: 700; margin-bottom: 0.5rem;">
            WebXR &amp; Sensor Security Notice
        </h2>
        <p style="color: #475569; font-size: 0.88rem; line-height: 1.5; margin-bottom: 1.15rem;">
            Modern mobile browsers (Chrome on Android, Safari on iOS, Meta Quest Browser) require an <strong>encrypted HTTPS origin</strong>
            to enter stereoscopic VR mode and grant access to device orientation/gyroscope sensors over a local network IP.
        </p>

        <div class="alert alert-info" style="text-align: left; font-size: 0.83rem; margin-bottom: 1.25rem;">
            <span><strong>Recommended for full VR:</strong> Switch to the secure HTTPS server on port <strong>8443</strong>. On the local certificate warning, tap <em>"Advanced" &rarr; "Proceed"</em>.</span>
        </div>

        <div class="stack-col-sm">
            <button type="button" id="btnOpenSecure" class="btn btn-primary btn-block" onclick="redirectToHttps()">
                🔒 Open Secure Version (HTTPS :8443)
            </button>
            <button type="button" class="btn btn-outline btn-block" onclick="dismissInsecureWarning()">
                🌐 Continue in 360° Touch/Mouse Mode (No Sensors)
            </button>
            <a href="${pageContext.request.contextPath}/simulator" class="btn btn-outline btn-block">
                💻 Open VR Headset Simulator Mode
            </a>
        </div>
    </div>
</div>

<!-- Pre-Session Rating & Hardware Readiness Modal -->
<div id="preSessionModal" class="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="preSessionHeading">
    <div class="modal-card">
        <h1 id="preSessionHeading" style="font-size: 1.4rem; font-weight: 700; margin-bottom: 0.45rem;">Pre-Session Readiness</h1>
        <p style="color: #475569; font-size: 0.88rem; margin-bottom: 0.9rem;">
            Before entering VR, rate your current anxiety or stress level from 1 (Completely Relaxed) to 10 (Extreme Distress).
        </p>

        <div class="readiness-grid">
            <div class="readiness-item">
                <span class="readiness-label">Security Origin</span>
                <span id="readinessSecurity" class="readiness-val" style="color: #475569;">Checking...</span>
            </div>
            <div class="readiness-item">
                <span class="readiness-label">WebXR Support</span>
                <span id="readinessXr" class="readiness-val" style="color: #475569;">Checking...</span>
            </div>
            <div class="readiness-item">
                <span class="readiness-label">Motion Sensors</span>
                <span id="readinessSensors" class="readiness-val" style="color: #475569;">Checking...</span>
            </div>
            <div class="readiness-item">
                <span class="readiness-label">Spatial Audio</span>
                <span id="readinessAudio" class="readiness-val" style="color: #047857;">✅ Ready</span>
            </div>
        </div>

        <div style="margin-bottom: 1.5rem;">
            <label for="preStressInput" class="form-label">Current Stress Level (1 - 10)</label>
            <div id="preStressDisplay" style="font-size: 2.75rem; font-weight: 800; color: #0369a1; margin-bottom: 0.25rem;">5</div>
            <input type="range" id="preStressInput" min="1" max="10" value="5" class="range-input" style="width: 100%;"
                   oninput="document.getElementById('preStressDisplay').innerText = this.value" />
            <div style="display: flex; justify-content: space-between; font-size: 0.78rem; color: #475569; margin-top: 0.25rem;">
                <span>1 - Peaceful</span>
                <span>5 - Moderate</span>
                <span>10 - Severe</span>
            </div>
        </div>

        <button type="button" class="btn btn-primary btn-block" onclick="requestSensorsAndStart()">
            Enter Virtual Reality &rarr;
        </button>
    </div>
</div>

<!-- Post-Session Rating Modal -->
<div id="postSessionModal" class="modal-overlay" style="display: none;" role="dialog" aria-modal="true" aria-labelledby="postSessionHeading">
    <div class="modal-card">
        <h2 id="postSessionHeading" style="font-size: 1.4rem; font-weight: 700; margin-bottom: 0.45rem;">Session Concluded</h2>
        <p style="color: #475569; font-size: 0.9rem; margin-bottom: 1.25rem;">
            Rate your post-session stress level to calculate your therapeutic desensitization score.
        </p>

        <form action="${pageContext.request.contextPath}/vr/launch" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="sessionId" value="${sessionTemplate.id}" />
            <input type="hidden" id="formPreStress" name="preStressScore" value="5" />
            <input type="hidden" id="formDuration" name="durationSeconds" value="0" />
            <input type="hidden" id="formAvgHr" name="avgHeartRate" value="72" />
            <input type="hidden" id="formPeakHr" name="peakHeartRate" value="84" />
            <input type="hidden" id="formEmergency" name="emergencyStopped" value="false" />
            <input type="hidden" id="formReason" name="stopReason" value="" />

            <div>
                <label for="postStressInput" class="form-label">Post-Session Stress Rating (1 - 10)</label>
                <div id="postStressDisplay" style="font-size: 2.75rem; font-weight: 800; color: #047857; margin-bottom: 0.35rem;">3</div>
                <input type="range" id="postStressInput" name="postStressScore" min="1" max="10" value="3" class="range-input"
                       style="width: 100%; accent-color: #047857;"
                       oninput="document.getElementById('postStressDisplay').innerText = this.value" />
            </div>

            <div class="form-group" style="text-align: left;">
                <label for="completionNotes" class="form-label">Subjective Experience Notes</label>
                <textarea id="completionNotes" name="completionNotes" class="form-control" rows="2"
                          placeholder="How did this session feel?"></textarea>
            </div>

            <button type="submit" class="btn btn-success btn-block" data-loading-text="Saving results...">
                Save Results &amp; View Summary &rarr;
            </button>
        </form>
    </div>
</div>

<!-- 2D HUD Info Overlay -->
<div class="hud-overlay">
    <div style="font-weight: 700; font-size: 0.98rem;">${sessionTemplate.title}</div>
    <div style="font-size: 0.8rem; color: #cbd5e1; margin-top: 0.25rem;">
        Environment: <strong>${sessionTemplate.vrEnvironment.displayName}</strong> &bull; Intensity: <strong>${sessionTemplate.intensityLevel}/5</strong>
    </div>
    <div style="font-size: 1.35rem; font-weight: 800; color: #38bdf8; margin-top: 0.4rem;" id="hudTimer">00:00</div>
    <div id="hudPrompt" role="status" aria-live="polite"
         style="display: none; background: rgba(67, 56, 202, 0.45); border: 1px solid #818cf8; padding: 0.5rem; border-radius: 6px; font-size: 0.85rem; margin-top: 0.5rem; color: #e0e7ff;"></div>
</div>

<!-- EMERGENCY STOP BUTTON -->
<button type="button" id="emergencyStopBtn" class="emergency-btn" onclick="triggerEmergencyStop()">
    🛑 I NEED TO STOP
</button>

<!-- A-FRAME 3D WEBXR SCENE -->
<a-scene embedded style="width: 100vw; height: 100vh;">
    <a-sky id="vrSky" color="#87ceeb"></a-sky>
    <a-plane id="vrGround" position="0 0 -4" rotation="-90 0 0" width="100" height="100" color="#e0f2fe"></a-plane>

    <c:if test="${sessionTemplate.guidedBreathingEnabled}">
        <a-sphere id="breathingSphere" position="0 1.6 -3" radius="0.4" color="#0d9488" material="opacity: 0.8; transparent: true">
            <a-animation attribute="scale"
                         dur="4000"
                         from="1 1 1"
                         to="1.8 1.8 1.8"
                         direction="alternate"
                         repeat="indefinite"
                         easing="ease-in-out">
            </a-animation>
        </a-sphere>
    </c:if>

    <a-light type="ambient" color="#ffffff" intensity="0.8"></a-light>
    <a-light type="directional" position="-1 2 1" intensity="0.5"></a-light>

    <a-entity id="rig" position="0 1.6 0">
        <a-camera id="mainCamera" look-controls="touchEnabled: true; mouseEnabled: true" wasd-controls position="0 0 0">
            <a-text id="vrHudText" value="" position="0 0.4 -1.5" align="center" color="#ffffff" width="2" visible="false"></a-text>
        </a-camera>
    </a-entity>
</a-scene>

<script src="${pageContext.request.contextPath}/static/js/app.js"></script>
<script>
let startTime = 0;
let timerInterval = null;
let elapsedSeconds = 0;
const isLocalhost = (location.hostname === 'localhost' || location.hostname === '127.0.0.1');
const isSecure = window.isSecureContext || location.protocol === 'https:';

function runReadinessCheck() {
    const secEl = document.getElementById('readinessSecurity');
    if (isSecure) {
        secEl.innerText = isLocalhost ? '✅ Localhost (Secure)' : '✅ HTTPS (Secure)';
        secEl.style.color = '#047857';
    } else {
        secEl.innerText = '⚠️ Insecure HTTP';
        secEl.style.color = '#b45309';
    }

    const xrEl = document.getElementById('readinessXr');
    if (navigator.xr) {
        navigator.xr.isSessionSupported('immersive-vr')
            .then(supported => {
                xrEl.innerText = supported ? '✅ Immersive VR Ready' : 'ℹ️ 360° Non-VR Ready';
                xrEl.style.color = supported ? '#047857' : '#0369a1';
            })
            .catch(() => {
                xrEl.innerText = 'ℹ️ 360° Orbit Mode';
                xrEl.style.color = '#475569';
            });
    } else {
        xrEl.innerText = isSecure ? 'ℹ️ 360° Drag Look' : '⚠️ Blocked by HTTP';
        xrEl.style.color = isSecure ? '#0369a1' : '#b91c1c';
    }

    const sensorEl = document.getElementById('readinessSensors');
    if (window.DeviceOrientationEvent || window.DeviceMotionEvent) {
        sensorEl.innerText = isSecure ? '✅ Available' : '⚠️ Disabled (HTTP)';
        sensorEl.style.color = isSecure ? '#047857' : '#b45309';
    } else {
        sensorEl.innerText = 'ℹ️ Touch/Mouse Look';
        sensorEl.style.color = '#475569';
    }

    const audioEl = document.getElementById('readinessAudio');
    if (window.AudioContext || window.webkitAudioContext) {
        audioEl.innerText = '✅ Available';
        audioEl.style.color = '#047857';
    } else {
        audioEl.innerText = 'ℹ️ Standard';
        audioEl.style.color = '#475569';
    }

    if (!isSecure && !isLocalhost) {
        document.getElementById('insecureOriginModal').style.display = 'flex';
        document.getElementById('preSessionModal').style.display = 'none';
    }
}

function redirectToHttps() {
    const port = (location.port === '8080' || location.port === '') ? '8443' : location.port;
    window.location.href = 'https://' + location.hostname + ':' + port + location.pathname + location.search;
}

function dismissInsecureWarning() {
    document.getElementById('insecureOriginModal').style.display = 'none';
    document.getElementById('preSessionModal').style.display = 'flex';
}

function requestSensorsAndStart() {
    if (typeof DeviceOrientationEvent !== 'undefined' && typeof DeviceOrientationEvent.requestPermission === 'function') {
        DeviceOrientationEvent.requestPermission()
            .then(() => startSession())
            .catch(() => startSession());
    } else if (typeof DeviceMotionEvent !== 'undefined' && typeof DeviceMotionEvent.requestPermission === 'function') {
        DeviceMotionEvent.requestPermission()
            .then(() => startSession())
            .catch(() => startSession());
    } else {
        startSession();
    }
}

const config = ${configJson};
if (config.skyColor) {
    document.getElementById('vrSky').setAttribute('color', config.skyColor);
}
if (config.groundColor) {
    document.getElementById('vrGround').setAttribute('color', config.groundColor);
}

function startSession() {
    const pre = document.getElementById('preStressInput').value;
    document.getElementById('formPreStress').value = pre;
    document.getElementById('preSessionModal').style.display = 'none';

    startTime = Date.now();
    timerInterval = setInterval(() => {
        elapsedSeconds++;
        const m = String(Math.floor(elapsedSeconds / 60)).padStart(2, '0');
        const s = String(elapsedSeconds % 60).padStart(2, '0');
        document.getElementById('hudTimer').innerText = m + ':' + s;
    }, 1000);

    <c:if test="${not empty liveSession}">
    setInterval(pollTherapistCommands, 2000);
    </c:if>
}

function concludeSession() {
    clearInterval(timerInterval);
    document.getElementById('formDuration').value = elapsedSeconds;
    document.getElementById('postSessionModal').style.display = 'flex';
}

function triggerEmergencyStop() {
    clearInterval(timerInterval);
    const btn = document.getElementById('emergencyStopBtn');
    if (btn) {
        btn.disabled = true;
        btn.innerText = 'Halting Session...';
    }
    const groundingUrl = '${pageContext.request.contextPath}/patient/emergency-grounding?sessionId=${sessionTemplate.id}';
    <c:choose>
        <c:when test="${not empty liveSession}">
        fetch('${pageContext.request.contextPath}/api/emergency-stop', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'X-Requested-With': 'XMLHttpRequest'
            },
            body: 'liveSessionId=${liveSession.id}&reason=' + encodeURIComponent('Patient pressed in-VR emergency stop button')
        }).finally(() => {
            window.location.href = groundingUrl;
        });
        </c:when>
        <c:otherwise>
        window.location.href = groundingUrl;
        </c:otherwise>
    </c:choose>
}

function pollTherapistCommands() {
    fetch('${pageContext.request.contextPath}/api/commands?liveSessionId=${liveSession.id}')
        .then(r => r.json())
        .then(data => {
            const cmds = Array.isArray(data) ? data : (data.commands || []);
            cmds.forEach(cmd => {
                if (cmd.type === 'SHOW_MESSAGE' || cmd.type === 'PROMPT') {
                    const txt = cmd.payload;
                    document.getElementById('hudPrompt').style.display = 'block';
                    document.getElementById('hudPrompt').innerText = 'Therapist: ' + txt;
                    const vrText = document.getElementById('vrHudText');
                    vrText.setAttribute('value', txt);
                    vrText.setAttribute('visible', 'true');
                    setTimeout(() => {
                        document.getElementById('hudPrompt').style.display = 'none';
                        vrText.setAttribute('visible', 'false');
                    }, 8000);
                } else if (cmd.type === 'START_BREATHING' || cmd.type === 'STOP_BREATHING') {
                    const sphere = document.getElementById('breathingSphere');
                    if (sphere) {
                        sphere.setAttribute('visible', cmd.type === 'START_BREATHING' ? 'true' : 'false');
                    }
                } else if (cmd.type === 'EMERGENCY_STOP') {
                    alert('Your therapist has safely concluded this session.');
                    window.location.href = '${pageContext.request.contextPath}/patient/emergency-grounding?sessionId=${sessionTemplate.id}';
                }
            });
        })
        .catch(console.error);
}

setTimeout(() => {
    if (elapsedSeconds > 0) concludeSession();
}, (${sessionTemplate.defaultDurationMinutes} * 60 * 1000));

window.addEventListener('DOMContentLoaded', runReadinessCheck);
</script>
</body>
</html>
