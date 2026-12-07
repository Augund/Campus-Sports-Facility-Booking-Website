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
</head>
<body class="d-flex flex-column" style="min-height: 100vh; background-image: url('images/background/b0.png');"> 

	<!-- Header -->
	<div class="hero">
	<nav class="navbar navbar-expand-lg transparent-nav" style="position:relative; z-index:1000;">
		  <div class="container-fluid">
		  	<img class="logo" src="images/logo/L1.png"/>
		    
		    <!-- This button design for mobile view -->
		    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
		      <span class="navbar-toggler-icon"></span>
		    </button>
		    <!-- This button design for mobile view -->
		    
		    <div class="collapse navbar-collapse" id="navbarSupportedContent">
		      <ul class="navbar-nav mx-auto mb-2 mb-lg-0 gap-3 fw-semibold">
		        <li class="nav-item">
		          <a class="nav-link text-white" href="index.jsp">Home</a>
		        </li>
		        <li class="nav-item">
		          <a class="nav-link text-white" href="facilities.jsp">Facilities</a>
		        </li>
		        <li class="nav-item dropdown">
		          <a class="nav-link dropdown-toggle text-white" href="#" role="button" data-bs-toggle="dropdown">
		            Book
		          </a>
		          <ul class="dropdown-menu">
		            <li><a class="dropdown-item" href="myBooking.jsp">My Bookings</a></li>
		          	<li><a class="dropdown-item" href="#">Booking Policies</a></li>
		          </ul>
		        </li>
		       <!-- Registration button -->
		          <li class="nav-item dropdown">
		          <a class="nav-link dropdown-toggle text-white" href="#" role="button" data-bs-toggle="dropdown">
		            Account
		          </a>
		          <ul class="dropdown-menu">
		            <li><a class="dropdown-item" href="login.jsp">Login</a></li>
		          	<li><a class="dropdown-item" href="register.jsp">Register</a></li>
		          </ul>
		        </li>
		        <!-- Registration button -->
		      </ul>
		  </div>
		  
<!-- User account information display at header -->
			  <div class="d-flex align-items-center gap-2">
			  		<p class="mb-0  text-white">Welcome back, userName</p>
			 		<img src="images/1.jpg" class="rounded-circle" style="width: 40px; height: 40px; object-fit: cover;">
			  </div>
<!-- User account information display at header -->	
		  
		  </div><!-- /.container-fluid -->
	</nav>
	</div>
	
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

<!-- Foot -->
<div class="container-fluid foot mt-auto pb-3">
  <div class="d-flex flex-column align-items-center justify-content-center">
    <img class="mt-2 foot-logo" src="images/logo/L1.png" style="height: 40px;"/>
    <div class="d-flex gap-2 mt-2 align-items-center">
      <a href="#" class="txt text-white text-decoration-none">FAQ</a>
      <div class="vr text-light" style="background-color: #fff; opacity: 0.5;"></div>
      <a href="#" class="txt text-white text-decoration-none">Contact Us</a>
      <div class="vr text-light" style="background-color: #fff; opacity: 0.5;"></div>
      <a href="#" class="txt text-white text-decoration-none">Admin Dashboard</a>
    </div>
    <div class="mb-2"></div>
  </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
</html>