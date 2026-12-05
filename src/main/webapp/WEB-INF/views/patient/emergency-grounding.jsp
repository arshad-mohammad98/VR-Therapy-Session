<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Emergency Grounding Sanctuary" />
<jsp:include page="../layout/header.jsp" />

<section class="card" style="max-width: 700px; margin: 1.5rem auto; border-top: 5px solid var(--danger);">
    <div style="text-align: center; margin-bottom: 1.75rem;">
        <div style="display: inline-flex; align-items: center; justify-content: center; width: 64px; height: 64px; border-radius: 50%; background: var(--danger-bg); color: var(--danger); font-size: 2rem; margin-bottom: 0.85rem;" aria-hidden="true">
            🛑
        </div>
        <h1 class="page-title" style="color: #991b1b;">Session Safely Halted</h1>
        <p class="page-subtitle">
            Your headset connection has been terminated. Your therapist has been immediately notified. You are completely safe in your physical environment.
        </p>
    </div>

    <div class="card-safe" style="margin-bottom: 1.5rem;">
        <h2 style="font-size: 1.1rem; font-weight: 700; margin-bottom: 0.75rem; color: #14532d;">
            🌱 5-4-3-2-1 Physical Grounding Sequence
        </h2>
        <ol style="margin-left: 1.25rem; line-height: 1.75; font-size: 0.94rem;">
            <li><strong>5 Things you see:</strong> Look around your physical room and name 5 distinct objects.</li>
            <li><strong>4 Things you feel:</strong> Notice your feet flat on the floor, the texture of your chair, or your hands in your lap.</li>
            <li><strong>3 Things you hear:</strong> Listen for ambient sounds (fan, distant birds, your steady breathing).</li>
            <li><strong>2 Things you smell:</strong> Take note of ambient scents or fresh air.</li>
            <li><strong>1 Deep breath:</strong> Slowly inhale through your nose for 4 counts, hold for 4, and release for 6 counts.</li>
        </ol>
    </div>

    <div class="card-subtle" style="margin-bottom: 1.5rem;">
        <h3 style="font-size: 1rem; font-weight: 700; margin-bottom: 0.45rem;">Immediate Support Lines</h3>
        <p class="stat-subtext" style="margin-bottom: 0.75rem;">
            If you are feeling overwhelmed, crisis counselors and medical professionals are available 24/7:
        </p>
        <div class="stack-col-sm" style="font-size: 0.9rem;">
            <div>📞 <strong>National Crisis &amp; Suicide Lifeline:</strong> Dial <strong>988</strong> (Toll-Free, USA/Canada)</div>
            <div>💬 <strong>Crisis Text Line:</strong> Text <strong>HOME</strong> to <strong>741741</strong></div>
            <div>🚨 <strong>Emergency Services:</strong> Dial <strong>911</strong> or contact your local hospital emergency clinic.</div>
        </div>
    </div>

    <div class="btn-group" style="justify-content: center;">
        <a href="${pageContext.request.contextPath}/patient/mood-journal" class="btn btn-primary">Record Feelings in Mood Journal</a>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline">Return to Dashboard</a>
    </div>
</section>

<jsp:include page="../layout/footer.jsp" />
