<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Clinical Homework Assignments" />
<jsp:include page="../layout/header.jsp" />

<div class="page-header">
    <div>
        <h1 class="page-title">Patient Homework &amp; Cognitive Practice</h1>
        <p class="page-subtitle">
            Prescribe between-session exercises (VR breathing repetition, cognitive restructuring, grounding practice).
        </p>
    </div>
</div>

<div class="split-layout">
    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Assign Homework</h2>

        <form action="${pageContext.request.contextPath}/therapist/homework" method="post" class="form-stack" data-validate="true">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}" />
            <input type="hidden" name="action" value="assign" />

            <div class="form-group">
                <label for="patientId" class="form-label">Patient</label>
                <select id="patientId" name="patientId" class="form-control" required>
                    <c:forEach var="p" items="${patients}">
                        <option value="${p.id}">${p.fullName} (${p.username})</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group">
                <label for="title" class="form-label">Exercise Title</label>
                <input type="text" id="title" name="title" class="form-control" required
                       data-error-required="Enter an exercise title."
                       placeholder="e.g. 5-Minute Box Breathing in Calm Beach" />
            </div>

            <div class="form-row-2">
                <div class="form-group">
                    <label for="category" class="form-label">Category</label>
                    <select id="category" name="category" class="form-control" required>
                        <option value="VR Breathing">VR Breathing Practice</option>
                        <option value="Thought Record">CBT Thought Record</option>
                        <option value="Mood Tracking">Daily Mood Tracking</option>
                        <option value="Grounding">Physical Grounding Routine</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="dueDate" class="form-label">Due Date</label>
                    <input type="date" id="dueDate" name="dueDate" class="form-control" required />
                </div>
            </div>

            <div class="form-group">
                <label for="description" class="form-label">Instructions</label>
                <textarea id="description" name="description" class="form-control" rows="3"
                          placeholder="Steps for the patient to follow..."></textarea>
            </div>

            <button type="submit" class="btn btn-primary btn-block" data-loading-text="Assigning homework...">
                Assign to Patient
            </button>
        </form>
    </section>

    <section class="card" style="margin-bottom: 0;">
        <h2 class="card-title" style="margin-bottom: 1.25rem;">Assigned Homework (${fn:length(homeworkList)})</h2>

        <c:choose>
            <c:when test="${not empty homeworkList}">
                <div class="list-stack">
                    <c:forEach var="hw" items="${homeworkList}">
                        <div class="list-item-card" style="background: ${hw.completed ? '#f0fdf4' : 'var(--bg-subtle)'};">
                            <div class="btn-group" style="margin-bottom: 0.45rem;">
                                <h3 style="font-size: 1.04rem; font-weight: 700;">${hw.title}</h3>
                                <span class="badge badge-info">${hw.category}</span>
                                <c:choose>
                                    <c:when test="${hw.completed}">
                                        <span class="badge badge-success">✓ COMPLETED</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-warning">PENDING</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <p class="stat-subtext" style="color: var(--text-body);">${hw.description}</p>
                            <div class="stat-subtext" style="margin-top: 0.4rem;"><strong>Due:</strong> ${hw.dueDate}</div>
                            <c:if test="${not empty hw.completionNotes}">
                                <div class="list-item-card-white" style="margin-top: 0.65rem; border-color: var(--success-border); color: #065f46; font-size: 0.85rem;">
                                    <strong>Patient Reflection:</strong> &ldquo;${hw.completionNotes}&rdquo;
                                </div>
                            </c:if>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <p class="stat-subtext" style="text-align: center; padding: 2rem 0;">No homework assigned yet.</p>
            </c:otherwise>
        </c:choose>
    </section>
</div>

<jsp:include page="../layout/footer.jsp" />
