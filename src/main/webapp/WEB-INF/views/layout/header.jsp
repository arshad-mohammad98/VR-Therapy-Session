<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${not empty pageTitle ? pageTitle : 'VR Therapy Sessions'} - Connected VR Mental Health Platform</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@500;600;700&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body>

<header class="navbar">
    <div class="nav-container">
        <a href="${pageContext.request.contextPath}/dashboard" class="brand">
            <span class="brand-icon" aria-hidden="true">🥽</span>
            <span>VR Therapy Sessions</span>
        </a>

        <button type="button" id="navToggle" class="nav-toggle"
                aria-expanded="false" aria-controls="navMenu" aria-label="Toggle navigation menu">
            <span aria-hidden="true">☰</span> Menu
        </button>

        <div id="navMenu" class="nav-menu">
            <nav class="nav-links" aria-label="Primary Navigation">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <a href="${pageContext.request.contextPath}/dashboard" class="nav-item">Dashboard</a>

                        <c:if test="${sessionScope.currentUser.role == 'THERAPIST' or sessionScope.currentUser.role == 'ROLE_THERAPIST'}">
                            <a href="${pageContext.request.contextPath}/therapist/session-design" class="nav-item">Session Design</a>
                            <a href="${pageContext.request.contextPath}/therapist/plan" class="nav-item">Plans</a>
                            <a href="${pageContext.request.contextPath}/therapist/live-control" class="nav-item nav-item-live">● Live Control</a>
                            <a href="${pageContext.request.contextPath}/therapist/progress" class="nav-item">Progress</a>
                            <a href="${pageContext.request.contextPath}/therapist/feedback" class="nav-item">Feedback</a>
                            <a href="${pageContext.request.contextPath}/therapist/homework" class="nav-item">Homework</a>
                        </c:if>

                        <c:if test="${sessionScope.currentUser.role == 'PATIENT' or sessionScope.currentUser.role == 'ROLE_PATIENT'}">
                            <a href="${pageContext.request.contextPath}/vr/launch" class="nav-item nav-item-vr">🥽 Enter VR</a>
                            <a href="${pageContext.request.contextPath}/patient/device-pairing" class="nav-item">Devices</a>
                            <a href="${pageContext.request.contextPath}/patient/mood-journal" class="nav-item">Mood Journal</a>
                            <a href="${pageContext.request.contextPath}/patient/thought-record" class="nav-item">CBT Records</a>
                            <a href="${pageContext.request.contextPath}/patient/homework" class="nav-item">Homework</a>
                            <a href="${pageContext.request.contextPath}/feedback" class="nav-item">Feedback</a>
                        </c:if>

                        <c:if test="${sessionScope.currentUser.role == 'ADMIN' or sessionScope.currentUser.role == 'ROLE_ADMIN'}">
                            <a href="${pageContext.request.contextPath}/admin/users" class="nav-item">Users</a>
                            <a href="${pageContext.request.contextPath}/admin/devices" class="nav-item">Devices</a>
                            <a href="${pageContext.request.contextPath}/admin/settings" class="nav-item">Settings</a>
                            <a href="${pageContext.request.contextPath}/admin/status" class="nav-item">System Health</a>
                        </c:if>

                        <a href="${pageContext.request.contextPath}/messages" class="nav-item">Messages</a>
                        <a href="${pageContext.request.contextPath}/tickets" class="nav-item">Support</a>
                        <a href="${pageContext.request.contextPath}/simulator" class="nav-item" title="Simulated Headset &amp; Biometrics">VR Sim</a>

                        <div class="user-pill">
                            <span class="user-pill-name" title="${sessionScope.currentUser.fullName}">${sessionScope.currentUser.fullName}</span>
                            <span class="badge badge-info">${sessionScope.currentUser.role}</span>
                            <a href="${pageContext.request.contextPath}/logout" class="logout-link">Logout</a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="nav-item">Login</a>
                        <a href="${pageContext.request.contextPath}/register" class="nav-item">Register</a>
                        <a href="${pageContext.request.contextPath}/simulator" class="nav-item">VR Simulator</a>
                    </c:otherwise>
                </c:choose>
            </nav>
        </div>
    </div>
</header>

<main class="page-content">
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger" role="alert">
            <strong>Notice:</strong> ${errorMessage}
        </div>
    </c:if>
    <c:if test="${not empty successMessage or param.success eq 'true' or param.saved eq 'true' or param.updated eq 'true' or param.assigned eq 'true' or param.completed eq 'true'}">
        <div class="alert alert-success" role="status">
            <strong>Success:</strong> Operation completed successfully.
        </div>
    </c:if>
    <c:if test="${param.registered eq 'true'}">
        <div class="alert alert-success" role="status">
            <strong>Registered:</strong> Your account is ready. Please sign in below.
        </div>
    </c:if>
    <c:if test="${param.loggedOut eq 'true'}">
        <div class="alert alert-info" role="status">
            <strong>Signed Out:</strong> You have been securely logged out.
        </div>
    </c:if>
