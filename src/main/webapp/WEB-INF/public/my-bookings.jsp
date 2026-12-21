<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn - My Bookings</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image: url('images/background/b0.png'); background-size: cover; background-position: center; background-attachment: fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<div class="container my-4 flex-grow-1">
    <div class="bg-white bg-opacity-95 rounded-4 shadow-lg p-4 p-md-5">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3 mb-4">
            <div>
                <h2 class="display-6 fw-bolder mb-1 fredoka" style="color: #F77407;">My Bookings</h2>
                <p class="fredoka mb-0" style="color: #2073cd;">Review your upcoming and past reservations or cancel before start time</p>
            </div>
            <a href="${pageContext.request.contextPath}/booking"
               class="btn text-white fw-bold rounded-pill px-4 baloo"
               style="background-color: #e65c00;">
                <i class="bi bi-plus-circle me-1"></i> New Booking
            </a>
        </div>

        <c:if test="${not empty bookingNotice}">
            <div class="alert alert-success rounded-3" role="status">
                <i class="bi bi-check-circle-fill me-2"></i><c:out value="${bookingNotice}"/>
            </div>
        </c:if>
        <c:if test="${not empty bookingError}">
            <div class="alert alert-danger rounded-3" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${bookingError}"/>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty bookings}">
                <div class="text-center py-5 text-muted">
                    <i class="bi bi-calendar-x display-4 d-block mb-3"></i>
                    <h5>You have no bookings yet.</h5>
                    <a href="${pageContext.request.contextPath}/booking" class="btn btn-primary mt-2 rounded-pill px-4">
                        Book a Facility
                    </a>
                </div>
            </c:when>
            <c:otherwise>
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
                            <c:forEach var="booking" items="${bookings}">
                                <c:set var="badgeClass" value="${booking.status() eq 'CONFIRMED' ? 'text-bg-success' : (booking.status() eq 'CANCELLED' ? 'text-bg-danger' : 'text-bg-info')}"/>
                                <tr>
                                    <td class="fw-bold text-primary">
                                        <c:out value="${booking.reference()}"/>
                                        <div class="small text-muted fw-normal">${booking.createdAtText()}</div>
                                    </td>
                                    <td>
                                        <div class="fw-semibold"><c:out value="${booking.facilityName()}"/></div>
                                        <small class="text-muted"><c:out value="${booking.location()}"/></small>
                                    </td>
                                    <td class="text-nowrap">${booking.date()}</td>
                                    <td class="text-nowrap">
                                        <c:forEach var="slotLabel" items="${booking.slotLabels()}" varStatus="loop">
                                            <c:out value="${slotLabel}"/><c:if test="${not loop.last}"><br></c:if>
                                        </c:forEach>
                                    </td>
                                    <td class="small">
                                        <c:choose>
                                            <c:when test="${empty booking.equipmentItems()}">None</c:when>
                                            <c:otherwise>
                                                <c:forEach var="item" items="${booking.equipmentItems()}" varStatus="loop">
                                                    <c:out value="${item.name()}"/> x${item.quantity()}<c:if test="${not loop.last}">, </c:if>
                                                </c:forEach>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="fw-bold">RM ${booking.totalFeeText()}</div>
                                        <div class="small text-muted">Court ${booking.facilityFeeText()} / Eq ${booking.equipmentFeeText()}</div>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill ${badgeClass}">${booking.status()}</span>
                                        <c:if test="${booking.status() eq 'CANCELLED' and not empty booking.cancelledAtText()}">
                                            <div class="small text-muted mt-1">${booking.cancelledAtText()}</div>
                                        </c:if>
                                    </td>
                                    <td class="text-end">
                                        <c:choose>
                                            <c:when test="${booking.cancellable()}">
                                                <form action="${pageContext.request.contextPath}/cancel-booking" method="post" class="d-inline"
                                                      onsubmit="return confirm('Cancel booking ${booking.reference()} and release its time slot(s)?');">
                                                    <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                                                    <input type="hidden" name="bookingId" value="${booking.id()}">
                                                    <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3 text-nowrap">
                                                        <i class="bi bi-x-circle me-1"></i> Cancel
                                                    </button>
                                                </form>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted small">&mdash;</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
