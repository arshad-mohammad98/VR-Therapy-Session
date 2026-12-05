package com.vrtherapy.dao;

import com.vrtherapy.model.LiveSession;
import com.vrtherapy.model.LiveSessionState;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object for real-time clinician-steered {@link LiveSession} state
 * persisted in the {@code live_sessions} table.
 */
public interface LiveSessionDao extends GenericDao<LiveSession, Long> {

    /** Finds the latest non-terminal live session for a patient. */
    Optional<LiveSession> findActiveByPatientId(Long patientId);

    /** Finds the latest non-terminal live session led by a therapist. */
    Optional<LiveSession> findActiveByTherapistId(Long therapistId);

    /** Lists all live sessions matching a given state machine state. */
    List<LiveSession> findByState(LiveSessionState state);

    /** Updates real-time biometric vitals and elapsed timer for an active session. */
    void updateLiveParameters(Long liveSessionId, int heartRate, int stressScore, int elapsedSeconds);

    /** Transitions the persisted state machine status and lifecycle timestamps. */
    void updateState(Long liveSessionId, LiveSessionState state);

    /** Updates active WebXR environment, stimulus intensity, and breathing guide toggle. */
    void updateEnvironmentAndIntensity(Long liveSessionId, String environment, int intensity, boolean breathingGuide);

    /** Stores the latest floating HUD prompt transmitted by the therapist into VR. */
    void updateInVrMessage(Long liveSessionId, String message);
}
