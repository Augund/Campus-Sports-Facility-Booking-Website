package com.playon.model;

import java.math.BigDecimal;
import java.sql.Time;

public class Facility {
    private int facilityId;
    private String categoryName;
    private String facilityName;
    private String location;
    private int capacity;
    private String description;
    private String rules;
    private Time openingTime;
    private Time closingTime;
    private BigDecimal hourlyRate;
    private String imageUrl;
    private String status;

    public int getFacilityId() { return facilityId; }
    public void setFacilityId(int facilityId) { this.facilityId = facilityId; }
    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
    public String getFacilityName() { return facilityName; }
    public void setFacilityName(String facilityName) { this.facilityName = facilityName; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public int getCapacity() { return capacity; }
    public void setCapacity(int capacity) { this.capacity = capacity; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getRules() { return rules; }
    public void setRules(String rules) { this.rules = rules; }
    public Time getOpeningTime() { return openingTime; }
    public void setOpeningTime(Time openingTime) { this.openingTime = openingTime; }
    public Time getClosingTime() { return closingTime; }
    public void setClosingTime(Time closingTime) { this.closingTime = closingTime; }
    public BigDecimal getHourlyRate() { return hourlyRate; }
    public void setHourlyRate(BigDecimal hourlyRate) { this.hourlyRate = hourlyRate; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getOperatingHours() {
        if (openingTime == null || closingTime == null) return "";
        return openingTime.toString().substring(0, 5) + " - " + closingTime.toString().substring(0, 5);
    }

    // Fallback to local facility image path when image_url is NULL in the database
    public String getResolvedImageUrl() {
        if (imageUrl != null && !imageUrl.trim().isEmpty()) {
            return imageUrl;
        }
        return "images/facilities/" + facilityName.trim().replace(" ", "_") + ".jpg";
    }
}
