<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="User Management" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Platform User Management &amp; Access Control</h1>
        <p class="page-subtitle">Review registered accounts, toggle authorization status, and manage role-based permissions.</p>
    </div>
</div>

<section class="card">
    <div class="card-header-row">
        <h2 class="card-title">User Directory (${fn:length(users)})</h2>
    </div>

    <div class="table-responsive">
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Full Name</th>
                    <th>Username</th>
                    <th>Email</th>
                    <th>Role</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="u" items="${users}">
                    <tr>
                        <td>#${u.id}</td>
                        <td><strong>${u.fullName}</strong></td>
                        <td>${u.username}</td>
                        <td>${u.email}</td>
                        <td><span class="badge badge-info">${u.role}</span></td>
                        <td>
                            <span class="badge ${u.active ? 'badge-success' : 'badge-danger'}">
                                ${u.active ? 'ACTIVE' : 'DEACTIVATED'}
                            </span>
                        </td>
                        <td>
                            <form action="${pageContext.request.contextPath}/admin/users" method="post" style="display: inline;">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                <input type="hidden" name="action" value="toggleActive" />
                                <input type="hidden" name="userId" value="${u.id}" />
                                <button type="submit" class="btn btn-sm ${u.active ? 'btn-danger' : 'btn-success'}">
                                    ${u.active ? 'Deactivate' : 'Activate'}
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</section>

<jsp:include page="../layout/footer.jsp" />
