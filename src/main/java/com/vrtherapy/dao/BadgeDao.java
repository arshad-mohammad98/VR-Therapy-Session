package com.vrtherapy.dao;

import com.vrtherapy.model.Badge;

import java.util.List;

/**
 * Data Access Object for patient gamification and clinical milestone {@link Badge}
 * records stored in the {@code badges} table.
 */
public interface BadgeDao extends GenericDao<Badge, Long> {

    /**
     * Retrieves all badges awarded to a patient ordered by award timestamp.
     *
     * @param patientId patient user ID
     * @return list of earned badges
     */
    List<Badge> findByPatientId(Long patientId);

    /**
     * Checks whether a patient has already earned a badge of the given type.
     *
     * @param patientId patient user ID
     * @param badgeType unique badge type key
     * @return {@code true} if the badge already exists for this patient
     */
    boolean hasBadge(Long patientId, String badgeType);
}
