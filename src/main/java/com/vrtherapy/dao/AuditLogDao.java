package com.vrtherapy.dao;

import com.vrtherapy.model.AuditLog;

import java.util.List;

/**
 * Data Access Object for immutable security and clinical {@link AuditLog} records
 * stored in the {@code audit_logs} table.
 */
public interface AuditLogDao extends GenericDao<AuditLog, Long> {

    /**
     * Retrieves the most recent audit log entries ordered newest-first.
     *
     * @param limit maximum number of entries to return
     * @return recent audit log entries
     */
    List<AuditLog> findRecent(int limit);

    /**
     * Retrieves all audit log entries recorded for a specific user account.
     *
     * @param userId target user ID
     * @return audit entries associated with the user
     */
    List<AuditLog> findByUserId(Long userId);
}
