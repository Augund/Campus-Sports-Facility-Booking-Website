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
       style="width: 100%; max-width: 900px; background: #fff; border-radius: 20px; overflow: hidden;">

    <!-- Hidden on mobile, visible on desktop, takes up 35% width -->
    <img src="images/1.jpg" class="d-none d-md-block" style="width: 35%; object-fit: cover;">
    
    <div class="card-body p-4 p-md-5 flex-grow-1">
      <h5 class="card-title fw-bold">Register Table</h5>
      <p class="card-text text-muted mb-4">Feel free to register~</p>
      
      <form id="registerForm">
        <div class="mb-3">
          <label class="form-label fw-bold">Full Name</label>
          <input type="text" class="form-control form-control-lg" placeholder="Enter your full name">
        </div>
        <div class="mb-3">
          <label class="form-label fw-bold">Student / Staff ID</label>
          <input type="text" class="form-control form-control-lg" placeholder="Enter your ID">
        </div>
        <div class="mb-3">
          <label class="form-label fw-bold">Email</label>
          <input type="email" class="form-control form-control-lg" placeholder="Enter your email">
          <div class="invalid-feedback">Email format is invalid</div>
        </div>
        <div class="mb-3">
          <label class="form-label fw-bold">Password</label>
          <input type="password" class="form-control form-control-lg" placeholder="Enter your password">
          <div class="invalid-feedback">This field is required</div>
        </div>
        <div class="mb-4">
          <label class="form-label fw-bold">Phone Number</label>
          <input type="text" class="form-control form-control-lg" placeholder="Enter your phone number">
        </div>

        <button type="button" class="btn btn-warning w-100 py-3 fw-bold text-white mb-4" style="background-color: #e65c00; border: none; border-radius: 10px;">Register</button>
        
        <div class="text-center">
          <span class="text-muted">Already have an account?</span>
          <a href="login.jsp" class="text-decoration-none fw-bold" style="color: #0056b3;">Login here</a>
        </div>
      </form>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
