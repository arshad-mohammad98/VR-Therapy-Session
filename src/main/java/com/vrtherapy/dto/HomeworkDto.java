package com.vrtherapy.dto;

import java.time.LocalDate;

/**
 * Data transfer object carrying therapist-prescribed inter-session homework fields.
 */
public class HomeworkDto {

    private Long patientId;
    private String title;
    private String description;
    private String category = "Mindfulness / VR Practice";
    private LocalDate dueDate;

    public HomeworkDto() {
    }

    public Long getPatientId() {
        return patientId;
    }

    public void setPatientId(Long patientId) {
        this.patientId = patientId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public LocalDate getDueDate() {
        return dueDate;
    }

    public void setDueDate(LocalDate dueDate) {
        this.dueDate = dueDate;
    }
}
