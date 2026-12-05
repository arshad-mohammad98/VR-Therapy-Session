package com.vrtherapy.dao;

import com.vrtherapy.model.ThoughtRecord;

import java.util.List;

/**
 * Data Access Object for cognitive behavioral therapy (CBT) {@link ThoughtRecord}
 * restructuring worksheets stored in the {@code thought_records} table.
 */
public interface ThoughtRecordDao extends GenericDao<ThoughtRecord, Long> {

    /** Lists all CBT thought records belonging to a patient. */
    List<ThoughtRecord> findByPatientId(Long patientId);
}
