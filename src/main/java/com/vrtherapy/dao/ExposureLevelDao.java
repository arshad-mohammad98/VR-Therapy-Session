package com.vrtherapy.dao;

import com.vrtherapy.model.ExposureLevel;

import java.util.List;

/**
 * Data Access Object for graduated {@link ExposureLevel} fear-ladder tiers
 * belonging to a therapy plan in the {@code exposure_levels} table.
 */
public interface ExposureLevelDao extends GenericDao<ExposureLevel, Long> {

    /**
     * Lists exposure tiers for a plan sorted sequentially by {@code level_order}.
     */
    List<ExposureLevel> findByPlanIdOrderByLevelOrder(Long planId);

    /**
     * Marks an exposure hierarchy tier as unlocked for patient progression.
     */
    void unlockLevel(Long levelId);
}
