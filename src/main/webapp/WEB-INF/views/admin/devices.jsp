<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Hardware Device Registry" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">VR Hardware Management &amp; Disconnect Controls</h1>
        <p class="page-subtitle">
            Monitor registered WebXR headsets, inspect heartbeat latencies, and execute force-disconnects or security blocks.
        </p>
    </div>
</div>

<section class="card">
    <div class="card-header-row">
        <h2 class="card-title">Registered Devices (${fn:length(devices)})</h2>
    </div>

    <div class="table-responsive">
        <table class="table">
            <thead>
                <tr>
                    <th>Device ID</th>
                    <th>Label</th>
                    <th>Type</th>
                    <th>Owner ID</th>
                    <th>Status</th>
                    <th>Last Heartbeat</th>
                    <th>IP Address</th>
                    <th>Security Status</th>
                    <th>Administrative Override</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="d" items="${devices}">
                    <tr>
                        <td>#${d.id}</td>
                        <td><strong>${d.deviceName}</strong></td>
                        <td><span class="badge badge-info">${d.deviceType.displayName}</span></td>
                        <td>Patient #${d.patientId}</td>
                        <td>
                            <span class="badge ${d.status == 'CONNECTED' ? 'badge-success' : 'badge-secondary'}">
                                ${d.status}
                            </span>
                        </td>
                        <td>${not empty d.lastHeartbeat ? d.lastHeartbeat : 'None'}</td>
                        <td style="font-family: monospace;">${not empty d.ipAddress ? d.ipAddress : 'N/A'}</td>
                        <td>
                            <c:choose>
                                <c:when test="${d.blocked}">
                                    <span class="badge badge-danger">BLOCKED</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-success">CLEARED</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <div class="btn-group">
                                <form action="${pageContext.request.contextPath}/admin/devices" method="post" style="display: inline;">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                    <input type="hidden" name="action" value="disconnect" />
                                    <input type="hidden" name="deviceId" value="${d.id}" />
                                    <button type="submit" class="btn btn-warning btn-sm">Disconnect</button>
                                </form>
                                <form action="${pageContext.request.contextPath}/admin/devices" method="post" style="display: inline;">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                    <input type="hidden" name="action" value="block" />
                                    <input type="hidden" name="deviceId" value="${d.id}" />
                                    <button type="submit" class="btn btn-danger btn-sm">Block</button>
                                </form>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</section>

<jsp:include page="../layout/footer.jsp" />
