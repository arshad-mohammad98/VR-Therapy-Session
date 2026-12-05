package com.vrtherapy.dao;

import com.vrtherapy.model.ConditionType;
import com.vrtherapy.model.TherapySession;

import java.util.List;

/**
 * Data Access Object for clinician-authored VR {@link TherapySession} protocol
 * templates stored in the {@code therapy_sessions} table.
 */
public interface SessionDao extends GenericDao<TherapySession, Long> {

    /** Lists session templates created by a specific therapist. */
    List<TherapySession> findByCreatedBy(Long createdBy);

    /** Lists session templates targeting a given mental health condition. */
    List<TherapySession> findByConditionType(ConditionType conditionType);
}
