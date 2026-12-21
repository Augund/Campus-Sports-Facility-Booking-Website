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
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column m-0" style="
    min-height: 100vh; 
    background-image: url('images/background/b0.png'); 
    background-size: cover; 
    background-position: center; 
    background-repeat: no-repeat;
    background-attachment: fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>

	
<div class="content" style="flex:1 1 auto; display:flex; flex-direction:column; min-height:0;">
	<!-- Carouse -->
<div class="carousel-container">
    <!-- 第1张：最左侧卡片 -->
    <div class="card card-far-left">
	    <span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Hot
	    </span>
        <img src="images/facilities/Gym.jpg" class="card-img">

        <div class="card-content">
            <h3>Gym</h3>
            <p class="slide-intro">Brief intro</p>
        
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
	    <span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Hot
	    </span>
        <img src="images/facilities/Badminton_Court_B.jpg" class="card-img">
        <div class="card-content">
            <h3>Badminton Court B</h3>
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
	    <span class="badge rounded-pill text-bg-warning position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Maintenance
	    </span>
        <img src="images/facilities/Swimming_Pool.jpg" class="card-img h-100 ">
        <div class="card-content">
            <h3>Swimming Pool</h3>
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
	    <span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Hot
	    </span>
        <img src="images/facilities/Tennis_Court.jpg" class="card-img">
        <div class="card-content">
            <h3>Tennis Court</h3>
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
	    <span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Hot
	    </span>
        <img src="images/facilities/Basketball_Court.jpg" class="card-img">
        <div class="card-content">
            <h3>Basketball Court</h3>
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

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
<script src="js/card-active.js"></script>
<script src="js/btn-active.js"></script>
</body>
</html>
