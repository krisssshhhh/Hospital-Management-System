<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<div class="topbar">
    <div class="container">
        <div class="d-flex justify-between align-center">
            <a href="${pageContext.request.contextPath}/app/dashboard" class="brand">
                <i class="fas fa-hospital-alt" style="margin-right: 0.5rem;"></i>
                HMS
            </a>
            
            <button class="mobile-menu-toggle" onclick="toggleMobileMenu()">
                <i class="fas fa-bars"></i>
            </button>
            
            <ul class="menu">
                <c:if test="${sessionScope.user != null}">
                    <li><a href="${pageContext.request.contextPath}/app/dashboard">
                        <i class="fas fa-tachometer-alt" style="margin-right: 0.5rem;"></i>
                        Dashboard
                    </a></li>
                    
                    <!-- Role-based navigation -->
                    <c:choose>
                        <c:when test="${sessionScope.role == 'admin'}">
                            <li><a href="${pageContext.request.contextPath}/app/patients">
                                <i class="fas fa-users" style="margin-right: 0.5rem;"></i>
                                Patients
                            </a></li>
                            <li><a href="${pageContext.request.contextPath}/app/doctors">
                                <i class="fas fa-user-md" style="margin-right: 0.5rem;"></i>
                                Doctors
                            </a></li>
                            <li><a href="${pageContext.request.contextPath}/app/admin/appointments">
                                <i class="fas fa-calendar-check" style="margin-right: 0.5rem;"></i>
                                Appointments
                            </a></li>
                        </c:when>
                        
                        <c:when test="${sessionScope.role == 'doctor'}">
                            <li><a href="${pageContext.request.contextPath}/app/doctor/patients">
                                <i class="fas fa-users" style="margin-right: 0.5rem;"></i>
                                My Patients
                            </a></li>
                            <li><a href="${pageContext.request.contextPath}/app/doctor/schedule">
                                <i class="fas fa-calendar-check" style="margin-right: 0.5rem;"></i>
                                My Schedule
                            </a></li>
                            <li><a href="#">
                                <i class="fas fa-file-medical" style="margin-right: 0.5rem;"></i>
                                Medical Records
                            </a></li>
                        </c:when>
                        
                        <c:when test="${sessionScope.role == 'patient'}">
                            <li><a href="${pageContext.request.contextPath}/app/patient/appointments">
                                <i class="fas fa-calendar-check" style="margin-right: 0.5rem;"></i>
                                My Appointments
                            </a></li>
                            <li><a href="#">
                                <i class="fas fa-file-medical" style="margin-right: 0.5rem;"></i>
                                My Records
                            </a></li>
                            <li><a href="#">
                                <i class="fas fa-pills" style="margin-right: 0.5rem;"></i>
                                Prescriptions
                            </a></li>
                        </c:when>
                    </c:choose>
                    
                    <li class="right">
                        <div class="d-flex align-center" style="gap: 1rem;">
                            <span class="badge badge-info">${sessionScope.role}</span>
                            <span>${sessionScope.user}</span>
                            <a href="${pageContext.request.contextPath}/logout">
                                <i class="fas fa-sign-out-alt" style="margin-right: 0.5rem;"></i>
                                Logout
                            </a>
                        </div>
                    </li>
                </c:if>
                
                <c:if test="${sessionScope.user == null}">
                    <li class="right">
                        <a href="${pageContext.request.contextPath}/login">
                            <i class="fas fa-sign-in-alt" style="margin-right: 0.5rem;"></i>
                            Login
                        </a>
                    </li>
                </c:if>
            </ul>
        </div>
    </div>
</div>

<script>
    function toggleMobileMenu() {
        const menu = document.querySelector('.menu');
        menu.classList.toggle('active');
    }
</script>
