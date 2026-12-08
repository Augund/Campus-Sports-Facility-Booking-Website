<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Dashboard</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
        <h1>Admin Dashboard</h1>
        <div class="dashboard">
            <a href="${adminFacilitiesUrl}"><strong>Facilities</strong><span>Manage facilities and operating hours</span></a>
            <a href="${adminCategoriesUrl}"><strong>Categories</strong><span>Organize facilities by sport or activity</span></a>
            <a href="${adminSlotsUrl}"><strong>Time Slots</strong><span>Manage bookable hours and maintenance</span></a>
            <a href="${adminBookingsUrl}"><strong>Bookings</strong><span>Review orders, cancellations, and completions</span></a>
        </div>
    </main>
</body>
</html>
