<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.math.BigDecimal, com.playon.model.Facility" %>
<%
    String bookingRef = (String) request.getAttribute("bookingRef");
    if (bookingRef == null) {
        response.sendRedirect("booking");
        return;
    }
    Facility facility = (Facility) request.getAttribute("facility");
    String bookingDate = (String) request.getAttribute("bookingDate");
    List<String> bookedSlots = (List<String>) request.getAttribute("bookedSlots");
    List<String> equipmentSummary = (List<String>) request.getAttribute("equipmentSummary");
    BigDecimal facilityFee = (BigDecimal) request.getAttribute("facilityFee");
    BigDecimal equipmentFee = (BigDecimal) request.getAttribute("equipmentFee");
    BigDecimal totalFee = (BigDecimal) request.getAttribute("totalFee");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn - Booking Confirmed</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image:url('images/background/b0.png'); background-size:cover; background-position:center; background-attachment:fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<div class="container my-5 flex-grow-1 d-flex justify-content-center align-items-center">
    <div class="bg-white rounded-4 shadow-lg p-4 p-md-5 w-100" style="max-width:650px;">
        <div class="text-center mb-4">
            <i class="bi bi-check-circle-fill text-success" style="font-size: 4rem;"></i>
            <h2 class="fw-bolder fredoka mt-2" style="color:#F77407;">Booking Confirmed!</h2>
            <p class="text-muted">Your reservation has been saved successfully.</p>
            <div class="d-inline-block px-4 py-2 rounded-pill bg-light border fw-bold fs-5 text-primary">
                Ref No: <%= bookingRef %>
            </div>
        </div>

        <ul class="list-group list-group-flush mb-4">
            <li class="list-group-item d-flex justify-content-between">
                <span class="text-muted">Facility</span>
                <strong class="text-dark"><%= facility.getFacilityName() %> (<%= facility.getLocation() %>)</strong>
            </li>
            <li class="list-group-item d-flex justify-content-between">
                <span class="text-muted">Date</span>
                <strong class="text-dark"><%= bookingDate %></strong>
            </li>
            <li class="list-group-item d-flex justify-content-between">
                <span class="text-muted">Time Slot(s)</span>
                <strong class="text-dark text-end"><%= String.join("<br>", bookedSlots) %></strong>
            </li>
            <li class="list-group-item d-flex justify-content-between">
                <span class="text-muted">Facility Fee</span>
                <strong class="text-dark">RM <%= String.format("%.2f", facilityFee) %></strong>
            </li>
            <li class="list-group-item d-flex justify-content-between">
                <span class="text-muted">Equipment Add-ons</span>
                <strong class="text-dark text-end">
                    <%= (equipmentSummary == null || equipmentSummary.isEmpty()) ? "None" : String.join("<br>", equipmentSummary) %>
                    (RM <%= String.format("%.2f", equipmentFee) %>)
                </strong>
            </li>
            <li class="list-group-item d-flex justify-content-between bg-light rounded-3 mt-2">
                <span class="fw-bold fs-5">Total Fee</span>
                <strong class="fs-5" style="color:#e65c00;">RM <%= String.format("%.2f", totalFee) %></strong>
            </li>
        </ul>

        <div class="d-flex flex-wrap gap-3 justify-content-center">
            <a href="booking?action=mybookings" class="btn btn-lg text-white fw-bold px-4" style="background-color:#2073cd; border-radius:10px;">
                <i class="bi bi-list-check me-1"></i> View My Bookings
            </a>
            <a href="booking" class="btn btn-lg btn-outline-secondary fw-bold px-4" style="border-radius:10px;">
                Book Another Slot
            </a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
</body>
</html>
