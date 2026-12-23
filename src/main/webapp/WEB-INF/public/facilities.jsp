<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn-Facilities</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
<link rel="stylesheet" href="css/facilities-card.css">
</head>
<body class="d-flex flex-column rounded-bottom-4" style="min-height: 100vh; background-image:url('images/background/b0.png')">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<!-- Facilities card -->
<div class="rounded flex-grow-1" style="background-image:linear-gradient(to right,rgba(255,255,255,1),rgba(255,255,255,0)); margin:1rem;">
	<!-- Page title & intro -->
	<div class="ps-3 pt-2 " style="margin:10px;">
		<h5 class="display-6 fw-bolder mb-1 fredoka" style="color:#F77407;">Facilities</h5>
		<p class="fredoka" style="color: #2073cd;">Explore Campus facilities and book easily</p>
	</div>
	<!-- facilities card -->
	<div class="container py-4">
		<c:if test="${empty publicFacilities}">
			<p class="fredoka">No facilities are currently listed.</p>
		</c:if>
		<div class="row g-4 ">
		<!-- col-12 phone view display 1 lines,  larger screen size display 2 lines-->
			<c:forEach var="facility" items="${publicFacilities}">
			<div class="col-12 col-md-6 col-lg-3 facility-item">
				<div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
					<img src="${facility.imageFile()}" class="card-img-top" alt="" style="height:250px; object-fit:cover;">
					<c:choose>
						<c:when test="${facility.status() eq 'MAINTENANCE'}">
							<span class="badge rounded-pill text-bg-warning position-absolute top-0 end-0 m-2">
								<i class="bi bi-fire me-1"></i>Maintenance
							</span>
						</c:when>
						<c:otherwise>
							<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
								<i class="bi bi-fire me-1"></i>Hot
							</span>
						</c:otherwise>
					</c:choose>
					<!-- card text content -->
					<div class="card-body p-4 d-flex flex-column flex-grow-1">
						<h4 class="card-title fw-bold mb-1 text-dark"><c:out value="${facility.name()}"/></h4>
						<p class="small text-muted mb-3"><c:out value="${facility.location()}"/></p>
						<div class="d-flex align-items-center gap-3 small text-muted">
							<span><i class="bi bi-clock me-1"></i> ${facility.opening()} - ${facility.closing()}</span>
							<span><strong>RM ${facility.rateText()}</strong> / hour</span>
						</div>
                        <c:choose>
                            <c:when test="${facility.status() eq 'ACTIVE'}">
                                <a href="${pageContext.request.contextPath}/booking?facilityId=${facility.id()}"
                                   class="btn shadow-sm baloo align-self-end mt-auto bg-white bg-opacity-25 border border-white border-opacity-50 text-primary">
                                    Book Now
                                </a>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="btn btn-secondary align-self-end mt-auto" disabled>Under Maintenance</button>
                            </c:otherwise>
                        </c:choose>
						<!-- Facility details (collapsible, fills the remaining width at the bottom) -->
						<details class="facility-details w-100 mt-3 small">
							<summary class="text-primary user-select-none">Facility details</summary>
							<div class="pt-2 text-muted">
								<p class="mb-1">Capacity: ${facility.capacity()}</p>
								<p class="mb-1"><c:out value="${facility.description()}"/></p>
								<p class="mb-0"><strong>Rules:</strong> <c:out value="${facility.rules()}"/></p>
							</div>
						</details>
					</div>
				</div>
			</div>
			</c:forEach>
		</div>
	</div>
</div>
<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
</body>
</html>
