<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Time Slots and Maintenance</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
        <h1>Time Slots and Maintenance</h1>
        <c:if test="${not empty slotNotice}"><p role="status"><c:out value="${slotNotice}"/></p></c:if>
        <c:choose>
            <c:when test="${empty facilityOptions}">
                <p>Add a facility before creating time slots.</p>
            </c:when>
            <c:otherwise>
                <form class="toolbar" method="get" action="${adminSlotsUrl}">
                    <label for="facility">Facility</label>
                    <select id="facility" name="facilityId">
                        <c:forEach var="option" items="${facilityOptions}">
                            <option value="${option.id()}" ${selected.id() eq option.id() ? 'selected' : ''}><c:out value="${option.name()}"/></option>
                        </c:forEach>
                    </select>
                    <label for="date">Date</label>
                    <input id="date" name="date" type="date" value="${date}" required>
                    <button type="submit">View Slots</button>
                </form>
                <p>Operating hours: ${selected.opening()} to ${selected.closing()} · <strong>${selected.status()}</strong></p>
                <section class="panel">
                    <h2>Facility Status</h2>
                    <form method="post" class="toolbar" action="${adminSlotsUrl}">
                        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                        <input type="hidden" name="facilityId" value="${selected.id()}">
                        <input type="hidden" name="date" value="${date}">
                        <input type="hidden" name="action" value="status">
                        <label for="facilityStatus">Status</label>
                        <select id="facilityStatus" name="status">
                            <c:forTokens var="status" items="ACTIVE,MAINTENANCE,INACTIVE" delims=",">
                                <option value="${status}" ${selected.status() eq status ? 'selected' : ''}>${status}</option>
                            </c:forTokens>
                        </select>
                        <button type="submit">Save Status</button>
                    </form>
                </section>
                <c:if test="${isCurrentOrFuture}">
                    <section class="panel">
                        <h2>Create Slots</h2>
                        <form method="post" class="toolbar" action="${adminSlotsUrl}">
                            <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                            <input type="hidden" name="facilityId" value="${selected.id()}">
                            <input type="hidden" name="date" value="${date}">
                            <label for="slotStart">Start Time</label>
                            <select id="slotStart" name="start">
                                <c:forEach var="hour" begin="${selected.opening().getHour()}" end="${selected.closing().getHour() - 1}">
                                    <c:set var="time">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                                    <option value="${time}">${time}</option>
                                </c:forEach>
                            </select>
                            <button type="submit" name="action" value="add">Add Slot</button>
                            <button type="submit" name="action" value="generate">Generate Day</button>
                            <c:if test="${selected.status() eq 'ACTIVE'}">
                                <button type="submit" name="action" value="week">Generate 7 Days</button>
                            </c:if>
                        </form>
                        <p>Generation fills missing future hours from the selected date. Reserved and blocked slots stay unchanged. Deleted hours can be generated again.</p>
                    </section>
                </c:if>
                <h2>Daily Slots</h2>
                <c:choose>
                    <c:when test="${empty slots}"><p>No time slots for this facility and date.</p></c:when>
                    <c:otherwise>
                        <div class="table-scroll">
                            <table>
                                <thead><tr><th scope="col">Time</th><th scope="col">Availability</th><th scope="col">Actions</th></tr></thead>
                                <tbody>
                                    <c:forEach var="slot" items="${slots}">
                                        <tr>
                                            <td>${slot.start()}–${slot.end()}</td>
                                            <td><c:choose>
                                                <c:when test="${slot.reserved()}">Reserved</c:when>
                                                <c:when test="${slot.status() eq 'BLOCKED'}">Blocked</c:when>
                                                <c:when test="${not slot.future()}">Past</c:when>
                                                <c:when test="${selected.status() ne 'ACTIVE'}">Facility closed</c:when>
                                                <c:when test="${not slot.withinHours()}">Outside operating hours</c:when>
                                                <c:otherwise>Available</c:otherwise>
                                            </c:choose></td>
                                            <td>
                                                <c:if test="${slot.future() and not slot.reserved()}">
                                                    <form method="post" class="row-actions" action="${adminSlotsUrl}">
                                                        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                                                        <input type="hidden" name="facilityId" value="${selected.id()}">
                                                        <input type="hidden" name="date" value="${date}">
                                                        <input type="hidden" name="slotId" value="${slot.id()}">
                                                        <c:choose>
                                                            <c:when test="${slot.status() ne 'BLOCKED'}">
                                                                <button name="action" value="block">Block</button>
                                                            </c:when>
                                                            <c:when test="${slot.withinHours()}">
                                                                <button name="action" value="open">Reopen</button>
                                                            </c:when>
                                                        </c:choose>
                                                        <c:if test="${not slot.hasHistory()}">
                                                            <label for="move-${slot.id()}">New start</label>
                                                            <select id="move-${slot.id()}" name="start">
                                                                <c:forEach var="hour" begin="${selected.opening().getHour()}" end="${selected.closing().getHour() - 1}">
                                                                    <c:set var="time">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                                                                    <option value="${time}">${time}</option>
                                                                </c:forEach>
                                                            </select>
                                                            <button name="action" value="move">Move</button>
                                                            <button class="danger" name="action" value="delete" onclick="return confirm('Permanently delete this time slot?');">Delete</button>
                                                        </c:if>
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
            </c:otherwise>
        </c:choose>
    </main>
</body>
</html>
