<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Operating Hours</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
    <c:url var="listUrl" value="/facilities-preview"/>
    <c:url var="saveHoursUrl" value="/facilities-preview/hours"/>
    <h1>Operating Hours</h1>
    <h2><c:out value="${facilityName}"/></h2>
    <p>Current hours: <c:out value="${currentOpening}"/> to <c:out value="${currentClosing}"/></p>
    <c:if test="${not empty hoursError}">
        <p role="alert"><c:out value="${hoursError}"/></p>
    </c:if>
    <form method="post" action="${saveHoursUrl}">
        <input type="hidden" name="id" value="${facilityId}">
        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
        <p>
            <label for="openingTime">Opening Time</label>
            <select id="openingTime" name="openingTime" required>
                <option value="">Select an opening time</option>
                <c:forEach var="hour" begin="0" end="22">
                    <c:set var="hourValue">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                    <option value="${hourValue}" ${openingSelection eq hourValue ? 'selected' : ''}>${hourValue}</option>
                </c:forEach>
            </select>
        </p>
        <p>
            <label for="closingTime">Closing Time</label>
            <select id="closingTime" name="closingTime" required>
                <option value="">Select a closing time</option>
                <c:forEach var="hour" begin="1" end="23">
                    <c:set var="hourValue">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                    <option value="${hourValue}" ${closingSelection eq hourValue ? 'selected' : ''}>${hourValue}</option>
                </c:forEach>
            </select>
        </p>
        <button type="submit">Save Hours</button>
        <a href="${listUrl}">Cancel</a>
    </form>
    </main>
</body>
</html>
