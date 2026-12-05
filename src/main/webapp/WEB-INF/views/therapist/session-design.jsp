<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="VR Session Protocol Designer" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">VR Session Protocol Designer</h1>
        <p class="page-subtitle">Configure clinical VR parameters. Java server generates polymorphic 3D WebXR configurations stored as JSON.</p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Create New Protocol</h2>

        <form action="${pageContext.request.contextPath}/therapist/session-design" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

            <div class="form-group">
                <label for="title" class="form-label">Session Title</label>
                <input type="text" id="title" name="title" class="form-control" required minlength="3"
                       data-error-required="Please enter a descriptive protocol title."
                       placeholder="e.g. Coastal Mindfulness Tier 1" />
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="conditionType" class="form-label">Target Condition</label>
                    <select id="conditionType" name="conditionType" class="form-control" required>
                        <c:forEach var="c" items="${conditions}">
                            <option value="${c.name()}">${c.displayName}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-group">
                    <label for="vrEnvironment" class="form-label">VR Environment</label>
                    <select id="vrEnvironment" name="vrEnvironment" class="form-control" required>
                        <c:forEach var="env" items="${environments}">
                            <option value="${env.name()}">${env.displayName}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="durationMinutes" class="form-label">Duration (5 - 60 min)</label>
                    <input type="number" id="durationMinutes" name="durationMinutes" class="form-control"
                           min="5" max="60" value="15" required />
                </div>

                <div class="form-group">
                    <label for="intensityLevel" class="form-label">Intensity Tier (1 - 5)</label>
                    <select id="intensityLevel" name="intensityLevel" class="form-control" required>
                        <option value="1">1 - Minimal (Gentle Relaxation)</option>
                        <option value="2" selected>2 - Mild (Low Exposure)</option>
                        <option value="3">3 - Moderate (Standard Desensitization)</option>
                        <option value="4">4 - High (Challenging Stimulus)</option>
                        <option value="5">5 - Maximum (Peak Distress Immersion)</option>
                    </select>
                </div>
            </div>

            <div class="form-check-row">
                <label for="audioEnabled" class="form-check">
                    <input type="checkbox" id="audioEnabled" name="audioEnabled" value="true" checked />
                    <span>Ambient Audio</span>
                </label>
                <label for="guidedBreathingEnabled" class="form-check">
                    <input type="checkbox" id="guidedBreathingEnabled" name="guidedBreathingEnabled" value="true" checked />
                    <span>Guided Breathing Sphere</span>
                </label>
            </div>

            <div class="form-group">
                <label for="therapistNotes" class="form-label">Therapist Clinical Notes</label>
                <textarea id="therapistNotes" name="therapistNotes" class="form-control" rows="3"
                          placeholder="Clinical intent and exposure parameters..."></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Generating WebXR config...">
                Save Protocol &amp; Generate WebXR Config
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <div class="card-header-row">
            <h2 class="card-title">Configured Protocols (${fn:length(sessions)})</h2>
            <span class="stat-subtext">Java WebXR Scene Templates</span>
        </div>

        <c:choose>
            <c:when test="${not empty sessions}">
                <div class="list-stack">
                    <c:forEach var="s" items="${sessions}">
                        <div class="list-item-card">
                            <div class="card-header-row" style="margin-bottom: 0.45rem; align-items: flex-start;">
                                <div>
                                    <div class="btn-group" style="margin-bottom: 0.35rem;">
                                        <h3 style="font-size: 1.05rem; font-weight: 700;">${s.title}</h3>
                                        <span class="badge badge-info">${s.conditionType.displayName}</span>
                                        <span class="badge badge-accent">Intensity ${s.intensityLevel}/5</span>
                                    </div>
                                    <div class="stat-subtext">
                                        <strong>Environment:</strong> ${s.vrEnvironment.displayName} &bull;
                                        <strong>Duration:</strong> ${s.defaultDurationMinutes} mins &bull;
                                        <strong>Audio:</strong> ${s.audioEnabled ? 'Yes' : 'No'} &bull;
                                        <strong>Breathing:</strong> ${s.guidedBreathingEnabled ? 'Active' : 'Disabled'}
                                    </div>
                                    <c:if test="${not empty s.therapistNotes}">
                                        <p class="stat-subtext" style="margin-top: 0.45rem; font-style: italic;">
                                            &ldquo;${s.therapistNotes}&rdquo;
                                        </p>
                                    </c:if>
                                </div>
                                <a href="${pageContext.request.contextPath}/vr/launch?sessionId=${s.id}" target="_blank" rel="noopener"
                                   class="btn btn-secondary btn-sm">
                                    Preview Scene &rarr;
                                </a>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No session templates created yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
