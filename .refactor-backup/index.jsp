<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html style="height:100%;">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/carousel_card.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
</head>
<body class="d-flex flex-column" style="min-height:100vh; min-height:100dvh; background-image:url('images/background/b0.png');">

	<!-- Header -->
	<div class="hero"><!-- Hero: header + carousel share one background -->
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

	
<div class="content" style="flex:1 1 auto; display:flex; flex-direction:column; min-height:0;">
	<!-- Carouse -->
<div class="carousel-container">
    <!-- 第1张：最左侧卡片 -->
    <div class="card card-far-left">
        <img src="images/1.jpg" alt="Basketball" class="card-img">
        <div class="card-content">
            <h3>Basketball Court</h3>
            <p class="slide-intro">Brief introduction</p>
        
        <!-- Star Rating -->
        <!-- Boostrp and sustomization -->
        <div class="d-flex align-items-center gap-2">
	        	<div class="rating">
			        <i class="bi bi-star-fill"></i>
			        <i class="bi bi-star-fill"></i>
			        <i class="bi bi-star-fill"></i>
			        <i class="bi bi-star-fill"></i>
			        <i class="bi bi-star-half"></i> 
			        <span class="score text-muted">4.5</span>
	    		</div>
	    	<!-- Boostrp and sustomization -->
	        	<a href="#" class="btn btn-info">Available</a>
	        </div>
    	<!-- Boostrp and sustomization -->
    	
        </div>
    </div>

    <!-- 第2张：左侧卡片 -->
    <div class="card card-left">
        <img src="images/2.jpg" alt="Badminton" class="card-img">
        <div class="card-content">
            <h3>Badminton Hall</h3>
            <p class="slide-intro">Brief introduction</p>
        
            <!-- Star Rating -->
            <div class="d-flex align-items-center gap-2">
                <div class="rating">
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star"></i> <!-- 空心星 -->
                    <span class="score text-muted">4.0</span>
                </div>
                <a href="#" class="btn btn-info">Available</a>
            </div>
        </div>
    </div>

    <!-- 第3张：中间主卡片（最大） -->
    <div class="card card-center">
        <span class="badge hot">Hot</span>
        <img src="images/3.jpg" alt="Tennis" class="card-img">
        <div class="card-content">
            <h3>Facility Maintenance</h3>
            <p class="slide-intro">Brief introduction</p>
            
            <!-- Star Rating -->
            <div class="d-flex align-items-center gap-2">
                <div class="rating">
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i> <!-- 全满星 -->
                    <span class="score text-muted">5.0</span>
                </div>
                <a href="#" class="btn btn-info">Available</a>
            </div>
        </div>
    </div>
    
    <!-- 第4张：右侧卡片 -->
    <div class="card card-right">
        <img src="images/1.jpg" alt="Swimming" class="card-img">
        <div class="card-content">
            <h3>Maumnion Hall</h3>
            <p class="slide-intro">Brief introduction</p>
            
            <!-- Star Rating -->
            <div class="d-flex align-items-center gap-2">
                <div class="rating">
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-half"></i> <!-- 半星 -->
                    <i class="bi bi-star"></i>      <!-- 空心星 -->
                    <span class="score text-muted">3.5</span>
                </div>
                <a href="#" class="btn btn-info">Available</a>
            </div>
        </div>
    </div>

    <!-- 第5张：最右侧卡片 -->
    <div class="card card-far-right">
        <span class="badge event">Event</span>
        <img src="images/2.jpg" alt="Football" class="card-img">
        <div class="card-content">
            <h3>Temporary Closure</h3>
            <p class="slide-intro">Brief introduction</p>
            
            <!-- Star Rating -->
            <div class="d-flex align-items-center gap-2">
                <div class="rating">
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-fill"></i>
                    <i class="bi bi-star-half"></i>
                    <span class="score text-muted">4.5</span>
                </div>
                <a href="#" class="btn btn-info">Available</a>
            </div>
        </div>
    </div>
</div>
</div>

<!-- Foot -->
<div class="container-fluid foot mt-auto pb-3 rounded-top">
<div class="d-flex flex-column align-items-center justify-content-center">
	<img class="mb-0 foot-logo" src="images/logo/L1.png"/>
	<div class="d-flex gap-2 mt-2 align-items-center" >
		<a href="#" class="txt" >FAQ</a>
		<div class="vr text-light"></div>
		<a href="#" class="txt" >Contact Us</a>
		<div class="vr text-light"></div>
		<a href="#" class="txt" >Admin Dashboard</a>
	</div>
	<div class="mb-2"></div>
</div>
</div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
<script src="js/card-active.js"></script>
<script src="js/btn-active.js"></script>
</body>
</html>