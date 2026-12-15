<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="editing" value="${facilityId > 0}"/>
<c:set var="pageTitle" value="${editing ? 'Edit Facility' : 'Add Facility'}"/>
<c:set var="fields" value="${pageContext.request.method eq 'POST' ? param : formValues}"/>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${pageTitle}</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
    <h1>${pageTitle}</h1>
    <c:if test="${not empty error}">
        <p role="alert"><c:out value="${error}"/></p>
    </c:if>

    <c:url var="saveUrl" value="${editing ? '/facilities-preview/edit' : '/facilities-preview/add'}"/>
    <c:url var="listUrl" value="/facilities-preview"/>
    <form method="post" action="${saveUrl}">
        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
        <c:if test="${editing}">
            <input type="hidden" name="id" value="${facilityId}">
        </c:if>
        <p>
            <label for="name">Facility Name</label>
            <input id="name" name="name" maxlength="100" required
                   value="<c:out value='${fields.name}'/>">
        </p>
        <p>
            <label for="imageUrl">Facility Image</label>
            <select id="imageUrl" name="imageUrl" required>
                <c:forEach var="image" items="${imageChoices}">
                    <option value="${image.key}" ${selectedImage eq image.key ? 'selected' : ''}><c:out value="${image.value}"/></option>
                </c:forEach>
            </select>
        </p>
        <img id="imagePreview" src="${pageContext.request.contextPath}/${selectedImage}"
             width="240" height="144" style="object-fit:cover;max-width:100%;border-radius:8px" alt="Selected facility preview">
        <script>
            const imageChoice = document.getElementById("imageUrl");
            imageChoice.addEventListener("change", () => {
                document.getElementById("imagePreview").src = "${pageContext.request.contextPath}/" + imageChoice.value;
            });
        </script>
        <p>
            <label for="categoryId">Category</label>
            <select id="categoryId" name="categoryId" required>
                <option value="">Select a category</option>
                <c:forEach var="category" items="${categories}">
                    <option value="${category.key}"
                        ${fields.categoryId eq category.key.toString() ? 'selected' : ''}>
                        <c:out value="${category.value}"/>
                    </option>
                </c:forEach>
            </select>
        </p>
        <p>
            <label for="location">Location</label>
            <input id="location" name="location" maxlength="200" required
                   value="<c:out value='${fields.location}'/>">
        </p>
        <p>
            <label for="capacity">Capacity</label>
            <input type="number" id="capacity" name="capacity" min="1" required
                   value="<c:out value='${fields.capacity}'/>">
        </p>
        <c:if test="${not editing}">
            <p>
                <label for="openingTime">Opening Time</label>
                <select id="openingTime" name="openingTime" required>
                    <option value="">Select an opening time</option>
                    <c:forEach var="hour" begin="0" end="22">
                        <c:set var="hourValue">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                        <option value="${hourValue}" ${param.openingTime eq hourValue ? 'selected' : ''}>${hourValue}</option>
                    </c:forEach>
                </select>
            </p>
            <p>
                <label for="closingTime">Closing Time</label>
                <select id="closingTime" name="closingTime" required>
                    <option value="">Select a closing time</option>
                    <c:forEach var="hour" begin="1" end="23">
                        <c:set var="hourValue">${hour lt 10 ? '0' : ''}${hour}:00</c:set>
                        <option value="${hourValue}" ${param.closingTime eq hourValue ? 'selected' : ''}>${hourValue}</option>
                    </c:forEach>
                </select>
            </p>
        </c:if>
        <p>
            <label for="hourlyRate">Hourly Rate (RM)</label>
            <input type="number" id="hourlyRate" name="hourlyRate" min="0" max="99999999.99"
                   step="0.01" required value="<c:out value='${fields.hourlyRate}'/>">
        </p>
        <p>
            <label for="description">Description</label>
            <textarea id="description" name="description" maxlength="2000" required><c:out value="${fields.description}"/></textarea>
        </p>
        <p>
            <label for="rules">Rules</label>
            <textarea id="rules" name="rules" maxlength="2000" required><c:out value="${fields.rules}"/></textarea>
        </p>
        <button type="submit">Save</button>
        <a href="${listUrl}">Cancel</a>
    </form>
    </main>
</body>
</html>
