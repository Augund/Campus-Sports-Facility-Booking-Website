<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PlayOn-Login</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-yEPZ7jP9S0QKiUQ0m3jjsO4ProIW7wvR9gXkI7JOGa2XVsw53Yke2bsdkBbjmmiX" crossorigin="anonymous">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
<link rel="stylesheet" href="css/carousel_card.css">
<link rel="stylesheet" href="css/header.css">
<link rel="stylesheet" href="css/background.css">
<link rel="stylesheet" href="css/foot.css">
<link rel="stylesheet" href="css/register-card.css">
<link rel="stylesheet" href="css/font.css">
</head>
<body class="d-flex flex-column" style="min-height:100vh; background-image: url('images/background/b0.png');">
<%@ include file="/WEB-INF/inc/header.jsp" %>
	
<!-- Login form -->
<div class="d-flex justify-content-center align-items-center w-100 py-4 flex-grow-1 px-3" style="background-image:url('images/background/b3.png'); background-size:cover; background-position:center;">

  <!-- Stack vertically on mobile; arrange horizontally on desktop -->
  <div class="register-card mx-auto d-flex flex-column flex-md-row "
       style="width: 100%; max-width: 900px;
       background-color:rgba(255,255,255,0.1); backdrop-filter:blur(50px);
       border-radius: 20px; overflow: hidden;">

    <!-- Hidden on mobile, visible on desktop, takes up 35% width -->
    <img src="images/login.jpg" class="d-none d-md-block" style="width: 35%; object-fit: cover; border-radius:20px;">
    
    <div class="card-body p-4 p-md-5 flex-grow-1 justify-content-center">
		<div class="">
	      <h5 class="card-title fw-bold fs-1 fredoka">Sign In</h5>
	      <p class="card-text text-muted ms-2 mt-1 baloo">Welcome~</p>
	            
	      <c:if test="${not empty accountError}">
	        <p class="alert alert-danger" role="alert"><c:out value="${accountError}"/></p>
	      </c:if>
	      <c:if test="${param.registered eq '1'}">
	        <p class="alert alert-success" role="status">Account created. Sign in to continue.</p>
	      </c:if>
	      <form id="loginForm" method="post" action="${pageContext.request.contextPath}/login">
	        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
	        <div class="mb-3 mt-1">
	          <label for="email" class="form-label fw-bold fredoka fs-4">Email</label>
	          <input id="email" name="email" type="email" class="form-control form-control-lg shadow-sm baloo" placeholder="Enter your email" maxlength="100" autocomplete="username" required value="<c:out value='${param.email}'/>">
	          <div class="invalid-feedback">Email format is invalid</div>
	        </div>
	        <div class="mb-3">
	          <label for="password" class="form-label fw-bold fredoka fs-4">Password</label>
	          <input id="password" name="password" type="password" class="form-control form-control-lg shadow-sm baloo" placeholder="Enter your password" maxlength="128" autocomplete="current-password" required>
	          <div class="invalid-feedback">This field is required</div>
	        </div>
	
	        <button type="submit" class="btn btn-warning w-100 py-3 fw-bold text-white mb-4 baloo fs-4 shadow" 
	        style="background-color: #F77B34; border: none; border-radius: 10px;">
	        Login
	        </button>
	        
	        <div class="text-center">
	          <span class="text-muted baloo">Don't have an account?</span>
	          <a href="register.jsp" class="text-decoration-none fw-bold fredoka" style="color: #0056b3;">Register here</a>
	        </div>
	      </form>
      	</div>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
</body>
</html>
