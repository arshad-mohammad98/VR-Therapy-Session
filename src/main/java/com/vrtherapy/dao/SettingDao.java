package com.vrtherapy.dao;

import com.vrtherapy.model.SystemSetting;

import java.util.Optional;

/**
 * Data Access Object for dynamic key-value {@link SystemSetting} configuration
 * parameters persisted in the {@code system_settings} table.
 */
public interface SettingDao extends GenericDao<SystemSetting, Long> {

    /** Finds a configuration entry by its unique setting key. */
    Optional<SystemSetting> findByKey(String settingKey);

    /** Updates (or inserts if missing) a configuration key-value pair. */
    void updateValue(String settingKey, String settingValue);

    /** Reads a string setting value or returns {@code defaultValue} if absent. */
    String getSettingValue(String key, String defaultValue);
}
