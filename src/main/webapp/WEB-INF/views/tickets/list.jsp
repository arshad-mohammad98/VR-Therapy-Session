<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Support Tickets" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Technical Support &amp; Incident Desk</h1>
        <p class="page-subtitle">
            Report hardware drift, browser WebXR glitches, or account issues directly to platform administrators.
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Open New Ticket</h2>

        <form action="${pageContext.request.contextPath}/tickets" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="action" value="create" />

            <div class="form-group">
                <label for="title" class="form-label">Subject / Issue Summary</label>
                <input type="text" id="title" name="title" class="form-control" required
                       data-error-required="Please provide a short summary."
                       placeholder="e.g. Controller Tracking Lost in Heights Exposure" />
            </div>

            <div class="form-group">
                <label for="priority" class="form-label">Priority Level</label>
                <select id="priority" name="priority" class="form-control" required>
                    <c:forEach var="pr" items="${priorities}">
                        <option value="${pr.name()}">${pr.name()}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group">
                <label for="description" class="form-label">Detailed Incident Description</label>
                <textarea id="description" name="description" class="form-control" required rows="4"
                          data-error-required="Please describe the issue."
                          placeholder="Device model, browser version, and what steps reproduced the issue..."></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Submitting ticket...">
                Submit Support Ticket
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Support Tickets (${fn:length(tickets)})</h2>

        <c:choose>
            <c:when test="${not empty tickets}">
                <div class="list-stack">
                    <c:forEach var="t" items="${tickets}">
                        <a href="${pageContext.request.contextPath}/tickets?id=${t.id}" class="list-item-card" style="text-decoration: none; display: block;">
                            <div class="card-header-row" style="margin-bottom: 0.35rem;">
                                <div class="btn-group">
                                    <strong style="color: var(--text-main); font-size: 1rem;">#${t.id}: ${t.title}</strong>
                                    <span class="badge ${t.status == 'OPEN' ? 'badge-danger' : (t.status == 'RESOLVED' ? 'badge-success' : 'badge-info')}">
                                        ${t.status}
                                    </span>
                                    <span class="badge badge-secondary">${t.priority}</span>
                                </div>
                                <span class="stat-subtext">${t.createdAt}</span>
                            </div>
                            <p class="stat-subtext">${t.description}</p>
                        </a>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No support tickets open.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
