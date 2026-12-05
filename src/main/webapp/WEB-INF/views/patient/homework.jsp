<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="My Homework & Exercises" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Assigned Exercises &amp; Homework</h1>
        <p class="page-subtitle">
            Complete prescribed between-session practices and submit self-reflections to your therapist.
        </p>
    </div>
</div>

<section class="card" style="max-width: 860px;">
    <h2 class="card-title" style="margin-bottom: 1.25rem;">Clinical Assignments (${fn:length(homeworkList)})</h2>

    <c:choose>
        <c:when test="${not empty homeworkList}">
            <div class="list-stack">
                <c:forEach var="hw" items="${homeworkList}">
                    <div class="list-item-card" style="border: 2px solid ${hw.completed ? 'var(--success-border)' : 'var(--border-color)'}; background: ${hw.completed ? '#f0fdf4' : 'var(--bg-surface)'};">
                        <div class="btn-group" style="margin-bottom: 0.45rem;">
                            <h3 style="font-size: 1.1rem; font-weight: 700;">${hw.title}</h3>
                            <span class="badge badge-info">${hw.category}</span>
                            <c:choose>
                                <c:when test="${hw.completed}">
                                    <span class="badge badge-success">✓ COMPLETED</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge badge-warning">DUE: ${hw.dueDate}</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <p class="stat-subtext" style="color: var(--text-body);">${hw.description}</p>

                        <c:choose>
                            <c:when test="${hw.completed}">
                                <c:if test="${not empty hw.completionNotes}">
                                    <div class="list-item-card-white" style="margin-top: 0.85rem; border-color: var(--success-border); color: #065f46; font-size: 0.875rem;">
                                        <strong>Your Submitted Reflection:</strong>
                                        <p style="margin-top: 0.25rem;">&ldquo;${hw.completionNotes}&rdquo;</p>
                                    </div>
                                </c:if>
                            </c:when>
                            <c:otherwise>
                                <form action="${pageContext.request.contextPath}/patient/homework" method="post" class="form-stack"
                                      style="margin-top: 1rem; border-top: 1px dashed var(--border-strong); padding-top: 1rem;" data-validate="true">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
                                    <input type="hidden" name="action" value="complete" />
                                    <input type="hidden" name="homeworkId" value="${hw.id}" />

                                    <div class="form-group">
                                        <label for="reflection-${hw.id}" class="form-label">Completion Self-Reflection</label>
                                        <textarea id="reflection-${hw.id}" name="reflection" class="form-control" required rows="2"
                                                  data-error-required="Please write a short reflection before marking complete."
                                                  placeholder="Describe your experience during this exercise..."></textarea>
                                    </div>
                                    <div>
                                        <button type="submit" class="btn btn-success btn-sm" data-loading-text="Submitting...">
                                            Mark Completed &amp; Submit Reflection
                                        </button>
                                    </div>
                                </form>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No homework assigned at this time.</p>
        </c:otherwise>
    </c:choose>
</section>

<jsp:include page="../layout/footer.jsp" />
