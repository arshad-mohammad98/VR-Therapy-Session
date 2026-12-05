package com.vrtherapy.dao;

import com.vrtherapy.model.AssignmentStatus;
import com.vrtherapy.model.SessionAssignment;

import java.util.List;

/**
 * Data Access Object for scheduled patient {@link SessionAssignment} records
 * stored in the {@code session_assignments} table.
 */
public interface SessionAssignmentDao extends GenericDao<SessionAssignment, Long> {

    /** Lists all session assignments belonging to a patient. */
    List<SessionAssignment> findByPatientId(Long patientId);

    /** Lists patient assignments filtered by assignment lifecycle status. */
    List<SessionAssignment> findByPatientIdAndStatus(Long patientId, AssignmentStatus status);

    /** Updates the status of a scheduled assignment. */
    void updateStatus(Long assignmentId, AssignmentStatus status);
}
