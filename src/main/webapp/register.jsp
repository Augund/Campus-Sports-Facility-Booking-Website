<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn-Register</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/carousel_card.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image: url('images/background/b0.png');"> 

<%@ include file="/WEB-INF/inc/header.jsp" %>
	
<!-- Register Card -->
<!-- flex-grow-1 makes the main content area take up all remaining space, pushing the Footer to the bottom -->
<div class="d-flex justify-content-center align-items-center w-100 py-4 flex-grow-1 px-3" style="background-image:url('images/background/b2.png')">

  <!-- Stack vertically on mobile; arrange horizontally on desktop -->
  <div class="register-card mx-auto shadow-sm d-flex flex-column flex-md-row"
       style="width: 100%; max-width: 900px;
       background-color:rgba(255,255,255,0.1); backdrop-filter:blur(50px);
       border-radius: 20px; overflow: hidden;">

    <!-- Hidden on mobile, visible on desktop, takes up 35% width -->
    <img src="images/register.jpg" class="d-none d-md-block" style="width: 35%; object-fit: cover; border-radius:20px">
    
    <div class="card-body p-4 p-md-5 flex-grow-1">
      <h5 class="card-title fw-bold fs-3 fredoka">Register Table</h5>
      <p class="card-text text-muted mb-4 baloo">Feel free to register~</p>
      
      <c:if test="${not empty accountError}">
        <p class="alert alert-danger" role="alert"><c:out value="${accountError}"/></p>
      </c:if>
      <form id="registerForm" method="post" action="${pageContext.request.contextPath}/register">
        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
        <div class="mb-3">
          <label for="fullName" class="form-label fw-bold fredoka">Full Name</label>
          <input id="fullName" name="fullName" type="text" class="form-control form-control-lg baloo shadow-sm" placeholder="Enter your full name" maxlength="100" autocomplete="name" required value="<c:out value='${param.fullName}'/>">
        </div>
        <div class="mb-3">
          <label for="studentStaffId" class="form-label fw-bold fredoka">Student / Staff ID</label>
          <input id="studentStaffId" name="studentStaffId" type="text" class="form-control form-control-lg baloo shadow-sm" placeholder="Enter your ID" maxlength="30" required value="<c:out value='${param.studentStaffId}'/>">
        </div>
        <div class="mb-3">
          <label for="email" class="form-label fw-bold fredoka">Email</label>
          <input id="email" name="email" type="email" class="form-control form-control-lg baloo shadow-sm" placeholder="Enter your email" maxlength="100" autocomplete="username" required value="<c:out value='${param.email}'/>">
          <div class="invalid-feedback">Email format is invalid</div>
        </div>
        <div class="mb-3">
          <label for="password" class="form-label fw-bold fredoka">Password</label>
          <input id="password" name="password" type="password" class="form-control form-control-lg baloo shadow-sm" placeholder="Enter your password" minlength="8" maxlength="128" autocomplete="new-password" required>
          <div class="invalid-feedback">This field is required</div>
        </div>
        <div class="mb-4">
          <label for="phone" class="form-label fw-bold fredoka">Phone Number</label>
          <input id="phone" name="phone" type="tel" class="form-control form-control-lg baloo shadow-sm" placeholder="Enter your phone number" maxlength="20" autocomplete="tel" required value="<c:out value='${param.phone}'/>">
        </div>

        <button type="submit" class="btn btn-warning w-100 py-3 fw-bold text-white mb-4 fs-4 fredoka baloo shadow"
        style="background-color: #F77B34; border: none; border-radius: 10px;">
        Register
        </button>
        
        <div class="text-center">
          <span class="text-muted baloo">Already have an account?</span>
          <a href="login.jsp" class="text-decoration-none fw-bold fredoka" style="color: #0056b3;">Login here</a>
        </div>
      </form>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
