package com.vrtherapy.dao;

import com.vrtherapy.model.MoodEntry;

import java.util.List;

/**
 * Data Access Object for patient daily {@link MoodEntry} journal records
 * stored in the {@code mood_entries} table.
 */
public interface MoodDao extends GenericDao<MoodEntry, Long> {

    /** Lists all mood entries for a patient sorted newest-first. */
    List<MoodEntry> findByPatientIdOrderByRecordedAtDesc(Long patientId);

    /** Lists the most recent {@code limit} mood entries for a patient. */
    List<MoodEntry> findRecentByPatientId(Long patientId, int limit);
}
