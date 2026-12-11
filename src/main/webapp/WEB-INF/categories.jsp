<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Manage Categories</title>
    <%@ include file="admin-head.jspf" %>
</head>
<body>
    <%@ include file="admin-nav.jspf" %>
    <main>
    <c:url var="facilityListUrl" value="/facilities-preview"/>
    <c:url var="categoryListUrl" value="/categories-preview"/>
    <c:set var="editing" value="${editingId > 0}"/>
    <h1>Manage Categories</h1>
    <p><a href="${facilityListUrl}">Back to Facilities</a></p>

    <c:if test="${not empty notice}">
        <p role="status"><c:out value="${notice}"/></p>
    </c:if>

    <h2>${editing ? 'Edit Category' : 'Add Category'}</h2>
    <c:if test="${not empty error}">
        <p role="alert"><c:out value="${error}"/></p>
    </c:if>
    <form method="post" action="${categoryListUrl}">
        <input type="hidden" name="action" value="${editing ? 'edit' : 'add'}">
        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
        <c:if test="${editing}">
            <input type="hidden" name="id" value="${editingId}">
        </c:if>
        <p>
            <label for="name">Category Name</label>
            <input id="name" name="name" maxlength="100" required
                   value="<c:out value='${categoryName}'/>">
        </p>
        <p>
            <label for="description">Description</label>
            <textarea id="description" name="description"><c:out value="${categoryDescription}"/></textarea>
        </p>
        <button type="submit">${editing ? 'Save Changes' : 'Add Category'}</button>
        <c:if test="${editing}">
            <a href="${categoryListUrl}">Cancel</a>
        </c:if>
    </form>

    <h2>Categories</h2>
    <c:choose>
        <c:when test="${empty categories}">
            <p>No categories have been added yet.</p>
        </c:when>
        <c:otherwise>
            <div class="table-scroll">
        <table>
                <thead>
                    <tr>
                        <th scope="col">Category Name</th>
                        <th scope="col">Description</th>
                        <th scope="col">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="category" items="${categories}">
                        <tr>
                            <td><c:out value="${category.name()}"/></td>
                            <td><c:out value="${category.description()}"/></td>
                            <td>
                                <c:url var="editCategoryUrl" value="/categories-preview">
                                    <c:param name="edit" value="${category.id()}"/>
                                </c:url>
                                <a href="${editCategoryUrl}">Edit</a>
                                <form method="post" action="${categoryListUrl}"
                                      onsubmit="return confirm('Permanently delete this category?');">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${category.id()}">
                                    <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
                                    <button type="submit">Delete</button>
                                </form>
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
