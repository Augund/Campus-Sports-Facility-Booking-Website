<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Manage Bookings</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
        <h1>Manage Bookings</h1>
        <c:if test="${not empty bookingNotice}"><p role="status"><c:out value="${bookingNotice}"/></p></c:if>
        <form method="get" class="toolbar" action="${adminBookingsUrl}">
            <label for="bookingStatus">Status</label>
            <select id="bookingStatus" name="status">
                <option value="">All statuses</option>
                <c:forTokens var="status" items="CONFIRMED,CANCELLED,COMPLETED" delims=",">
                    <option value="${status}" ${statusFilter eq status ? 'selected' : ''}>${status}</option>
                </c:forTokens>
            </select>
            <button type="submit">Apply Filter</button>
        </form>
        <c:choose>
            <c:when test="${empty bookings}"><p>No bookings match this filter.</p></c:when>
            <c:otherwise>
                <div class="table-scroll">
                    <table>
                        <thead><tr>
                            <th scope="col">Reference</th><th scope="col">Customer</th><th scope="col">Facility</th>
                            <th scope="col">Date and Slots</th><th scope="col">Total (RM)</th><th scope="col">Booked At</th>
                            <th scope="col">Status</th><th scope="col">Actions</th>
                        </tr></thead>
                        <tbody>
                            <c:forEach var="booking" items="${bookings}">
                                <tr>
                                    <td><c:out value="${booking.reference()}"/></td>
                                    <td><c:out value="${booking.customer()}"/><br><c:out value="${booking.email()}"/></td>
                                    <td><c:out value="${booking.facility()}"/></td>
                                    <td>${booking.date()}<br><c:out value="${booking.slots()}"/></td>
                                    <td>${booking.total()}</td>
                                    <td>${booking.createdAt().toLocalDate()}<br>${booking.createdAt().toLocalTime()}</td>
                                    <td>${booking.status()}</td>
                                    <td>
                                        <c:if test="${booking.status() eq 'CONFIRMED'}">
                                            <form method="post" class="row-actions" action="${adminBookingsUrl}">
                                                <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                                                <input type="hidden" name="bookingId" value="${booking.id()}">
                                                <c:if test="${booking.ended()}">
                                                    <button name="newStatus" value="COMPLETED">Mark Completed</button>
                                                </c:if>
                                                <button class="danger" name="newStatus" value="CANCELLED"
                                                        onclick="return confirm('Cancel this booking and release its slots?');">Cancel Booking</button>
                                            </form>
                                        </c:if>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </main>
</body>
</html>
