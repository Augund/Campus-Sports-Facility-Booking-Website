<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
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
		<div class="row g-4 ">
		<!-- col-12 phone view display 1 lines,  larger screen size display 2 lines-->
			<!--Badminton Court A  -->
			<div class="col-12 col-md-6 col-lg-3 facility-item">
				<div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
					<img src="images/facilities/Badminton_Court_A.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
					<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Hot
				    </span>
					<div class="card-body p-4 d-flex flex-column flex-grow-1">
						<h4 class="card-title fw-bold mb-1 text-dark">Badminton Court A</h4>
						<p class="small text-muted mb-3">Demo Sports Hall</p>
						<div class="d-flex align-items-center gap-3 small text-muted">
							<span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
							<span><strong>RM 10</strong> / hour</span>
						</div>
			            <a href="booking?facilityId=1"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
					</div>
				</div>
			</div>
					
<!-- Badminton Court B -->
<div class="col facility-item">
    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
        <img src="images/facilities/Badminton_Court_B.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
		<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
	        <i class="bi bi-fire me-1"></i>Hot
	    </span>

        <!-- card text content -->
        <div class="card-body p-4 d-flex flex-column flex-grow-1">
            <h4 class="card-title fw-bold mb-1 text-dark">Badminton Court B</h4>
            <p class="small text-muted mb-3">Demo Sports Hall</p>
            <div class="d-flex align-items-center gap-3 small text-muted">
                <span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
                <span><strong>RM 10</strong> / hour</span>
            </div>
            <a href="booking?facilityId=2"
               class="btn shadow-sm baloo align-self-end mt-auto
                      bg-white bg-opacity-25
                      border border-white border-opacity-50
                      text-primary">
                Book Now
            </a>
        </div>
    </div>
</div>
			
			<!-- Basketball Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/facilities/Basketball_Court.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
					<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Hot
				    </span>
			
			        <!-- card text content -->
			        <div class="card-body p-4 d-flex flex-column flex-grow-1">
			            <h4 class="card-title fw-bold mb-1 text-dark">Basketball Court</h4>
			            <p class="small text-muted mb-3">Demo Outdoor Courts</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 20:00</span>
			                <span><strong>RM 20</strong> / hour</span>
			            </div>
			            <a href="booking?facilityId=3"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
			        </div>
			    </div>
			</div>
			
			<!-- Tennis Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/facilities/Tennis_Court.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
					<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Hot
				    </span>
			
			        <!-- card text content -->
			        <div class="card-body p-4 d-flex flex-column flex-grow-1">
			            <h4 class="card-title fw-bold mb-1 text-dark">Tennis Court</h4>
			            <p class="small text-muted mb-3">Demo Outdoor Courts</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 20:00</span>
			                <span><strong>RM 15</strong> / hour</span>
			            </div>
			            <a href="booking?facilityId=4"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
			        </div>
			    </div>
			</div>
			
			<!-- Futsal Court -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/facilities/Futsal_Court.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
					<span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Hot
				    </span>
			
			        <!-- card text content -->
			        <div class="card-body p-4 d-flex flex-column flex-grow-1">
			            <h4 class="card-title fw-bold mb-1 text-dark">Futsal Court</h4>
			            <p class="small text-muted mb-3">Demo Sports Field</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 22:00</span>
			                <span><strong>RM 30</strong> / hour</span>
			            </div>
			            <a href="booking?facilityId=5"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
			        </div>
			    </div>
			</div>
			
			<!-- Swimming Pool -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/facilities/Swimming_Pool.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
				    <span class="badge rounded-pill text-bg-warning position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Maintenance
				    </span>
			
			        <!-- card text content -->
			        <div class="card-body p-4 d-flex flex-column flex-grow-1">
			            <h4 class="card-title fw-bold mb-1 text-dark">Swimming Pool</h4>
			            <p class="small text-muted mb-3">Demo Aquatic Centre</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 09:00 - 18:00</span>
			                <span><strong>RM 12</strong> / hour</span>
			            </div>
			            <a href="booking?facilityId=6"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
			        </div>
			    </div>
			</div>
			
			<!-- Gym -->
			<div class="col facility-item">
			    <div class="card h-100 border-0 position-relative" style="border-radius:12px; overflow:hidden;">
			        <img src="images/facilities/Gym.jpg" class="card-img-top" style="height:250px; object-fit:cover;">
				    <span class="badge rounded-pill text-bg-danger position-absolute top-0 end-0 m-2">
				        <i class="bi bi-fire me-1"></i>Hot
				    </span>
			
			        <!-- card text content -->
			        <div class="card-body p-4 d-flex flex-column flex-grow-1">
			            <h4 class="card-title fw-bold mb-1 text-dark">Gym</h4>
			            <p class="small text-muted mb-3">Demo Fitness Centre</p>
			            <div class="d-flex align-items-center gap-3 small text-muted">
			                <span><i class="bi bi-clock me-1"></i> 08:00 - 21:00</span>
			                <span><strong>RM 8</strong> / hour</span>
			            </div>
			            <a href="booking?facilityId=7"
			               class="btn shadow-sm baloo align-self-end mt-auto
			                      bg-white bg-opacity-25
			                      border border-white border-opacity-50
			                      text-primary">
			                Book Now
			            </a>
			        </div>
			    </div>
			</div>
		</div>
	</div>
</div>
<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
</body>
</html>
