package com.playon.model;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

public class Booking {
    private int bookingId;
    private String bookingReference;
    private int facilityId;
    private String facilityName;
    private String location;
    private String bookingDate;
    private BigDecimal facilityFee;
    private BigDecimal equipmentFee;
    private BigDecimal totalFee;
    private String status;
    private boolean cancellable;
    private List<String> slotLabels = new ArrayList<>();
    private List<String> equipmentItems = new ArrayList<>();

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }
    public String getBookingReference() { return bookingReference; }
    public void setBookingReference(String bookingReference) { this.bookingReference = bookingReference; }
    public int getFacilityId() { return facilityId; }
    public void setFacilityId(int facilityId) { this.facilityId = facilityId; }
    public String getFacilityName() { return facilityName; }
    public void setFacilityName(String facilityName) { this.facilityName = facilityName; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public String getBookingDate() { return bookingDate; }
    public void setBookingDate(String bookingDate) { this.bookingDate = bookingDate; }
    public BigDecimal getFacilityFee() { return facilityFee; }
    public void setFacilityFee(BigDecimal facilityFee) { this.facilityFee = facilityFee; }
    public BigDecimal getEquipmentFee() { return equipmentFee; }
    public void setEquipmentFee(BigDecimal equipmentFee) { this.equipmentFee = equipmentFee; }
    public BigDecimal getTotalFee() { return totalFee; }
    public void setTotalFee(BigDecimal totalFee) { this.totalFee = totalFee; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public boolean isCancellable() { return cancellable; }
    public void setCancellable(boolean cancellable) { this.cancellable = cancellable; }
    public List<String> getSlotLabels() { return slotLabels; }
    public void setSlotLabels(List<String> slotLabels) { this.slotLabels = slotLabels; }
    public List<String> getEquipmentItems() { return equipmentItems; }
    public void setEquipmentItems(List<String> equipmentItems) { this.equipmentItems = equipmentItems; }
}
