package com.vrtherapy.dao;

import com.vrtherapy.model.Message;

import java.util.List;

/**
 * Data Access Object for direct asynchronous patient-therapist {@link Message}
 * threads stored in the {@code messages} table.
 */
public interface MessageDao extends GenericDao<Message, Long> {

    /** Retrieves chronological messages exchanged between two users. */
    List<Message> findConversation(Long userOneId, Long userTwoId);

    /** Counts unread messages addressed to the specified recipient. */
    long countUnreadMessages(Long recipientId);

    /** Marks incoming messages from {@code senderId} to {@code recipientId} as read. */
    void markConversationAsRead(Long senderId, Long recipientId);
}
