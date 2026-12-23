<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.playon.model.Booking" %>
<%
    Object rawBookings = request.getAttribute("bookings");
    if (!(rawBookings instanceof List<?>)) {
        response.sendRedirect("booking?action=mybookings");
        return;
    }
    List<Booking> bookings = new ArrayList<>();
    for (Object item : (List<?>) rawBookings) {
        if (item instanceof Booking) {
            bookings.add((Booking) item);
        }
    }
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn - My Bookings</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image:url('images/background/b0.png'); background-size:cover; background-position:center; background-attachment:fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<div class="container my-4 flex-grow-1">
    <div class="bg-white bg-opacity-95 rounded-4 shadow-lg p-4 p-md-5">
        <div class="d-flex flex-wrap justify-content-between align-items-center mb-4">
            <div>
                <h2 class="display-6 fw-bolder mb-1 fredoka" style="color:#F77407;">My Bookings</h2>
                <p class="fredoka mb-0" style="color:#2073cd;">View your upcoming and past reservations or cancel active slots</p>
            </div>
            <a href="booking" class="btn text-white fw-bold rounded-pill px-4 baloo" style="background-color:#e65c00;">
                <i class="bi bi-plus-circle me-1"></i> New Booking
            </a>
        </div>

        <% if ("cancelled".equals(msg)) { %>
            <div class="alert alert-success rounded-3">
                <i class="bi bi-check-circle me-1"></i> Booking cancelled successfully. The reserved time slot(s) have been released.
            </div>
        <% } else if ("cancel_failed".equals(msg)) { %>
            <div class="alert alert-warning rounded-3">
                <i class="bi bi-exclamation-circle me-1"></i> Unable to cancel this booking (already cancelled or past start time).
            </div>
        <% } %>

        <% if (bookings.isEmpty()) { %>
            <div class="text-center py-5 text-muted">
                <i class="bi bi-calendar-x display-4 d-block mb-3"></i>
                <h5>You have no bookings yet.</h5>
                <a href="booking" class="btn btn-primary mt-2 rounded-pill px-4">Book a Facility</a>
            </div>
        <% } else { %>
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead class="table-light">
                        <tr>
                            <th>Reference</th>
                            <th>Facility</th>
                            <th>Date</th>
                            <th>Time Slot(s)</th>
                            <th>Equipment</th>
                            <th>Total (RM)</th>
                            <th>Status</th>
                            <th class="text-end">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Booking b : bookings) {
                        String st = b.getStatus();
                        String badge = "bg-secondary";
                        if ("CONFIRMED".equalsIgnoreCase(st)) badge = "bg-success";
                        else if ("CANCELLED".equalsIgnoreCase(st)) badge = "bg-danger";
                        else if ("COMPLETED".equalsIgnoreCase(st)) badge = "bg-info text-dark";
                    %>
                        <tr>
                            <td class="fw-bold text-primary"><%= b.getBookingReference() %></td>
                            <td>
                                <div class="fw-semibold"><%= b.getFacilityName() %></div>
                                <small class="text-muted"><%= b.getLocation() %></small>
                            </td>
                            <td><%= b.getBookingDate() %></td>
                            <td><%= String.join("<br>", b.getSlotLabels()) %></td>
                            <td class="small"><%= b.getEquipmentItems().isEmpty() ? "None" : String.join(", ", b.getEquipmentItems()) %></td>
                            <td class="fw-bold">RM <%= String.format("%.2f", b.getTotalFee()) %></td>
                            <td><span class="badge rounded-pill <%= badge %>"><%= st %></span></td>
                            <td class="text-end">
                                <% if (b.isCancellable()) { %>
                                    <form action="booking" method="post" class="d-inline"
                                          onsubmit="return confirm('Cancel booking <%= b.getBookingReference() %>? This will release the reserved slot(s).');">
                                        <input type="hidden" name="action" value="cancel">
                                        <input type="hidden" name="bookingId" value="<%= b.getBookingId() %>">
                                        <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                            <i class="bi bi-x-circle me-1"></i> Cancel
                                        </button>
                                    </form>
                                <% } else { %>
                                    <span class="text-muted small">—</span>
                                <% } %>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" crossorigin="anonymous"></script>
</body>
</html>
