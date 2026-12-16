<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>PlayOn-FAQ & Contact Us</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/font.css">
<link rel="stylesheet" href="css/accordinationBtn.css">
</head>
<body class="d-flex flex-column m-0" style="
    min-height: 100vh; 
    background-image: url('images/background/b0.png'); 
    background-size: cover; 
    background-position: center; 
    background-repeat: no-repeat;
    background-attachment: fixed;">
<%@ include file="/WEB-INF/inc/header.jsp" %>


<div class="card d-flex flex-column flex-md-row transparent-nav mx-auto mt-3 mb-3" style="width: 69%;">
  <div class="card-body justify-content-center">
		<!-- FQA -->
		<div class="accordion accordion-flush rounded-3 overflow-hidden shadow-lg" 
		id="accordionFlushExample" 
		style="--bs-accordion-bg: transparent;--bs-accordion-border-color: transparent;">
		  <div class="d-flex align-items-center justify-content-center mt-2">
		    <img src="images/faq.png" style="height:4rem; width:auto;">
		  </div>
		  <div class="m-2">
		  <div class="accordion-item mt-2">
		    <h2 class="accordion-header">
		      <button class="accordion-button collapsed fredoka fs-5 fw-medium text-light" type="button" data-bs-toggle="collapse" data-bs-target="#flush-collapseOne" aria-expanded="false" aria-controls="flush-collapseOne">
		        1. What sports facilities can I book?
		      </button>
		    </h2>
		    <div id="flush-collapseOne" class="accordion-collapse collapse" data-bs-parent="#accordionFlushExample">
		      <div class="accordion-body text-light">
		        <p class="ms-2">Our platform offers reservations for the following sports facilities:</p>
		        <ol class="list-group list-group-numbered mt-2" style="--bs-list-group-border-color: #F8AD45;">
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Badminton Court A &amp; B</strong> — Located at Demo Sports Hall, open 08:00–22:00, RM 10 per hour
		          </li>
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Basketball Court</strong> — Located at Demo Outdoor Courts, open 08:00–20:00, RM 20 per hour
		          </li>
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Tennis Court</strong> — Located at Demo Outdoor Courts, open 08:00–20:00, RM 15 per hour
		          </li>
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Futsal Court</strong> — Located at Demo Sports Field
		          </li>
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Swimming Pool</strong> — Located at Demo Aquatic Centre
		            <span class="text-white-50 fst-italic">(Currently under maintenance)</span>
		          </li>
		          <li class="list-group-item bg-transparent text-light">
		            <strong>Gym</strong> — Located at Demo Fitness Centre
		          </li>
		        </ol>
		        <p class="ms-2 mt-2">Availability, opening hours, and pricing are updated in real time on each facility’s page — simply click "Facility details" to view full information and available time slots.</p>
		      </div>
		    </div>
		  </div>
		  <div class="accordion-item">
		    <h2 class="accordion-header">
		      <button class="accordion-button collapsed fredoka fs-5 fw-medium text-light" type="button" data-bs-toggle="collapse" data-bs-target="#flush-collapseTwo" aria-expanded="false" aria-controls="flush-collapseTwo">
		        2. What is the booking process?
		      </button>
		    </h2>
		    <div id="flush-collapseTwo" class="accordion-collapse collapse text-light" data-bs-parent="#accordionFlushExample">
		      <div class="accordion-body">
		        Yes, you may cancel your booking. Simply go to <strong>"My Bookings"</strong> and cancel before your scheduled start time — please check your booking confirmation for the latest cancellation deadline.
		        If it’s past the self‑service cancellation time, please contact venue staff for assistance.
		        Repeated no‑shows without cancellation may affect your booking privileges.
		      </div>
		    </div>
		  </div>
		  <div class="accordion-item">
		    <h2 class="accordion-header">
		      <button class="accordion-button collapsed fredoka fs-5 fw-medium text-light" type="button" data-bs-toggle="collapse" data-bs-target="#flush-collapseThree" aria-expanded="false" aria-controls="flush-collapseThree">
		        3. Is there any charge for booking a venue?
		      </button>
		    </h2>
		    <div id="flush-collapseThree" class="accordion-collapse collapse text-light" data-bs-parent="#accordionFlushExample">
		      <div class="accordion-body">
		        Prices vary by facility and are clearly displayed on each venue’s card and details page.
		        Some facilities may be offered at no charge for students or staff — any applicable discount or free usage policy will be shown during the booking process.
		      </div>
		    </div>
		  </div>
		  </div>
		</div>

<!-- Contact Us -->
		<div class="accordion accordion-flush rounded-3 overflow-hidden mt-5 shadow-lg" 
		id="accordionFlushExample">
		    <div class="d-flex align-items-center justify-content-center mt-2">
  				<img src="images/contactUs.png" style="height:4rem; width:auto;">
			</div>
		  	
			<ul class="list-group mt-2 m-2" style="--bs-list-group-border-color: transparent;">
			  <li class="list-group-item bg-transparent text-light">
			    <h5 class="text-start fredoka">General Hotline</h5>
			    <p class="text-start">+603-1234 6767</p>
			  </li>
			  <li class="list-group-item bg-transparent text-light">
			    <h5 class="text-start fredoka">Email Address</h5>
			    <p class="text-start">sportsbookingsNo.67@university.edu.my</p>
			  </li>
			  <li class="list-group-item bg-transparent text-light">
			    <h5 class="text-start fredoka">Physical Address</h5>
			    <p class="text-start">Sports Centre Reception, Demo Sports Hall, RollingWood University Campus, Putrajaya</p>
			  </li>
			  <li class="list-group-item bg-transparent text-light">
			    <h5 class="text-start fredoka">Operating Hours</h5>
			    <p class="text-start">Monday–Friday: 8:00 AM – 5:00 PM | Closed on Public Holidays</p>
			  </li>
			</ul>
		</div>

  </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>