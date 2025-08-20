<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <h1><i class="fas fa-user-shield" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Admin Dashboard</h1>
                <p class="text-muted">Welcome back, <strong>${username}</strong>! You have full administrative access to the hospital system.</p>
            </div>
            <div class="d-flex" style="gap: 1rem;">
                <span class="badge badge-info">Role: ${role}</span>
                <span class="badge badge-success">Admin Access</span>
            </div>
        </div>

        <!-- Statistics Cards -->
        <div class="grid four mb-6">
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-users"></i>
                </div>
                <div class="number">${dashboardData.totalPatients}</div>
                <div class="label">Total Patients</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-user-md"></i>
                </div>
                <div class="number">${dashboardData.totalDoctors}</div>
                <div class="label">Doctors</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="number">${dashboardData.totalAppointments}</div>
                <div class="label">Appointments</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="number">${dashboardData.pendingAppointments}</div>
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
                
                <a class="card" href="${pageContext.request.contextPath}/app/admin/appointments">
                    <div class="d-flex align-center">
                        <i class="fas fa-calendar-alt text-primary" style="font-size: 2rem; margin-right: 1rem;"></i>
                        <div>
                            <h4>Manage Appointments</h4>
                            <p>Schedule and manage appointments with full details</p>
                        </div>
                    </div>
                </a>
            </div>
        </div>

        <!-- System Overview -->
        <div class="grid two mt-6">
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-chart-line" style="margin-right: 0.5rem; color: var(--primary-color);"></i>System Overview</h3>
                </div>
                <div class="card-body">
                    <div class="d-flex justify-between mb-3">
                        <span>Database Status</span>
                        <span class="badge badge-${dashboardData.databaseConnected ? 'success' : 'danger'}">${dashboardData.databaseConnected ? 'Connected' : 'Disconnected'}</span>
                    </div>
                    <div class="d-flex justify-between mb-3">
                        <span>Server Status</span>
                        <span class="badge badge-success">${dashboardData.serverStatus}</span>
                    </div>
                    <div class="d-flex justify-between mb-3">
                        <span>Last Backup</span>
                        <span>${dashboardData.lastBackup}</span>
                    </div>
                    <div class="d-flex justify-between mb-3">
                        <span>System Uptime</span>
                        <span>${dashboardData.systemUptime}</span>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem; color: var(--warning-color);"></i>Alerts & Notifications</h3>
                </div>
                <div class="card-body">
                    <c:forEach var="alert" items="${dashboardData.alerts}">
                        <div class="alert alert-${alert.type} mb-3">
                            <i class="${alert.icon}"></i>
                            <strong>${alert.message}</strong>
                        </div>
                    </c:forEach>
                    
                    <c:if test="${empty dashboardData.alerts}">
                        <div class="alert alert-success mb-3">
                            <i class="fas fa-check-circle"></i>
                            <strong>All systems running smoothly</strong>
                        </div>
                    </c:if>
                </div>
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
                        <c:forEach var="activity" items="${dashboardData.recentActivity}">
                            <tr>
                                <td>${activity.type}</td>
                                <td>${activity.description}</td>
                                <td>${activity.time}</td>
                                <td><span class="badge badge-success">${activity.status}</span></td>
                            </tr>
                        </c:forEach>
                        
                        <c:if test="${empty dashboardData.recentActivity}">
                            <tr>
                                <td colspan="4" class="text-center text-muted">No recent activity</td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>
</body>
</html>
