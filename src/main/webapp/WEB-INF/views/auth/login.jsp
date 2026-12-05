<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Sign In" />
<jsp:include page="../layout/header.jsp" />

<section class="auth-card" aria-labelledby="login-heading">
    <div style="text-align: center; margin-bottom: 1.75rem;">
        <div style="font-size: 2.5rem; margin-bottom: 0.45rem;" aria-hidden="true">🥽</div>
        <h1 id="login-heading" style="font-size: 1.55rem; font-weight: 700;">Sign In to VR Therapy</h1>
        <p class="page-subtitle">Connected WebXR Mental Health Platform</p>
    </div>

    <form action="${pageContext.request.contextPath}/login" method="post" class="form-stack" data-validate="true">
        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />

        <div class="form-group">
            <label for="username" class="form-label">Username</label>
            <input type="text" id="username" name="username" class="form-control"
                   value="${username}" required autocomplete="username"
                   data-error-required="Please enter your username."
                   placeholder="e.g. therapist1, patient1, admin" />
        </div>

        <div class="form-group">
            <label for="password" class="form-label">Password</label>
            <input type="password" id="password" name="password" class="form-control"
                   required autocomplete="current-password"
                   data-error-required="Please enter your password."
                   placeholder="Enter password" />
        </div>

        <button type="submit" class="btn btn-primary btn-block" data-loading-text="Signing in...">
            Sign In
        </button>
    </form>

    <div class="demo-box">
        <strong style="display: block; color: var(--text-main); margin-bottom: 0.35rem;">Quick Demo Accounts (Click to Autofill):</strong>
        <ul style="padding-left: 1.2rem; margin: 0; line-height: 1.65;">
            <li><strong>Therapist:</strong> <code>therapist1</code> / <code>therapist123</code></li>
            <li><strong>Patient:</strong> <code>patient1</code> / <code>patient123</code></li>
            <li><strong>Admin:</strong> <code>admin</code> / <code>admin123</code></li>
        </ul>
        <div class="demo-btn-row">
            <button type="button" class="btn btn-outline btn-sm" onclick="fillLogin('therapist1', 'therapist123')">Fill Therapist</button>
            <button type="button" class="btn btn-outline btn-sm" onclick="fillLogin('patient1', 'patient123')">Fill Patient</button>
            <button type="button" class="btn btn-outline btn-sm" onclick="fillLogin('admin', 'admin123')">Fill Admin</button>
        </div>
    </div>

    <div style="text-align: center; margin-top: 1.25rem; font-size: 0.875rem; color: var(--text-muted);">
        Need an account? <a href="${pageContext.request.contextPath}/register" style="font-weight: 600; text-decoration: none;">Create one here</a>
    </div>
</section>

<jsp:include page="../layout/footer.jsp" />
