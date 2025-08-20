<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <h1><i class="fas fa-tachometer-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Dashboard</h1>
                <p class="text-muted">Welcome back, ${sessionScope.user.username}! Here's your hospital overview.</p>
            </div>
        </div>

        <!-- Statistics Cards -->
        <div class="grid four mb-6">
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-users"></i>
                </div>
                <div class="number">-</div>
                <div class="label">Total Patients</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="number">-</div>
                <div class="label">Doctors</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="number">-</div>
                <div class="label">Appointments</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="number">-</div>
                <div class="label">Pending</div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="card">
            <div class="card-header">
                <h3><i class="fas fa-bolt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Quick Actions</h3>
            </div>
            <div class="grid three">
                <a class="card" href="${pageContext.request.contextPath}/app/patients">
                    <div class="d-flex align-center">
                        <i class="fas fa-user-plus text-primary" style="font-size: 2rem; margin-right: 1rem;"></i>
                        <div>
                            <h4>Manage Patients</h4>
                            <p>Add, edit, and view patient information</p>
                        </div>
                    </div>
                </a>
                
                <a class="card" href="${pageContext.request.contextPath}/app/doctors">
                    <div class="d-flex align-center">
                        <i class="fas fa-stethoscope text-primary" style="font-size: 2rem; margin-right: 1rem;"></i>
                        <div>
                            <h4>Manage Doctors</h4>
                            <p>Manage doctor profiles and schedules</p>
                        </div>
                    </div>
                </a>
                
                <a class="card" href="${pageContext.request.contextPath}/app/appointments">
                    <div class="d-flex align-center">
                        <i class="fas fa-calendar-alt text-primary" style="font-size: 2rem; margin-right: 1rem;"></i>
                        <div>
                            <h4>Manage Appointments</h4>
                            <p>Schedule and manage appointments</p>
                        </div>
                    </div>
                </a>
            </div>
        </div>

        <!-- Recent Activity -->
        <div class="card mt-6">
            <div class="card-header">
                <h3><i class="fas fa-history" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Recent Activity</h3>
            </div>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Activity</th>
                            <th>User</th>
                            <th>Time</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td colspan="4" class="text-center text-muted">
                                <i class="fas fa-info-circle"></i>
                                Recent activity will appear here
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>
</body>
</html>