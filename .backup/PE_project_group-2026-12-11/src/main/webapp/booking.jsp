<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.playon.model.Facility, com.playon.model.TimeSlot, com.playon.model.Equipment" %>
<%
    if (request.getAttribute("facilities") == null) {
        response.sendRedirect("booking");
        return;
    }
    List<Facility> facilities = (List<Facility>) request.getAttribute("facilities");
    Facility selectedFacility = (Facility) request.getAttribute("selectedFacility");
    String selectedDate = (String) request.getAttribute("selectedDate");
    List<TimeSlot> slots = (List<TimeSlot>) request.getAttribute("slots");
    List<Equipment> equipments = (List<Equipment>) request.getAttribute("equipments");
    String errorMsg = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn - Facility Booking</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/font.css">
<style>
    .slot-card { cursor: pointer; transition: all 0.2s ease; border: 2px solid #dee2e6; border-radius: 12px; user-select: none; }
    .slot-available { background-color: #e8f8ee; border-color: #28a745; color: #155724; }
    .slot-available:hover { transform: translateY(-2px); box-shadow: 0 4px 10px rgba(40,167,69,0.2); }
    .slot-selected { background-color: #F77407 !important; border-color: #d95d00 !important; color: #fff !important; }
    .slot-booked { background-color: #f8d7da; border-color: #dc3545; color: #842029; cursor: not-allowed; opacity: 0.85; }
    .slot-disabled { background-color: #e9ecef; border-color: #ced4da; color: #6c757d; cursor: not-allowed; opacity: 0.75; }
</style>
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image:url('images/background/b0.png'); background-size:cover; background-position:center; background-attachment:fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<div class="container my-4 flex-grow-1">
    <div class="bg-white bg-opacity-95 rounded-4 shadow-lg p-4 p-md-5">
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h2 class="display-6 fw-bolder mb-1 fredoka" style="color:#F77407;">Availability &amp; Booking</h2>
                <p class="fredoka mb-0" style="color:#2073cd;">Check live slot availability and reserve your campus court</p>
            </div>
            <a href="booking?action=mybookings" class="btn btn-outline-primary rounded-pill px-4 baloo fw-bold">
                <i class="bi bi-calendar-check me-1"></i> My Bookings
            </a>
        </div>

        <% if (errorMsg != null) { %>
            <div class="alert alert-danger d-flex align-items-center rounded-3" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                <div><%= errorMsg %></div>
            </div>
        <% } %>

        <!-- Select facility and date -->
        <form action="booking" method="get" class="row g-3 align-items-end p-3 bg-light rounded-4 mb-4 border" onsubmit="return validateCheckForm()">
            <div class="col-12 col-md-5">
                <label class="form-label fw-bold text-dark">Sports Facility</label>
                <select name="facilityId" id="facilitySelect" class="form-select form-select-lg" required>
                    <option value="">-- Select Facility --</option>
                    <% for (Facility f : facilities) {
                        boolean isSel = (selectedFacility != null && selectedFacility.getFacilityId() == f.getFacilityId()); %>
                        <option value="<%= f.getFacilityId() %>" <%= isSel ? "selected" : "" %>>
                            <%= f.getFacilityName() %> (RM <%= String.format("%.2f", f.getHourlyRate()) %>/hr)<%= !"ACTIVE".equalsIgnoreCase(f.getStatus()) ? " [" + f.getStatus() + "]" : "" %>
                        </option>
                    <% } %>
                </select>
            </div>
            <div class="col-12 col-md-4">
                <label class="form-label fw-bold text-dark">Booking Date</label>
                <input type="date" name="date" id="dateInput" class="form-control form-control-lg"
                       value="<%= selectedDate != null ? selectedDate : "" %>" required>
            </div>
            <div class="col-12 col-md-3">
                <button type="submit" class="btn btn-lg w-100 fw-bold text-white" style="background-color:#2073cd; border-radius:10px;">
                    <i class="bi bi-search me-1"></i> Check Slots
                </button>
            </div>
        </form>

        <% if (selectedFacility != null) { %>
            <!-- Facility details card -->
            <div class="row g-4 mb-4 align-items-center p-3 rounded-4 border bg-white shadow-sm">
                <div class="col-12 col-md-3">
                    <img src="<%= selectedFacility.getResolvedImageUrl() %>" class="img-fluid rounded-3" style="height:150px; width:100%; object-fit:cover;">
                </div>
                <div class="col-12 col-md-9">
                    <div class="d-flex align-items-center gap-2 mb-1">
                        <h4 class="fw-bold mb-0 text-dark"><%= selectedFacility.getFacilityName() %></h4>
                        <% if ("ACTIVE".equalsIgnoreCase(selectedFacility.getStatus())) { %>
                            <span class="badge rounded-pill text-bg-success">Active</span>
                        <% } else { %>
                            <span class="badge rounded-pill text-bg-warning"><%= selectedFacility.getStatus() %></span>
                        <% } %>
                    </div>
                    <p class="text-muted mb-1">
                        <i class="bi bi-geo-alt me-1"></i><%= selectedFacility.getLocation() %>
                        &nbsp;|&nbsp; <i class="bi bi-tag me-1"></i><%= selectedFacility.getCategoryName() %>
                        &nbsp;|&nbsp; <i class="bi bi-people me-1"></i>Capacity: <%= selectedFacility.getCapacity() %>
                    </p>
                    <p class="small text-secondary mb-2"><strong>Rules:</strong> <%= selectedFacility.getRules() %></p>
                    <div class="d-flex flex-wrap gap-4 small fw-semibold text-dark">
                        <span><i class="bi bi-clock text-primary me-1"></i>Operating Hours: <%= selectedFacility.getOperatingHours() %></span>
                        <span><i class="bi bi-cash-stack text-success me-1"></i>Rate: RM <%= String.format("%.2f", selectedFacility.getHourlyRate()) %> / hour</span>
                        <span><i class="bi bi-calendar-event text-warning me-1"></i>Selected Date: <%= selectedDate %></span>
                    </div>
                </div>
            </div>

            <% if (!"ACTIVE".equalsIgnoreCase(selectedFacility.getStatus())) { %>
                <div class="alert alert-warning rounded-4 p-4 text-center">
                    <i class="bi bi-tools fs-2 d-block mb-2"></i>
                    <h5 class="fw-bold">Facility Currently Unavailable (<%= selectedFacility.getStatus() %>)</h5>
                    <p class="mb-0">Please select another active facility to make a booking.</p>
                </div>
            <% } else if (slots == null || slots.isEmpty()) { %>
                <div class="alert alert-info rounded-4 p-4 text-center">
                    <i class="bi bi-calendar-x fs-2 d-block mb-2"></i>
                    <h5 class="fw-bold">No Open Time Slots on <%= selectedDate %></h5>
                    <p class="mb-0">Time slots are currently open for the next 7 days starting tomorrow. Please choose another date.</p>
                </div>
            <% } else { %>
                <form action="booking" method="post" id="confirmBookingForm" onsubmit="return validateSubmitForm()">
                    <input type="hidden" name="facilityId" value="<%= selectedFacility.getFacilityId() %>">
                    <input type="hidden" name="date" value="<%= selectedDate %>">

                    <div class="d-flex flex-wrap justify-content-between align-items-center mb-3">
                        <h5 class="fw-bold mb-0 fredoka text-dark">1. Select Available Time Slot(s)</h5>
                        <div class="d-flex gap-3 small">
                            <span><span class="badge bg-success">&nbsp;</span> Available</span>
                            <span><span class="badge" style="background-color:#F77407;">&nbsp;</span> Selected</span>
                            <span><span class="badge bg-danger">&nbsp;</span> Booked</span>
                            <span><span class="badge bg-secondary">&nbsp;</span> Blocked / Closed</span>
                        </div>
                    </div>

                    <div class="row g-3 mb-4">
                        <% for (TimeSlot ts : slots) {
                            String st = ts.getDisplayState();
                            String cssClass = "AVAILABLE".equals(st) ? "slot-available" : ("BOOKED".equals(st) ? "slot-booked" : "slot-disabled");
                            String labelTxt = "AVAILABLE".equals(st) ? "Available" :
                                              ("BOOKED".equals(st) ? "Booked" :
                                              ("BLOCKED".equals(st) ? "Blocked" :
                                              ("PAST".equals(st) ? "Passed" : "Closed")));
                        %>
                        <div class="col-6 col-md-4 col-lg-3">
                            <label class="slot-card d-block p-3 text-center <%= cssClass %>" id="label_slot_<%= ts.getSlotId() %>">
                                <input type="checkbox" name="slotIds" value="<%= ts.getSlotId() %>"
                                       class="d-none slot-checkbox"
                                       onchange="toggleSlotStyle(this, <%= ts.getSlotId() %>)"
                                       <%= ts.isBookable() ? "" : "disabled" %>>
                                <div class="fw-bold"><%= ts.getSlotLabel() %></div>
                                <small><%= labelTxt %></small>
                            </label>
                        </div>
                        <% } %>
                    </div>

                    <!-- Dynamically loaded rental equipment for this facility -->
                    <% if (equipments != null && !equipments.isEmpty()) { %>
                        <h5 class="fw-bold mb-3 fredoka text-dark">2. Optional Equipment Rental (Per Order)</h5>
                        <div class="row g-3 mb-4">
                            <% for (Equipment eq : equipments) { %>
                            <div class="col-12 col-md-6 col-lg-4">
                                <div class="p-3 border rounded-3 bg-light d-flex justify-content-between align-items-center">
                                    <div>
                                        <div class="fw-bold text-dark"><%= eq.getEquipmentName() %></div>
                                        <div class="small text-muted">RM <%= String.format("%.2f", eq.getRentalPrice()) %> / item</div>
                                    </div>
                                    <div style="width:90px;">
                                        <input type="number" min="0" max="10" value="0"
                                               name="equipQty_<%= eq.getEquipmentId() %>"
                                               data-price="<%= eq.getRentalPrice() %>"
                                               class="form-control text-center equip-qty"
                                               onchange="recalculateTotal()" oninput="recalculateTotal()">
                                    </div>
                                </div>
                            </div>
                            <% } %>
                        </div>
                    <% } %>

                    <!-- Live fee summary -->
                    <div class="p-4 rounded-4 bg-light border d-flex flex-wrap justify-content-between align-items-center gap-3">
                        <div>
                            <div class="text-muted small">
                                Slots: <strong id="slotCountDisplay">0</strong> (RM <span id="facilityFeeDisplay">0.00</span>)
                                &nbsp;|&nbsp; Equipment: RM <strong id="equipFeeDisplay">0.00</strong>
                            </div>
                            <h4 class="fw-bolder mb-0 mt-1" style="color:#F77407;">
                                Total Fee: RM <span id="totalFeeDisplay">0.00</span>
                            </h4>
                            <input type="hidden" id="hourlyRateHidden" value="<%= selectedFacility.getHourlyRate() %>">
                        </div>
                        <button type="submit" class="btn btn-lg px-5 py-3 fw-bold text-white shadow"
                                style="background-color:#e65c00; border:none; border-radius:12px;">
                            <i class="bi bi-check2-circle me-1"></i> Confirm Booking
                        </button>
                    </div>
                </form>
            <% } %>
        <% } %>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
<script>
    const now = new Date();
    const todayStr = now.toLocaleDateString('en-CA');
    const tomorrow = new Date(now);
    tomorrow.setDate(tomorrow.getDate() + 1);
    const tomorrowStr = tomorrow.toLocaleDateString('en-CA');

    const dateInput = document.getElementById("dateInput");
    if (dateInput) {
        dateInput.min = todayStr;
        if (!dateInput.value) dateInput.value = tomorrowStr;
    }

    function validateCheckForm() {
        const fac = document.getElementById("facilitySelect").value;
        const dt = document.getElementById("dateInput").value;
        if (!fac) {
            alert("Please select a sports facility.");
            return false;
        }
        if (!dt || dt < todayStr) {
            alert("Past dates cannot be selected. Please choose today or a future date.");
            return false;
        }
        return true;
    }

    function toggleSlotStyle(checkbox, slotId) {
        const label = document.getElementById("label_slot_" + slotId);
        label.classList.toggle("slot-selected", checkbox.checked);
        recalculateTotal();
    }

    function recalculateTotal() {
        const rateEl = document.getElementById("hourlyRateHidden");
        if (!rateEl) return;
        const rate = parseFloat(rateEl.value) || 0;
        const slotCount = document.querySelectorAll(".slot-checkbox:checked").length;
        const facilityFee = slotCount * rate;

        let equipFee = 0;
        document.querySelectorAll(".equip-qty").forEach(input => {
            let q = parseInt(input.value, 10);
            if (isNaN(q) || q < 0) q = 0;
            if (q > 10) { q = 10; input.value = 10; }
            const price = parseFloat(input.getAttribute("data-price")) || 0;
            equipFee += q * price;
        });

        document.getElementById("slotCountDisplay").textContent = slotCount;
        document.getElementById("facilityFeeDisplay").textContent = facilityFee.toFixed(2);
        document.getElementById("equipFeeDisplay").textContent = equipFee.toFixed(2);
        document.getElementById("totalFeeDisplay").textContent = (facilityFee + equipFee).toFixed(2);
    }

    function validateSubmitForm() {
        const slotCount = document.querySelectorAll(".slot-checkbox:checked").length;
        if (slotCount === 0) {
            alert("Please select at least one available time slot.");
            return false;
        }
        const total = document.getElementById("totalFeeDisplay").textContent;
        return confirm("Confirm booking for " + slotCount + " slot(s)? Total fee: RM " + total);
    }
</script>
</body>
</html>
