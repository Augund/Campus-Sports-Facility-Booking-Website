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
    <c:set var="positions" value="${['far-left','left','center','right','far-right']}"/>
    <c:set var="ratings" value="${[4.5,4.0,5.0,3.5,4.5]}"/>
    <c:set var="hasFeatured" value="${false}"/>
    <c:forEach var="name" items="${['Gym','Badminton Court B','Swimming Pool','Tennis Court','Basketball Court']}" varStatus="card">
        <c:set var="facility" value="${homeFacilities[name]}"/>
        <c:if test="${not empty facility}">
            <c:set var="hasFeatured" value="${true}"/>
            <c:set var="active" value="${facility.status() eq 'ACTIVE'}"/>
            <c:set var="rating" value="${ratings[card.index]}"/>
            <div class="card card-${positions[card.index]}">
                <span class="badge rounded-pill ${active ? 'text-bg-danger' : 'text-bg-warning'} position-absolute top-0 end-0 m-2">
                    <i class="bi ${active ? 'bi-fire' : 'bi-tools'} me-1"></i>${active ? 'Hot' : 'Maintenance'}
                </span>
                <img src="<c:out value='${facility.imageFile()}'/>" class="card-img" alt="">
                <div class="card-content">
                    <h3><c:out value="${facility.name()}"/></h3>
                    <p class="slide-intro">RM ${facility.rateText()} / hour</p>
                    <div class="d-flex align-items-center gap-2">
                        <div class="rating">
                            <c:forEach var="star" begin="1" end="5">
                                <i class="bi bi-star${rating ge star ? '-fill' : (rating gt star - 1 ? '-half' : '')}"></i>
                            </c:forEach>
                            <span class="score text-muted">${rating}</span>
                        </div>
                        <c:choose>
                            <c:when test="${active}">
                                <a href="${pageContext.request.contextPath}/booking?facilityId=${facility.id()}"
                                   class="btn btn-info">Available</a>
                            </c:when>
                            <c:otherwise>
                                <button type="button" class="btn btn-secondary" disabled>Closed</button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </c:if>
    </c:forEach>
    <c:if test="${not hasFeatured}">
        <a href="${pageContext.request.contextPath}/Facilities" class="btn btn-primary">View Facilities</a>
    </c:if>
</div>
</div>

<%@ include file="/WEB-INF/inc/footer.jsp" %>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.9/dist/js/bootstrap.bundle.min.js" integrity="sha384-WyOxWvTyr1QaMPfiPJSv76iReVthorl5uWlFtZPyK0IEB0hGzo9y5Bp9mYanr8Bu" crossorigin="anonymous"></script>
<script src="js/card-active.js"></script>
<script src="js/btn-active.js"></script>
</body>
</html>
