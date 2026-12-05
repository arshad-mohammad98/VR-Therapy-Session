package com.vrtherapy.dao;

import com.vrtherapy.model.TelemetrySample;

import java.util.List;

/**
 * Data Access Object for high-frequency biometric {@link TelemetrySample}
 * time-series rows stored in the {@code telemetry_samples} table.
 */
public interface TelemetryDao extends GenericDao<TelemetrySample, Long> {

    /** Retrieves the most recent telemetry samples for a live session. */
    List<TelemetrySample> findRecentByLiveSessionId(Long liveSessionId, int limit);

    /** Persists a batch of telemetry samples inside a single JDBC transaction. */
    void batchInsert(List<TelemetrySample> samples);

    /** Computes the mean heart rate (BPM) observed during a live session. */
    double calculateAverageHeartRate(Long liveSessionId);

    /** Computes the peak heart rate (BPM) observed during a live session. */
    int findPeakHeartRate(Long liveSessionId);
}
