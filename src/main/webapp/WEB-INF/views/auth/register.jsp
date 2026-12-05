<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Create Account" />
<jsp:include page="../layout/header.jsp" />

<section class="auth-card auth-card-wide" aria-labelledby="register-heading">
    <div style="text-align: center; margin-bottom: 1.75rem;">
        <div style="font-size: 2.5rem; margin-bottom: 0.45rem;" aria-hidden="true">🌿</div>
        <h1 id="register-heading" style="font-size: 1.55rem; font-weight: 700;">New User Registration</h1>
        <p class="page-subtitle">Join the Connected VR Mental Health Platform</p>
    </div>

    <form action="${pageContext.request.contextPath}/register" method="post" class="form-stack" data-validate="true">
        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

        <div class="form-group">
            <label for="role" class="form-label">Account Type</label>
            <select id="role" name="role" class="form-control" onchange="toggleTherapistFields(this.value)">
                <option value="PATIENT">Patient (Enroll in VR Sessions)</option>
                <option value="THERAPIST">Licensed Therapist (Design &amp; Guide Protocols)</option>
            </select>
        </div>

        <div class="form-row-2">
            <div class="form-group">
                <label for="username" class="form-label">Username</label>
                <input type="text" id="username" name="username" class="form-control"
                       value="${username}" required minlength="3"
                       data-error-required="Choose a username (minimum 3 characters)." />
            </div>
            <div class="form-group">
                <label for="password" class="form-label">Password</label>
                <input type="password" id="password" name="password" class="form-control"
                       required minlength="6"
                       data-error-required="Enter a password (minimum 6 characters)." />
            </div>
        </div>

        <div class="form-group">
            <label for="fullName" class="form-label">Full Name</label>
            <input type="text" id="fullName" name="fullName" class="form-control"
                   value="${fullName}" required
                   data-error-required="Full name is required." />
        </div>

        <div class="form-group">
            <label for="email" class="form-label">Email Address</label>
            <input type="email" id="email" name="email" class="form-control"
                   value="${email}" required
                   data-error-required="A valid email address is required." />
        </div>

        <div id="therapistFields" style="display: none; border-top: 1px dashed var(--border-strong); padding-top: 1rem;">
            <div class="form-row-2">
                <div class="form-group">
                    <label for="licenseNumber" class="form-label">Clinical License #</label>
                    <input type="text" id="licenseNumber" name="licenseNumber" class="form-control" placeholder="e.g. PSY-90214" />
                </div>
                <div class="form-group">
                    <label for="specialization" class="form-label">Specialization</label>
                    <input type="text" id="specialization" name="specialization" class="form-control" placeholder="e.g. Anxiety &amp; PTSD" />
                </div>
            </div>
        </div>

        <button type="submit" class="btn btn-secondary btn-block" data-loading-text="Creating account...">
            Complete Registration
        </button>
    </form>

    <div style="text-align: center; margin-top: 1.25rem; font-size: 0.875rem; color: var(--text-muted);">
        Already have an account? <a href="${pageContext.request.contextPath}/login" style="font-weight: 600; text-decoration: none;">Sign in here</a>
    </div>
</section>

<script>
function toggleTherapistFields(role) {
    document.getElementById('therapistFields').style.display = (role === 'THERAPIST') ? 'block' : 'none';
}
</script>

<jsp:include page="../layout/footer.jsp" />
