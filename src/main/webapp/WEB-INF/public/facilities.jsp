<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn - Facilities</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column rounded-bottom-4" style="min-height: 100vh; background-image:url('images/background/b0.png')">
<%@ include file="/WEB-INF/inc/header.jsp" %>

<!-- Facilities card -->
<div class="rounded flex-grow-1" style="background-image:linear-gradient(to right,rgba(255,255,255,1),rgba(255,255,255,0)); margin:1rem;">
	<!-- Page title & intro -->
	<div class="ps-3 pt-2 " style="margin:10px;">
		<h5 class="display-6 fw-bolder mb-1" style="color:#F77407;">Facilities</h5>
		<p style="color: #2073cd;">Explore Campus facilities and book easily</p>
	</div>
  <div class="container py-4">
    <c:if test="${empty publicFacilities}"><p>No facilities are currently listed.</p></c:if>
    <div class="row g-4">
      <c:forEach var="facility" items="${publicFacilities}">
        <div class="col-12 col-md-6 col-lg-3 facility-item">
          <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
            <img src="images/${facility.imageNumber()}.jpg" class="card-img-top" alt=""
                 style="height:250px; object-fit:cover;">
            <c:if test="${facility.status() eq 'MAINTENANCE'}">
              <span class="badge text-white position-absolute top-0 end-0 m-2">Maintenance</span>
            </c:if>
            <div class="card-body p-4">
              <h4 class="card-title fw-bold mb-1 text-dark"><c:out value="${facility.name()}"/></h4>
              <p class="small text-muted mb-3"><c:out value="${facility.category()}"/> · <c:out value="${facility.location()}"/></p>
              <div class="d-flex flex-wrap align-items-center gap-3 small text-muted">
                <span><i class="bi bi-clock me-1"></i>${facility.opening()} - ${facility.closing()}</span>
                <span><strong>RM <c:out value="${facility.hourlyRate()}"/></strong> / hour</span>
              </div>
              <details class="small mt-2">
                <summary>Facility details</summary>
                <p class="mb-1">Capacity: ${facility.capacity()}</p>
                <p class="mb-1"><c:out value="${facility.description()}"/></p>
                <p><strong>Rules:</strong> <c:out value="${facility.rules()}"/></p>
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
