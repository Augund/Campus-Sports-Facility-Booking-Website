<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Insert title here</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
</head>
<body class="d-flex flex-column rounded-bottom-4" style="min-height: 100vh; background-image:url('images/background/b0.png')">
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

<!-- Facilities card -->
<div class="rounded flex-grow-1" style="background-image:linear-gradient(to right,rgba(255,255,255,1),rgba(255,255,255,0)); margin:1rem;">
	<!-- Page title & intro -->
	<div class="ps-3 pt-2 " style="margin:10px;">
		<h5 class="display-6 fw-bolder mb-1" style="color:#F77407;">Facilities</h5>
		<p style="color: #2073cd;">Explore Campus facilities and book easily</p>
	</div>
	<!-- facilities card -->
	<div class="container py-4">
		<div class="row g-4 ">
		<!-- col-12 phone view display 1 lines,  larger screen size display 2 lines-->
			<!--Badminton Court A  -->
			<div class="col-12 col-md-6 col-lg-3 facility-item">
				<div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
					<img src="images/1.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
					<span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
					<div class="card-body p-4">
						<h4 class="card-title fw-bold mb-1 text-dark">Badminton Court A</h4>
						<p class="small text-muted mb-3">Demo Sports Hall</p>
						<div class="d-flex align-items-center gap-3 small text-muted">
							<span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
							<span><strong>RM 10</strong> / hour</span>
						</div>
					</div>
				</div>
			</div>
					
			<!-- Badminton Court B -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/2.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Badminton Court B</h4>
			            <p class="small text-muted mb-3">Demo Sports Hall</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
			                <span><strong>RM 10</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
			
			<!-- Basketball Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/3.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Basketball Court</h4>
			            <p class="small text-muted mb-3">Demo Outdoor Courts</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 20:00</span>
			                <span><strong>RM 20</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
			
			<!-- Tennis Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/1.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Tennis Court</h4>
			            <p class="small text-muted mb-3">Demo Outdoor Courts</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 20:00</span>
			                <span><strong>RM 15</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
			
			<!-- Futsal Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/2.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Futsal Court</h4>
			            <p class="small text-muted mb-3">Demo Sports Field</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
			                <span><strong>RM 30</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
			
			<!-- Swimming Pool -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/3.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Maintenance</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Swimming Pool</h4>
			            <p class="small text-muted mb-3">Demo Aquatic Centre</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 09:00 - 18:00</span>
			                <span><strong>RM 12</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
			
			<!-- Gym -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/1.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
			        <span class="badge text-white position-absolute top-0 end-0 m-2">Hot</span>
			
			        <!-- card text content -->
			        <div class="card-body p-4">
			            <h4 class="card-title fw-bold mb-1 text-dark">Gym</h4>
			            <p class="small text-muted mb-3">Demo Fitness Centre</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 21:00</span>
			                <span><strong>RM 8</strong> / hour</span>
			            </div>
			        </div>
			    </div>
			</div>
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
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
</body>
</html>