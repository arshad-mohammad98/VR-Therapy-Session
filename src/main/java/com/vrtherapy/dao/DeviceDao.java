package com.vrtherapy.dao;

import com.vrtherapy.model.DeviceStatus;
import com.vrtherapy.model.VrDevice;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * Data Access Object for registered {@link VrDevice} headsets and WebXR browsers
 * in the {@code vr_devices} table, supporting pairing lookup and heartbeat checks.
 */
public interface DeviceDao extends GenericDao<VrDevice, Long> {

    /**
     * Finds a device by its active 6-digit pairing code.
     */
    Optional<VrDevice> findByPairingCode(String pairingCode);

    /**
     * Lists all devices owned by the specified patient.
     */
    List<VrDevice> findByPatientId(Long patientId);

    /**
     * Updates the connection status of a registered VR device.
     */
    void updateStatus(Long deviceId, DeviceStatus status);

    /**
     * Records a fresh heartbeat timestamp for an active VR device.
     */
    void updateHeartbeat(Long deviceId, LocalDateTime heartbeat);

    /**
     * Blocks or unblocks a VR device at the fleet administration level.
     */
    void setBlocked(Long deviceId, boolean blocked);

    /**
     * Finds connected devices whose last heartbeat is older than the threshold.
     */
    List<VrDevice> findTimedOutDevices(LocalDateTime threshold);
}
