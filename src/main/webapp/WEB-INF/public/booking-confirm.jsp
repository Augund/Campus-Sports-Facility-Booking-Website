<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn-Booking Confirmed</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
<link rel="stylesheet" href="css/facilities-card.css">
</head>
<body class="d-flex flex-column rounded-bottom-4" style="
    min-height: 100vh;
    background-image: url('images/background/b0.png');
    background-size: cover;
    background-position: center;
    background-repeat: no-repeat;
    background-attachment: fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<div class="rounded flex-grow-1" style="background-image:linear-gradient(to right,rgba(255,255,255,1),rgba(255,255,255,0)); margin:1rem;">
    <!-- Page title & intro -->
    <div class="ps-3 pt-2" style="margin:10px;">
        <h5 class="display-6 fw-bolder mb-1 fredoka" style="color:#F77407;">Booking Confirmed</h5>
        <p class="fredoka mb-0" style="color: #2073cd;">Your reservation receipt and reference number</p>
    </div>

    <div class="container py-4 d-flex justify-content-center">
        <div class="register-card flex-column mx-auto w-100" style="max-width: 680px;">
            <div class="p-4 p-md-5">
                <div class="text-center mb-4">
                    <i class="bi bi-check-circle-fill text-success" style="font-size: 4rem;"></i>
                    <h2 class="fw-bolder fredoka mt-2" style="color:#F77407;">Booking Confirmed!</h2>
                    <p class="text-muted baloo mb-3">Your reservation has been saved successfully.</p>
                    <div class="d-inline-block px-4 py-2 rounded-pill bg-light border fw-bold fs-5 fredoka"
                         style="color: #0056b3;">
                        Ref No: <c:out value="${booking.reference()}"/>
                    </div>
                </div>

                <ul class="list-group list-group-flush mb-4 baloo">
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Facility</span>
                        <strong class="text-dark text-end"><c:out value="${booking.facilityName()}"/> (<c:out value="${booking.location()}"/>)</strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Booking Date</span>
                        <strong class="text-dark">${booking.date()}</strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Time Slot(s)</span>
                        <strong class="text-dark text-end">
                            <c:forEach var="slotLabel" items="${booking.slotLabels()}" varStatus="loop">
                                <c:out value="${slotLabel}"/><c:if test="${not loop.last}"><br></c:if>
                            </c:forEach>
                        </strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Status</span>
                        <span class="badge rounded-pill text-bg-success align-self-center">${booking.status()}</span>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Facility Fee</span>
                        <strong class="text-dark">RM ${booking.facilityFeeText()}</strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3">
                        <span class="text-muted fredoka">Equipment Add-ons</span>
                        <strong class="text-dark text-end">
                            <c:choose>
                                <c:when test="${empty booking.equipmentItems()}">
                                    None (RM 0.00)
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="item" items="${booking.equipmentItems()}" varStatus="loop">
                                        <c:out value="${item.name()}"/> x${item.quantity()} (RM ${item.subtotalText()})<c:if test="${not loop.last}"><br></c:if>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between gap-3 bg-light mt-2"
                        style="border-radius:12px;">
                        <span class="fw-bold fs-5 fredoka text-dark">Total Fee</span>
                        <strong class="fs-5 fredoka" style="color: #F77B34;">RM ${booking.totalFeeText()}</strong>
                    </li>
                </ul>

                <div class="d-flex flex-wrap gap-3 justify-content-center">
                    <a href="${pageContext.request.contextPath}/my-bookings"
                       class="btn btn-lg text-white fw-bold px-4 fredoka baloo shadow"
                       style="background-color: #F77B34; border: none; border-radius: 10px;">
                        <i class="bi bi-list-check me-1"></i> View My Bookings
                    </a>
                    <a href="${pageContext.request.contextPath}/booking"
                       class="btn btn-lg shadow-sm baloo bg-white border border-light text-primary fw-bold px-4"
                       style="border-radius: 10px;">
                        Book Another Slot
                    </a>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
