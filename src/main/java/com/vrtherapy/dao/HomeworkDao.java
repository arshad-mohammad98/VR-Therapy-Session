package com.vrtherapy.dao;

import com.vrtherapy.model.Homework;

import java.util.List;

/**
 * Data Access Object for inter-session CBT and breathing {@link Homework}
 * tasks stored in the {@code homework} table.
 */
public interface HomeworkDao extends GenericDao<Homework, Long> {

    /**
     * Lists all homework tasks assigned to a specific patient.
     */
    List<Homework> findByPatientId(Long patientId);

    /**
     * Lists all homework tasks prescribed by a therapist.
     */
    List<Homework> findByTherapistId(Long therapistId);

    /**
     * Marks a homework task as completed or incomplete.
     */
    void setCompleted(Long homeworkId, boolean completed);

    /**
     * Finds incomplete homework tasks that have not yet triggered a reminder message.
     */
    List<Homework> findPendingReminders();

    /**
     * Marks a homework task as having sent its automated reminder.
     */
    void markReminderSent(Long homeworkId);
}
