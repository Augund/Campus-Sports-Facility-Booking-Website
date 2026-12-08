<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Campus Sports Facilities</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
    <h1>Campus Sports Facilities</h1>
    <c:url var="addFacilityUrl" value="/facilities-preview/add"/>
    <c:url var="deactivateFacilityUrl" value="/facilities-preview/deactivate"/>
    <c:url var="deleteFacilityUrl" value="/facilities-preview/delete"/>
    <c:url var="categoryListUrl" value="/categories-preview"/>
    <p>
        <a href="${addFacilityUrl}">Add Facility</a>
        <a href="${categoryListUrl}">Manage Categories</a>
    </p>
    <c:if test="${not empty facilityNotice}">
        <p role="status"><c:out value="${facilityNotice}"/></p>
    </c:if>
    <div class="table-scroll">
        <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Facility</th>
                <th>Category</th>
                <th>Hourly rate (RM)</th>
                <th>Status</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="facility" items="${facilities}">
                <tr>
                    <td><c:out value="${facility.id}"/></td>
                    <td><c:out value="${facility.name}"/></td>
                    <td><c:out value="${facility.category}"/></td>
                    <td><c:out value="${facility.hourlyRate}"/></td>
                    <td><c:out value="${facility.status}"/></td>
                    <td>
                        <c:url var="editFacilityUrl" value="/facilities-preview/edit">
                            <c:param name="id" value="${facility.id}"/>
                        </c:url>
                        <a href="${editFacilityUrl}">Edit</a>
                        <c:url var="facilityHoursUrl" value="/facilities-preview/hours">
                            <c:param name="id" value="${facility.id}"/>
                        </c:url>
                        <a href="${facilityHoursUrl}">Operating Hours</a>
                        <c:if test="${facility.status ne 'INACTIVE'}">
                            <form method="post" action="${deactivateFacilityUrl}"
                                  onsubmit="return confirm('Deactivate this facility?');">
                                <input type="hidden" name="id" value="${facility.id}">
                                <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                                <button type="submit">Deactivate</button>
                            </form>
                        </c:if>
                        <form method="post" action="${deleteFacilityUrl}"
                              onsubmit="return confirm('Permanently delete this facility?');">
                            <input type="hidden" name="id" value="${facility.id}">
                            <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                            <button type="submit">Delete</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
        </div>
    </main>
</body>
</html>
