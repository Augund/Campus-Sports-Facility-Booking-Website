<%@ taglib prefix="c" uri="jakarta.tags.core" %>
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
		    
		    <div class="collapse navbar-collapse fredoka fs-5" id="navbarSupportedContent">
		      <ul class="navbar-nav mx-auto mb-2 mb-lg-0 gap-3 fw-semibold">
		        <li class="nav-item">
		          <a class="nav-link text-white" href="${pageContext.request.contextPath}/Home">Home</a>
		        </li>
		        <li class="nav-item">
		          <a class="nav-link text-white" href="Facilities">Facilities</a>
		        </li>
		        <li class="nav-item dropdown">
		          <a class="nav-link dropdown-toggle text-white" href="#" role="button" data-bs-toggle="dropdown">
		            Book
		          </a>
		          <ul class="dropdown-menu shadow transparent-nav">
		            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/booking">Book a Facility</a></li>
		            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/my-bookings">My Bookings</a></li>
		            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/faq_Con">Booking Policies</a></li>
		          </ul>

		        </li>
		       <!-- Registration button -->
		          <li class="nav-item dropdown">
		          <a class="nav-link dropdown-toggle text-white" href="#" role="button" data-bs-toggle="dropdown">
		            Account
		          </a>
		              <ul class="dropdown-menu shadow transparent-nav z-10">
		                <c:choose>
		                  <c:when test="${not empty sessionScope.userId}">
		                    <c:if test="${sessionScope.role eq 'ADMIN'}">
		                      <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin">Admin Dashboard</a></li>
		                    </c:if>
		                    <li>
		                      <form method="post" action="${pageContext.request.contextPath}/logout">
		                        <input type="hidden" name="csrfToken" value="${sessionScope.facilityFormToken}">
		                        <button type="submit" class="dropdown-item">Sign Out</button>
		                      </form>
		                    </li>
		                  </c:when>
		                  <c:otherwise>
		                    <li><a class="dropdown-item" href="Login">Login</a></li>
		                    <li><a class="dropdown-item" href="Register">Register</a></li>
		                  </c:otherwise>
		                </c:choose>
		              </ul>
		        </li>
		        <!-- Registration button -->
		      </ul>
		  </div>
		  
          <c:if test="${not empty sessionScope.fullName}">
            <p class="mb-0 text-white fredoka">Welcome back, <span class="fs-5"><c:out value="${sessionScope.fullName}"/></span></p>
            <i class="bi bi-person-fill p-2 fs-5"></i>
          </c:if>
		  
		  </div><!-- /.container-fluid -->
	</nav>
	</div>
