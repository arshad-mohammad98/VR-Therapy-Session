<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Error ${statusCode}" />
<jsp:include page="../layout/header.jsp" />

<section class="auth-card auth-card-wide" style="text-align: center; border-top: 5px solid var(--danger);">
    <div style="font-size: 3.5rem; margin-bottom: 0.75rem;" aria-hidden="true">
        <c:choose>
            <c:when test="${statusCode == 404}">🔍</c:when>
            <c:when test="${statusCode == 403}">🔒</c:when>
            <c:otherwise>⚠️</c:otherwise>
        </c:choose>
    </div>
    <h1 class="page-title" style="margin-bottom: 0.5rem;">Error ${statusCode}</h1>
    <p class="page-subtitle" style="font-size: 1.05rem; margin-bottom: 1.75rem;">
        <c:choose>
            <c:when test="${statusCode == 404}">
                The requested therapy page or resource could not be found.
            </c:when>
            <c:when test="${statusCode == 403}">
                You do not have permission to access this clinical resource.
            </c:when>
            <c:otherwise>
                ${not empty errorMessage ? errorMessage : 'An unexpected clinical server error occurred.'}
            </c:otherwise>
        </c:choose>
    </p>

    <div class="btn-group" style="justify-content: center;">
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary">Return to Dashboard</a>
        <a href="javascript:history.back()" class="btn btn-outline">Go Back</a>
    </div>
</section>

<jsp:include page="../layout/footer.jsp" />
