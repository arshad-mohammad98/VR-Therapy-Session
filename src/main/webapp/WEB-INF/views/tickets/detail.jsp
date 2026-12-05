<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Ticket #${ticket.id}" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div style="flex: 1; min-width: 240px;">
        <a href="${pageContext.request.contextPath}/tickets" class="back-link">&larr; Back to Ticket Desk</a>
        <h1 class="page-title">Ticket #${ticket.id}: ${ticket.title}</h1>
    </div>
    <div class="btn-group">
        <span class="badge ${ticket.status == 'OPEN' ? 'badge-danger' : (ticket.status == 'RESOLVED' ? 'badge-success' : 'badge-info')}">
            ${ticket.status}
        </span>
        <span class="badge badge-secondary">Priority: ${ticket.priority}</span>
    </div>
</div>

<div class="split-layout-wide">
    <div class="stack-col">
        <section class="card" style="margin-bottom: 0;">
            <div class="card-header-row" style="margin-bottom: 0.65rem;">
                <strong>Creator Details</strong>
                <span class="stat-subtext">${ticket.createdAt}</span>
            </div>
            <p style="color: var(--text-body); line-height: 1.6;">${ticket.description}</p>
        </section>

        <c:forEach var="rep" items="${replies}">
            <section class="card" style="margin-bottom: 0;">
                <div class="card-header-row" style="margin-bottom: 0.45rem;">
                    <strong style="color: var(--primary);">${not empty rep.authorName ? rep.authorName : 'Staff Reply'}</strong>
                    <span class="stat-subtext">${rep.createdAt}</span>
                </div>
                <p style="color: var(--text-body); line-height: 1.55;">${rep.message}</p>
            </section>
        </c:forEach>

        <section class="card" style="margin-bottom: 0;">
            <h2 class="card-title" style="margin-bottom: 1rem;">Post Reply</h2>
            <form action="${pageContext.request.contextPath}/tickets" method="post" class="form-stack" data-validate="true">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                <input type="hidden" name="action" value="reply" />
                <input type="hidden" name="ticketId" value="${ticket.id}" />

                <div class="form-group">
                    <label for="replyMessage" class="form-label">Reply Message</label>
                    <textarea id="replyMessage" name="message" class="form-control" required rows="3"
                              data-error-required="Please enter a reply message."
                              placeholder="Provide troubleshooting instructions or updates..."></textarea>
                </div>

                <div>
                    <button type="submit" class="btn btn-primary" data-loading-text="Posting reply...">Submit Reply</button>
                </div>
            </form>
        </section>
    </div>

    <aside class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1rem;">Ticket Management</h2>

        <c:choose>
            <c:when test="${sessionScope.currentUser.role == 'ADMIN' or sessionScope.currentUser.role == 'ROLE_ADMIN'}">
                <form action="${pageContext.request.contextPath}/tickets" method="post" class="form-stack">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                    <input type="hidden" name="action" value="updateStatus" />
                    <input type="hidden" name="ticketId" value="${ticket.id}" />

                    <div class="form-group">
                        <label for="status" class="form-label">Status</label>
                        <select id="status" name="status" class="form-control">
                            <c:forEach var="st" items="${statuses}">
                                <option value="${st.name()}" ${st == ticket.status ? 'selected' : ''}>${st.name()}</option>
                            </c:forEach>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-secondary btn-block">Update Status</button>
                </form>
            </c:when>
            <c:otherwise>
                <div class="stat-subtext" style="line-height: 1.55;">
                    Current Status: <strong>${ticket.status}</strong><br />
                    Replies will alert administrators and assigned support engineers.
                </div>
            </c:otherwise>
        </c:choose>
    </aside>
</div>

<jsp:include page="../layout/footer.jsp" />
