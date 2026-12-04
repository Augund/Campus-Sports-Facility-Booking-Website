<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/carousel_card.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
</head>
<body>
	<!-- Header -->
	<nav class="navbar navbar-expand-lg transparent-nav">
		  <div class="container-fluid">
		  	<img class="logo" src="images/logo/L1.png"/>
		    
		    <!-- This button design for mobile view -->
		    <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarSupportedContent" aria-controls="navbarSupportedContent" aria-expanded="false" aria-label="Toggle navigation">
		      <span class="navbar-toggler-icon"></span>
		    </button>
		    <!-- This button design for mobile view -->
		    
		    <div class="collapse navbar-collapse" id="navbarSupportedContent">
		      <ul class="navbar-nav ms-auto mb-2 mb-lg-0 gap-3">
		        <li class="nav-item">
		          <a class="nav-link" href="#">Home</a>
		        </li>
		        <li class="nav-item">
		          <a class="nav-link" href="#">Facilities</a>
		        </li>
		        <li class="nav-item dropdown">
		          <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
		            Book
		          </a>
		          <ul class="dropdown-menu">
		            <li><a class="dropdown-item" href="#">My Bookings</a></li>
		          </ul>
		        </li>
		        <li class="nav-item">
		          <a class="nav-link" href="#">Admin</a>
		        </li>
		      </ul>
		  </div>
	</nav>
	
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
        </div>
    </div>

    <!-- 第3张：中间主卡片（最大） -->
    <div class="card card-center">
        <span class="badge hot">Hot</span>
        <img src="images/3.jpg" alt="Tennis" class="card-img">
        <div class="card-content">
            <h3>Facility Maintenance</h3>
        </div>
    </div>
    
    <!-- 第4张：右侧卡片 -->
    <div class="card card-right">
        <img src="images/1.jpg" alt="Swimming" class="card-img">
        <div class="card-content">
            <h3>Maumnion Hall</h3>
        </div>
    </div>

    <!-- 第5张：最右侧卡片 -->
    <div class="card card-far-right">
        <span class="badge event">Event</span>
        <img src="images/2.jpg" alt="Football" class="card-img">
        <div class="card-content">
            <h3>Temporary Closure</h3>
        </div>
    </div>
</div>


<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
<script src="js/card-active.js"></script>
<script src="js/btn-active.js"></script>
</body>
</html>