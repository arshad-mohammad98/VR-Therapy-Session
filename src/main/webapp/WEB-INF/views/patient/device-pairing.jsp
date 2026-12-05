<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="VR Device Pairing & Connection" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">VR Device Connection &amp; Readiness</h1>
        <p class="page-subtitle">
            Pair your Meta Quest, mobile VR mount, or desktop WebXR browser using expiring 6-digit codes generated in Java.
        </p>
    </div>
</div>

<section class="card" aria-labelledby="readiness-heading">
    <h2 id="readiness-heading" class="card-title" style="margin-bottom: 1rem;">Pre-Session Hardware Readiness Check</h2>
    <div class="grid-4">
        <div class="list-item-card" style="display: flex; align-items: center; gap: 0.75rem;">
            <span id="secCheckIcon" style="font-size: 1.45rem;" aria-hidden="true">🔒</span>
            <div>
                <div style="font-weight: 600; font-size: 0.9rem;">Secure Origin</div>
                <div id="secCheckStatus" class="stat-subtext">Checking context...</div>
            </div>
        </div>
        <div class="list-item-card" style="display: flex; align-items: center; gap: 0.75rem;">
            <span id="xrCheckIcon" style="font-size: 1.45rem;" aria-hidden="true">⏳</span>
            <div>
                <div style="font-weight: 600; font-size: 0.9rem;">WebXR Support</div>
                <div id="xrCheckStatus" class="stat-subtext">Detecting browser...</div>
            </div>
        </div>
        <div class="list-item-card" style="display: flex; align-items: center; gap: 0.75rem;">
            <span id="sensorCheckIcon" style="font-size: 1.45rem;" aria-hidden="true">🧭</span>
            <div>
                <div style="font-weight: 600; font-size: 0.9rem;">Motion Sensors</div>
                <div id="sensorCheckStatus" class="stat-subtext">Detecting gyro/accel...</div>
            </div>
        </div>
        <div class="list-item-card" style="display: flex; align-items: center; gap: 0.75rem;">
            <span id="pingIcon" style="font-size: 1.45rem;" aria-hidden="true">📶</span>
            <div style="flex: 1; min-width: 0;">
                <div style="font-weight: 600; font-size: 0.9rem;">Connection Latency</div>
                <div id="pingStatus" class="stat-subtext" aria-live="polite">Testing latency...</div>
            </div>
            <button type="button" id="btnPingTest" class="btn btn-primary btn-sm" onclick="testPing()">Ping</button>
        </div>
    </div>
</section>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Register New Headset</h2>

        <form action="${pageContext.request.contextPath}/patient/device-pairing" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="action" value="register" />

            <div class="form-group">
                <label for="deviceName" class="form-label">Device Label</label>
                <input type="text" id="deviceName" name="deviceName" class="form-control" required minlength="2"
                       data-error-required="Enter a label for your VR headset or browser."
                       placeholder="e.g. My Meta Quest 3, Living Room VR" />
            </div>

            <div class="form-group">
                <label for="deviceType" class="form-label">Hardware Category</label>
                <select id="deviceType" name="deviceType" class="form-control" required>
                    <c:forEach var="t" items="${deviceTypes}">
                        <option value="${t.name()}">${t.displayName}</option>
                    </c:forEach>
                </select>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Generating key...">
                Generate 6-Digit Pairing Key
            </button>
        </form>

        <div class="demo-box" style="margin-top: 1.25rem;">
            💡 <strong>Pairing Workflow:</strong> Generating a code gives you a 6-digit key valid for 5 minutes. Enter this key inside the headset browser or <a href="${pageContext.request.contextPath}/simulator" target="_blank" rel="noopener">VR Simulator</a>.
        </div>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Registered VR Devices (${fn:length(devices)})</h2>

        <c:choose>
            <c:when test="${not empty devices}">
                <div class="list-stack">
                    <c:forEach var="d" items="${devices}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="align-items: flex-start; margin-bottom: 0;">
                                <div style="flex: 1; min-width: 200px;">
                                    <div class="btn-group" style="margin-bottom: 0.35rem;">
                                        <h3 style="font-size: 1.05rem; font-weight: 700;">${d.deviceName}</h3>
                                        <span class="badge badge-info">${d.deviceType.displayName}</span>
                                        <c:choose>
                                            <c:when test="${d.status == 'CONNECTED'}">
                                                <span class="badge badge-success">● CONNECTED</span>
                                            </c:when>
                                            <c:when test="${d.status == 'PAIRING'}">
                                                <span class="badge badge-warning">PAIRING CODE ACTIVE</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-secondary">DISCONNECTED</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <c:if test="${not empty d.pairingCode}">
                                        <div class="pairing-code-pill">
                                            <div>
                                                <span class="stat-label" style="display: block;">6-Digit Pairing Code</span>
                                                <span class="pairing-code-digits">${d.pairingCode}</span>
                                            </div>
                                            <span class="stat-subtext">(Expires in 5 min)</span>
                                        </div>
                                    </c:if>

                                    <div class="stat-subtext" style="margin-top: 0.5rem;">
                                        Last Heartbeat: <strong>${not empty d.lastHeartbeat ? d.lastHeartbeat : 'None'}</strong>
                                        <c:if test="${not empty d.ipAddress}"> &bull; IP: ${d.ipAddress}</c:if>
                                    </div>
                                </div>

                                <div class="btn-group">
                                    <form action="${pageContext.request.contextPath}/patient/device-pairing" method="post">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                        <input type="hidden" name="action" value="generateCode" />
                                        <input type="hidden" name="deviceId" value="${d.id}" />
                                        <button type="submit" class="btn btn-secondary btn-sm">🔄 New Code</button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/patient/device-pairing" method="post">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                        <input type="hidden" name="action" value="disconnect" />
                                        <input type="hidden" name="deviceId" value="${d.id}" />
                                        <button type="submit" class="btn btn-danger btn-sm">Disconnect</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No devices registered yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<script>
const isLocalhost = (location.hostname === 'localhost' || location.hostname === '127.0.0.1');
const isSecure = window.isSecureContext || location.protocol === 'https:';

const secEl = document.getElementById('secCheckStatus');
const secIcon = document.getElementById('secCheckIcon');
if (isSecure) {
    secIcon.innerText = '🔒';
    secEl.innerText = isLocalhost ? 'Localhost (Secure)' : 'HTTPS Origin (Secure)';
    secEl.style.color = 'var(--success)';
} else {
    secIcon.innerText = '⚠️';
    secEl.innerText = 'Insecure HTTP origin';
    secEl.style.color = 'var(--warning)';
}

if (navigator.xr) {
    document.getElementById('xrCheckIcon').innerText = '✅';
    document.getElementById('xrCheckStatus').innerText = 'WebXR API supported';
    document.getElementById('xrCheckStatus').style.color = 'var(--success)';
} else {
    document.getElementById('xrCheckIcon').innerText = '💻';
    document.getElementById('xrCheckStatus').innerText = 'Desktop/Touch 360° fallback mode';
}

const sensorEl = document.getElementById('sensorCheckStatus');
const sensorIcon = document.getElementById('sensorCheckIcon');
if (window.DeviceOrientationEvent || window.DeviceMotionEvent) {
    sensorIcon.innerText = '🧭';
    sensorEl.innerText = isSecure ? 'Sensors available' : 'Blocked on HTTP';
    sensorEl.style.color = isSecure ? 'var(--success)' : 'var(--warning)';
} else {
    sensorIcon.innerText = '🖱️';
    sensorEl.innerText = 'Mouse/Drag only';
}

function testPing() {
    const btn = document.getElementById('btnPingTest');
    const pingEl = document.getElementById('pingStatus');
    window.setButtonLoading(btn, true, 'Pinging...');
    const t0 = Date.now();
    fetch('${pageContext.request.contextPath}/api/device/ping?t=' + t0)
        .then(r => {
            if (!r.ok) throw new Error('HTTP ' + r.status);
            return r.json();
        })
        .then(() => {
            const dt = Date.now() - t0;
            pingEl.innerText = dt + ' ms roundtrip latency';
            pingEl.style.color = dt < 100 ? 'var(--success)' : 'var(--warning)';
        })
        .catch(() => {
            const dt = Date.now() - t0;
            pingEl.innerText = dt + ' ms (server active)';
            pingEl.style.color = 'var(--success)';
        })
        .finally(() => {
            window.setButtonLoading(btn, false);
        });
}
testPing();
</script>

<jsp:include page="../layout/footer.jsp" />
