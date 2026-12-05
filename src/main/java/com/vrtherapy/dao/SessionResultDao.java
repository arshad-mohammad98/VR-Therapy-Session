package com.vrtherapy.dao;

import com.vrtherapy.model.SessionResult;

import java.util.List;

/**
 * Data Access Object for completed VR {@link SessionResult} outcomes and
 * pre/post stress metrics stored in the {@code session_results} table.
 */
public interface SessionResultDao extends GenericDao<SessionResult, Long> {

    /** Lists all session results recorded for a patient. */
    List<SessionResult> findByPatientId(Long patientId);

    /** Lists all session results recorded under a therapy session template. */
    List<SessionResult> findBySessionId(Long sessionId);

    /** Lists the most recent {@code limit} session results for a patient. */
    List<SessionResult> findRecentByPatientId(Long patientId, int limit);
}
