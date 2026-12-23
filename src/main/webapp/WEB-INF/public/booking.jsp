<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn-Booking</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
<link rel="stylesheet" href="css/facilities-card.css">
<style>
    .slot-card {
        cursor: pointer;
        transition: all 0.2s ease;
        border: 2px solid #dee2e6;
        border-radius: 12px;
        user-select: none;
    }
    .slot-available {
        background-color: #e8f8ee;
        border-color: #28a745;
        color: #155724;
    }
    .slot-available:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 10px rgba(40, 167, 69, 0.2);
    }
    .slot-card:focus-within {
        outline: 3px solid #2073cd;
        outline-offset: 2px;
    }
    .slot-selected {
        background-color: #F77407 !important;
        border-color: #d95d00 !important;
        color: #ffffff !important;
    }
    .slot-booked {
        background-color: #f8d7da;
        border-color: #dc3545;
        color: #842029;
        cursor: not-allowed;
        opacity: 0.9;
    }
    .slot-disabled {
        background-color: #e9ecef;
        border-color: #ced4da;
        color: #6c757d;
        cursor: not-allowed;
        opacity: 0.8;
    }
</style>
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
    <div class="ps-3 pt-2 d-flex flex-wrap justify-content-between align-items-end gap-3" style="margin:10px;">
        <div>
            <h5 class="display-6 fw-bolder mb-1 fredoka" style="color:#F77407;">Availability &amp; Booking</h5>
            <p class="fredoka mb-0" style="color: #2073cd;">Live slot availability in campus time (UTC+08:00)</p>
        </div>
        <div class="d-flex gap-2 pe-3 pb-1">
            <a href="${pageContext.request.contextPath}/Facilities"
               class="btn shadow-sm baloo bg-white bg-opacity-75 border border-white border-opacity-50 text-primary">
                <i class="bi bi-arrow-left me-1"></i> Facilities
            </a>
            <a href="${pageContext.request.contextPath}/my-bookings"
               class="btn shadow-sm baloo bg-white bg-opacity-75 border border-white border-opacity-50 text-primary">
                <i class="bi bi-calendar-check me-1"></i> My Bookings
            </a>
        </div>
    </div>

    <div class="container py-4">
        <c:if test="${not empty bookingNotice}">
            <div class="alert alert-success border-0 shadow-sm baloo" style="border-radius:12px;" role="status">
                <i class="bi bi-check-circle-fill me-2"></i><c:out value="${bookingNotice}"/>
            </div>
        </c:if>
        <c:if test="${not empty bookingError}">
            <div class="alert alert-danger border-0 shadow-sm baloo" style="border-radius:12px;" role="alert">
                <i class="bi bi-exclamation-triangle-fill me-2"></i><c:out value="${bookingError}"/>
            </div>
        </c:if>

        <c:if test="${empty sessionScope.userId}">
            <div class="alert alert-info border-0 shadow-sm d-flex flex-wrap justify-content-between align-items-center gap-2 baloo"
                 style="border-radius:12px;" role="status">
                <span><i class="bi bi-info-circle-fill me-2"></i>You can browse live availability as a guest. Sign in to confirm a booking.</span>
                <a href="${pageContext.request.contextPath}/login.jsp"
                   class="btn btn-sm fw-bold text-white fredoka shadow-sm px-3"
                   style="background-color: #F77B34; border: none; border-radius: 10px;">
                    Sign In
                </a>
            </div>
        </c:if>

        <!-- Facility & date selector card -->
        <div class="card border-0 shadow-sm mb-4" style="border-radius:12px; overflow:hidden;">
            <div class="card-body p-4">
                <form action="${pageContext.request.contextPath}/booking" method="get"
                      class="row g-3 align-items-end"
                      onsubmit="return validateCheckForm()">
                    <div class="col-12 col-md-5">
                        <label for="facilitySelect" class="form-label fw-bold fredoka text-dark">Sports Facility</label>
                        <select name="facilityId" id="facilitySelect" class="form-select form-select-lg baloo shadow-sm" required>
                            <option value="">-- Select Facility --</option>
                            <c:forEach var="facility" items="${publicFacilities}">
                                <option value="${facility.id()}"
                                    ${not empty selectedFacility and selectedFacility.id() eq facility.id() ? 'selected' : ''}>
                                    <c:out value="${facility.name()}"/> (RM ${facility.rateText()}/hr)<c:if test="${facility.status() ne 'ACTIVE'}"> [${facility.status()}]</c:if>
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-12 col-md-4">
                        <label for="dateInput" class="form-label fw-bold fredoka text-dark">Booking Date</label>
                        <input type="date" name="date" id="dateInput" class="form-control form-control-lg baloo shadow-sm"
                               min="${today}" data-today="${today}"
                               value="${not empty selectedDate ? selectedDate : defaultDate}" required>
                    </div>
                    <div class="col-12 col-md-3">
                        <button type="submit" class="btn btn-lg w-100 fw-bold text-white fredoka shadow"
                                style="background-color: #2073cd; border: none; border-radius: 10px;">
                            <i class="bi bi-search me-1"></i> Check Slots
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <c:if test="${not empty selectedFacility}">
            <!-- Selected facility card -->
            <div class="card border-0 shadow-sm mb-4" style="border-radius:12px; overflow:hidden;">
                <div class="card-body p-4">
                    <div class="row g-4 align-items-center">
                        <div class="col-12 col-md-3">
                            <img src="${selectedFacility.imageFile()}" alt="" class="img-fluid"
                                 style="height: 150px; width: 100%; object-fit: cover; border-radius:12px;"
                                 onerror="this.classList.add('d-none')">
                        </div>
                        <div class="col-12 col-md-9">
                            <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                <h4 class="fw-bold mb-0 text-dark fredoka"><c:out value="${selectedFacility.name()}"/></h4>
                                <c:choose>
                                    <c:when test="${selectedFacility.status() eq 'ACTIVE'}">
                                        <span class="badge rounded-pill text-bg-success baloo">Active</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge rounded-pill text-bg-warning baloo"><c:out value="${selectedFacility.status()}"/></span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <p class="text-muted mb-2 baloo">
                                <i class="bi bi-geo-alt me-1"></i><c:out value="${selectedFacility.location()}"/>
                                &nbsp;|&nbsp; <i class="bi bi-tag me-1"></i><c:out value="${selectedFacility.category()}"/>
                                &nbsp;|&nbsp; <i class="bi bi-people me-1"></i>Capacity: ${selectedFacility.capacity()}
                            </p>
                            <div class="d-flex flex-wrap gap-4 small fw-semibold text-dark mb-2 baloo">
                                <span><i class="bi bi-clock text-primary me-1"></i>Operating Hours: ${selectedFacility.opening()} - ${selectedFacility.closing()}</span>
                                <span><i class="bi bi-cash-stack text-success me-1"></i>Rate: RM ${selectedFacility.rateText()} / hour</span>
                                <span><i class="bi bi-calendar-event text-warning me-1"></i>Selected Date: <c:out value="${selectedDate}"/></span>
                            </div>
                            <details class="facility-details small baloo">
                                <summary class="text-primary user-select-none fredoka">Facility details &amp; rules</summary>
                                <div class="pt-2 text-muted">
                                    <p class="mb-1"><c:out value="${selectedFacility.description()}"/></p>
                                    <p class="mb-0"><strong>Rules:</strong> <c:out value="${selectedFacility.rules()}"/></p>
                                </div>
                            </details>
                        </div>
                    </div>
                </div>
            </div>

            <c:choose>
                <c:when test="${selectedFacility.status() ne 'ACTIVE'}">
                    <div class="card border-0 shadow-sm text-center" style="border-radius:12px; overflow:hidden;">
                        <div class="card-body p-4 p-md-5">
                            <i class="bi bi-tools fs-1 text-warning d-block mb-2"></i>
                            <h5 class="fw-bold fredoka text-dark">Facility Currently Unavailable (<c:out value="${selectedFacility.status()}"/>)</h5>
                            <p class="mb-0 text-muted baloo">New bookings are paused for this facility. Please choose another active facility.</p>
                        </div>
                    </div>
                </c:when>
                <c:when test="${isPastDate}">
                    <div class="card border-0 shadow-sm text-center" style="border-radius:12px; overflow:hidden;">
                        <div class="card-body p-4 p-md-5">
                            <i class="bi bi-clock-history fs-1 text-secondary d-block mb-2"></i>
                            <h5 class="fw-bold fredoka text-dark">Date Has Passed</h5>
                            <p class="mb-0 text-muted baloo">Please select today or a future date to view bookable time slots.</p>
                        </div>
                    </div>
                </c:when>
                <c:when test="${empty slots}">
                    <div class="card border-0 shadow-sm text-center" style="border-radius:12px; overflow:hidden;">
                        <div class="card-body p-4 p-md-5">
                            <i class="bi bi-calendar-x fs-1 text-primary d-block mb-2"></i>
                            <h5 class="fw-bold fredoka text-dark">No Time Slots Published for <c:out value="${selectedDate}"/></h5>
                            <p class="mb-0 text-muted baloo">Please pick another date (initial seeded slots cover the next 7 days starting tomorrow) or contact the administrator.</p>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <form action="${pageContext.request.contextPath}/booking" method="post"
                          id="confirmBookingForm" onsubmit="return validateSubmitForm()">
                        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                        <input type="hidden" name="facilityId" value="${selectedFacility.id()}">
                        <input type="hidden" name="date" value="<c:out value='${selectedDate}'/>">

                        <!-- Time slots card -->
                        <div class="card border-0 shadow-sm mb-4" style="border-radius:12px; overflow:hidden;">
                            <div class="card-body p-4">
                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
                                    <h5 class="fw-bold mb-0 fredoka text-dark">1. Select Available Time Slot(s)</h5>
                                    <div class="d-flex flex-wrap gap-3 small baloo">
                                        <span><span class="badge bg-success">&nbsp;</span> Available</span>
                                        <span><span class="badge" style="background-color: #F77407;">&nbsp;</span> Selected</span>
                                        <span><span class="badge bg-danger">&nbsp;</span> Booked</span>
                                        <span><span class="badge bg-secondary">&nbsp;</span> Blocked / Past / Closed</span>
                                    </div>
                                </div>

                                <div class="row g-3">
                                    <c:forEach var="slot" items="${slots}">
                                        <c:set var="slotCss" value="${slot.displayState() eq 'AVAILABLE' ? 'slot-available' : (slot.displayState() eq 'BOOKED' ? 'slot-booked' : 'slot-disabled')}"/>
                                        <div class="col-6 col-md-4 col-lg-3">
                                           <label class="slot-card d-block p-3 text-center baloo ${slotCss}" id="label_slot_${slot.id()}">
    <input type="checkbox" name="slotIds" value="${slot.id()}"
           class="visually-hidden slot-checkbox"
           onchange="toggleSlotStyle(this, ${slot.id()})"
           ${slot.bookable() ? '' : 'disabled'}>
    <span class="d-block fw-bold">${slot.label()}</span>
    <small>${slot.stateLabel()}</small>
</label>

                                        </div>
                                    </c:forEach>
                                </div>
                            </div>
                        </div>

                        <!-- Equipment rental card -->
                        <c:if test="${not empty equipments}">
                            <div class="card border-0 shadow-sm mb-4" style="border-radius:12px; overflow:hidden;">
                                <div class="card-body p-4">
                                    <h5 class="fw-bold mb-3 fredoka text-dark">2. Optional Equipment Rental (Per Order)</h5>
                                    <div class="row g-3">
                                        <c:forEach var="equipment" items="${equipments}">
                                            <div class="col-12 col-md-6 col-lg-4">
                                                <div class="p-3 border bg-light d-flex justify-content-between align-items-center gap-2"
                                                     style="border-radius:12px;">
                                                    <div>
                                                        <div class="fw-bold text-dark fredoka"><c:out value="${equipment.name()}"/></div>
                                                        <div class="small text-muted baloo">RM ${equipment.priceText()} / item</div>
                                                        <c:if test="${not empty equipment.description()}">
                                                            <div class="small text-secondary baloo"><c:out value="${equipment.description()}"/></div>
                                                        </c:if>
                                                    </div>
                                                    <div style="width: 90px;">
                                                        <input type="number" min="0" max="${maxEquipmentQty}" value="0"
                                                               name="equipQty_${equipment.id()}"
                                                               aria-label="Quantity for ${equipment.name()}"
                                                               data-price="${equipment.rentalPrice()}"
                                                               data-max="${maxEquipmentQty}"
                                                               class="form-control text-center baloo shadow-sm equip-qty"
                                                               onchange="recalculateTotal()" oninput="recalculateTotal()">
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </div>
                            </div>
                        </c:if>

                        <!-- Summary & confirm bar card -->
                        <div class="card border-0 shadow-sm" style="border-radius:12px; overflow:hidden;">
                            <div class="card-body p-4 d-flex flex-wrap justify-content-between align-items-center gap-3">
                                <div>
                                    <div class="text-muted small baloo">
                                        Slots: <strong id="slotCountDisplay">0</strong> (RM <span id="facilityFeeDisplay">0.00</span>)
                                        &nbsp;|&nbsp; Equipment: RM <strong id="equipFeeDisplay">0.00</strong>
                                    </div>
                                    <h4 class="fw-bolder mb-0 mt-1 fredoka" style="color: #F77407;">
                                        Total Fee: RM <span id="totalFeeDisplay">0.00</span>
                                    </h4>
                                    <input type="hidden" id="hourlyRateHidden" value="${selectedFacility.hourlyRate()}">
                                </div>
                                <c:choose>
                                    <c:when test="${not empty sessionScope.userId}">
                                        <button type="submit" class="btn btn-lg px-5 py-3 fw-bold text-white fs-5 fredoka baloo shadow"
                                                style="background-color: #F77B34; border: none; border-radius: 10px;">
                                            <i class="bi bi-check2-circle me-1"></i> Confirm Booking
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/login.jsp"
                                           class="btn btn-lg px-5 py-3 fw-bold text-white fs-5 fredoka baloo shadow"
                                           style="background-color: #2073cd; border: none; border-radius: 10px;">
                                            <i class="bi bi-box-arrow-in-right me-1"></i> Sign In to Book
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </form>
                </c:otherwise>
            </c:choose>
        </c:if>
    </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function validateCheckForm() {
        const facilitySelect = document.getElementById("facilitySelect");
        const dateInput = document.getElementById("dateInput");
        const todayStr = dateInput.getAttribute("data-today");
        if (!facilitySelect.value) {
            alert("Please select a sports facility.");
            return false;
        }
        if (!dateInput.value || (todayStr && dateInput.value < todayStr)) {
            alert("Past dates cannot be selected. Please choose today or a future date.");
            return false;
        }
        return true;
    }

    function toggleSlotStyle(checkbox, slotId) {
        const label = document.getElementById("label_slot_" + slotId);
        if (label) {
            label.classList.toggle("slot-selected", checkbox.checked);
        }
        recalculateTotal();
    }

    function recalculateTotal() {
        const rateEl = document.getElementById("hourlyRateHidden");
        if (!rateEl) {
            return;
        }
        const rate = parseFloat(rateEl.value) || 0;
        const slotCount = document.querySelectorAll(".slot-checkbox:checked").length;
        const facilityFee = slotCount * rate;

        let equipFee = 0;
        document.querySelectorAll(".equip-qty").forEach(input => {
            const maxQty = parseInt(input.getAttribute("data-max"), 10) || 10;
            let qty = parseInt(input.value, 10);
            if (isNaN(qty) || qty < 0) {
                qty = 0;
            }
            if (qty > maxQty) {
                qty = maxQty;
                input.value = maxQty;
            }
            const price = parseFloat(input.getAttribute("data-price")) || 0;
            equipFee += qty * price;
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

    document.addEventListener("DOMContentLoaded", () => {
        document.querySelectorAll(".slot-checkbox:checked").forEach(cb => {
            const label = document.getElementById("label_slot_" + cb.value);
            if (label) {
                label.classList.add("slot-selected");
            }
        });
        recalculateTotal();
    });
</script>
</body>
</html>
