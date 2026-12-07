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

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
<script src="js/card-active.js"></script>
<script src="js/btn-active.js"></script>
</body>
</html>
