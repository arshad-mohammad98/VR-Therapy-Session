package com.vrtherapy.dao;

import com.vrtherapy.model.TherapyPlan;

import java.util.List;

/**
 * Data Access Object for multi-week {@link TherapyPlan} treatment schedules
 * stored in the {@code therapy_plans} table.
 */
public interface PlanDao extends GenericDao<TherapyPlan, Long> {

    /** Lists therapy plans assigned to a patient. */
    List<TherapyPlan> findByPatientId(Long patientId);

    /** Lists therapy plans authored by a clinician. */
    List<TherapyPlan> findByTherapistId(Long therapistId);
}
