package com.vrtherapy.dao;

import com.vrtherapy.model.SupportTicket;
import com.vrtherapy.model.TicketReply;
import com.vrtherapy.model.TicketStatus;

import java.util.List;

/**
 * Data Access Object for technical {@link SupportTicket} issues and threaded
 * {@link TicketReply} responses stored in {@code support_tickets} and {@code ticket_replies}.
 */
public interface TicketDao extends GenericDao<SupportTicket, Long> {

    /** Lists all support tickets created by a specific user. */
    List<SupportTicket> findByCreatedBy(Long createdBy);

    /** Lists support tickets filtered by ticket lifecycle status. */
    List<SupportTicket> findByStatus(TicketStatus status);

    /** Updates the status of an existing support ticket. */
    void updateStatus(Long ticketId, TicketStatus status);

    /** Persists a new threaded reply on a support ticket. */
    void addReply(TicketReply reply);

    /** Retrieves chronological replies attached to a support ticket. */
    List<TicketReply> findRepliesByTicketId(Long ticketId);
}
