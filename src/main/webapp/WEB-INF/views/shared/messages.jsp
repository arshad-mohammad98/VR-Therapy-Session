<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Therapeutic Messaging Thread" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Therapeutic Messaging &amp; Guidance</h1>
        <p class="page-subtitle">Direct asynchronous messaging thread between patient and assigned therapist.</p>
    </div>
</div>

<div class="chat-shell">
    <aside class="chat-sidebar" aria-label="Messaging Contacts">
        <h2 class="stat-label" style="margin-bottom: 0.85rem;">Contacts</h2>
        <div class="stack-col-sm" style="gap: 0.45rem;">
            <c:forEach var="c" items="${contacts}">
                <a href="${pageContext.request.contextPath}/messages?userId=${c.id}"
                   class="nav-item ${c.id == chatPartner.id ? 'active' : ''}"
                   style="display: block; white-space: normal; padding: 0.65rem 0.8rem;">
                    <div><strong>${c.fullName}</strong></div>
                    <div class="stat-subtext">${c.role}</div>
                </a>
            </c:forEach>
        </div>
    </aside>

    <section class="chat-main" aria-label="Conversation">
        <c:choose>
            <c:when test="${not empty chatPartner}">
                <div style="border-bottom: 1px solid var(--border-color); padding-bottom: 0.85rem; margin-bottom: 1rem;">
                    <h2 style="font-size: 1.15rem; font-weight: 700;">${chatPartner.fullName}</h2>
                    <span class="stat-subtext">${chatPartner.role}</span>
                </div>

                <div class="chat-messages">
                    <c:forEach var="msg" items="${conversation}">
                        <c:set var="isMe" value="${msg.senderId == sessionScope.currentUser.id}" />
                        <div style="display: flex; flex-direction: column; align-items: ${isMe ? 'flex-end' : 'flex-start'};">
                            <div class="chat-bubble ${isMe ? 'chat-bubble-me' : 'chat-bubble-them'}">
                                ${msg.messageContent}
                            </div>
                            <span class="stat-subtext" style="font-size: 0.72rem; margin-top: 0.25rem;">${msg.sentAt}</span>
                        </div>
                    </c:forEach>
                </div>

                <form action="${pageContext.request.contextPath}/messages" method="post"
                      style="display: flex; flex-wrap: wrap; gap: 0.65rem; margin-top: 1rem; border-top: 1px solid var(--border-color); padding-top: 1rem;"
                      data-validate="true">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                    <input type="hidden" name="recipientId" value="${chatPartner.id}" />
                    <div style="flex: 1; min-width: 190px;">
                        <label for="messageContent" class="sr-only">Message</label>
                        <input type="text" id="messageContent" name="content" class="form-control" required
                               data-error-required="Enter a message before sending."
                               placeholder="Type clinical guidance or question..." />
                    </div>
                    <button type="submit" class="btn btn-primary" data-loading-text="Sending...">Send</button>
                </form>
            </c:when>
            <c:otherwise>
                <div style="display: flex; align-items: center; justify-content: center; height: 100%; color: var(--text-muted); padding: 2rem; text-align: center;">
                    Select a contact from the contacts list to open the conversation thread.
                </div>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
