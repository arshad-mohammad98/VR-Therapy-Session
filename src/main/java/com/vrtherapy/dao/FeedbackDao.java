package com.vrtherapy.dao;

import com.vrtherapy.model.Feedback;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object for post-session patient comfort and nausea {@link Feedback}
 * entries stored in the {@code feedbacks} table.
 */
public interface FeedbackDao extends GenericDao<Feedback, Long> {

    /**
     * Looks up feedback linked to a specific completed session result.
     */
    Optional<Feedback> findByResultId(Long resultId);

    /**
     * Lists all feedback entries submitted by a patient.
     */
    List<Feedback> findByPatientId(Long patientId);

    /**
     * Lists all feedback entries associated with a therapy session template.
     */
    List<Feedback> findBySessionId(Long sessionId);

    /**
     * Records a clinician-applied protocol adjustment note on a feedback entry.
     */
    void updateAppliedAdjustment(Long feedbackId, String adjustment);
}
