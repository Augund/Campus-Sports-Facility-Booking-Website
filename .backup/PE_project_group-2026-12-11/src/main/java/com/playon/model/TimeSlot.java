package com.playon.model;

import java.sql.Date;
import java.sql.Time;

public class TimeSlot {
    private int slotId;
    private int facilityId;
    private Date slotDate;
    private Time startTime;
    private Time endTime;
    private String status;
    private Integer reservedBookingId;
    private String displayState; // AVAILABLE, BOOKED, BLOCKED, PAST, OUTSIDE_HOURS

    public int getSlotId() { return slotId; }
    public void setSlotId(int slotId) { this.slotId = slotId; }
    public int getFacilityId() { return facilityId; }
    public void setFacilityId(int facilityId) { this.facilityId = facilityId; }
    public Date getSlotDate() { return slotDate; }
    public void setSlotDate(Date slotDate) { this.slotDate = slotDate; }
    public Time getStartTime() { return startTime; }
    public void setStartTime(Time startTime) { this.startTime = startTime; }
    public Time getEndTime() { return endTime; }
    public void setEndTime(Time endTime) { this.endTime = endTime; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Integer getReservedBookingId() { return reservedBookingId; }
    public void setReservedBookingId(Integer reservedBookingId) { this.reservedBookingId = reservedBookingId; }
    public String getDisplayState() { return displayState; }
    public void setDisplayState(String displayState) { this.displayState = displayState; }

    public String getSlotLabel() {
        if (startTime == null || endTime == null) return "";
        return startTime.toString().substring(0, 5) + " - " + endTime.toString().substring(0, 5);
    }

    public boolean isBookable() {
        return "AVAILABLE".equals(displayState);
    }
}
