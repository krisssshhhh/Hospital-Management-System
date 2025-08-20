<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Dashboard - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <h1><i class="fas fa-user-injured" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Patient Dashboard</h1>
                <p class="text-muted">Welcome back, <strong>${username}</strong>! Here's your health information overview.</p>
            </div>
            <div class="d-flex" style="gap: 1rem;">
                <span class="badge badge-info">Role: ${role}</span>
                <span class="badge badge-success">Patient</span>
            </div>
        </div>

        <!-- Success/Error Messages -->
        <c:if test="${not empty success}">
            <div class="alert alert-success">
                <i class="fas fa-check-circle" style="margin-right: 0.5rem;"></i>
                ${success}
            </div>
        </c:if>

        <c:if test="${not empty error}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                ${error}
            </div>
        </c:if>

        <!-- Patient Health Summary -->
        <div class="grid four mb-6">
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-calendar-check"></i>
                </div>
                <div class="number">${upcomingAppointments.size()}</div>
                <div class="label">Upcoming Appointments</div>
                <div style="margin-top: 1rem;">
                    <a href="${pageContext.request.contextPath}/app/patient/appointments" class="btn btn-primary btn-sm">
                        <i class="fas fa-eye" style="margin-right: 0.5rem;"></i>View All
                    </a>
                </div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-history"></i>
                </div>
                <div class="number">${allAppointments.size()}</div>
                <div class="label">Total Appointments</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-pills"></i>
                </div>
                <div class="number">2</div>
                <div class="label">Active Prescriptions</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-file-medical"></i>
                </div>
                <div class="number">8</div>
                <div class="label">Medical Reports</div>
            </div>
        </div>

        <!-- Reschedule Form -->
        <c:if test="${showRescheduleForm}">
            <div class="card" style="margin-bottom: 2rem;">
                <div class="card-header">
                    <h3><i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--warning-color);"></i>Reschedule Appointment</h3>
                    <button class="btn btn-secondary btn-sm" onclick="hideRescheduleForm()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="card-body">
                    <form method="post" action="${pageContext.request.contextPath}/app/patient/dashboard" id="rescheduleForm">
                        <input type="hidden" name="action" value="reschedule">
                        <input type="hidden" name="appointmentId" value="${appointment.id}">
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="rescheduleDoctorId" class="form-label">Select Doctor</label>
                                <select id="rescheduleDoctorId" name="doctorId" class="form-control" required>
                                    <c:forEach var="doctor" items="${doctors}">
                                        <option value="${doctor.id}" ${doctor.id == appointment.doctorId ? 'selected' : ''}>
                                            ${doctor.name} - ${doctor.specialization}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="rescheduleAppointmentDate" class="form-label">New Appointment Date</label>
                                <input type="date" id="rescheduleAppointmentDate" name="appointmentDate" class="form-control" 
                                       value="${appointment.appointmentDate}" 
                                       min="${java.time.LocalDate.now()}" required>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="rescheduleAppointmentTime" class="form-label">New Appointment Time</label>
                                <select id="rescheduleAppointmentTime" name="appointmentTime" class="form-control" required>
                                    <option value="09:00" ${appointment.appointmentTime.toString().startsWith('09:') ? 'selected' : ''}>9:00 AM</option>
                                    <option value="10:00" ${appointment.appointmentTime.toString().startsWith('10:') ? 'selected' : ''}>10:00 AM</option>
                                    <option value="11:00" ${appointment.appointmentTime.toString().startsWith('11:') ? 'selected' : ''}>11:00 AM</option>
                                    <option value="12:00" ${appointment.appointmentTime.toString().startsWith('12:') ? 'selected' : ''}>12:00 PM</option>
                                    <option value="14:00" ${appointment.appointmentTime.toString().startsWith('14:') ? 'selected' : ''}>2:00 PM</option>
                                    <option value="15:00" ${appointment.appointmentTime.toString().startsWith('15:') ? 'selected' : ''}>3:00 PM</option>
                                    <option value="16:00" ${appointment.appointmentTime.toString().startsWith('16:') ? 'selected' : ''}>4:00 PM</option>
                                    <option value="17:00" ${appointment.appointmentTime.toString().startsWith('17:') ? 'selected' : ''}>5:00 PM</option>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="rescheduleReason" class="form-label">Reason for Rescheduling</label>
                                <textarea id="rescheduleReason" name="reason" class="form-control" rows="3" 
                                          placeholder="Please describe your reason for rescheduling">${appointment.reason}</textarea>
                            </div>
                        </div>

                        <div class="form-actions">
                            <button type="button" class="btn btn-secondary" onclick="hideRescheduleForm()">
                                <i class="fas fa-times" style="margin-right: 0.5rem;"></i>Cancel
                            </button>
                            <button type="submit" class="btn btn-warning">
                                <i class="fas fa-calendar-alt" style="margin-right: 0.5rem;"></i>Reschedule
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </c:if>

        <!-- Upcoming Appointments -->
        <div class="card">
            <div class="card-header">
                <h3><i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Upcoming Appointments</h3>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty upcomingAppointments}">
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Date & Time</th>
                                        <th>Doctor</th>
                                        <th>Specialization</th>
                                        <th>Status</th>
                                        <th>Reason</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="appointment" items="${upcomingAppointments}">
                                        <tr>
                                            <td>
                                                <div>
                                                    <strong>${appointment.appointmentDate}</strong><br>
                                                    <small>${appointment.appointmentTime}</small>
                                                </div>
                                            </td>
                                            <td>
                                                <c:forEach var="doctor" items="${doctors}">
                                                    <c:if test="${doctor.id == appointment.doctorId}">
                                                        ${doctor.name}
                                                    </c:if>
                                                </c:forEach>
                                            </td>
                                            <td>
                                                <c:forEach var="doctor" items="${doctors}">
                                                    <c:if test="${doctor.id == appointment.doctorId}">
                                                        ${doctor.specialization}
                                                    </c:if>
                                                </c:forEach>
                                            </td>
                                            <td>
                                                <span class="badge badge-${appointment.status == 'confirmed' ? 'success' : 'warning'}">
                                                    ${appointment.status}
                                                </span>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${not empty appointment.reason}">
                                                        ${appointment.reason}
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted">No reason specified</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="table-actions">
                                                    <a href="${pageContext.request.contextPath}/app/patient/appointments?action=view&id=${appointment.id}" 
                                                       class="btn btn-info btn-sm" title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </a>
                                                    <a href="?action=reschedule&id=${appointment.id}" 
                                                       class="btn btn-warning btn-sm" title="Reschedule">
                                                        <i class="fas fa-calendar-alt"></i>
                                                    </a>
                                                    <a href="?action=cancel&id=${appointment.id}" 
                                                       class="btn btn-danger btn-sm" 
                                                       onclick="return confirm('Are you sure you want to cancel this appointment?')" 
                                                       title="Cancel">
                                                        <i class="fas fa-times"></i>
                                                    </a>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center" style="padding: 2rem;">
                            <i class="fas fa-calendar-times" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                            <h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Upcoming Appointments</h4>
                            <p style="color: var(--gray-500); margin-bottom: 1.5rem;">You don't have any upcoming appointments scheduled.</p>
                            <a href="${pageContext.request.contextPath}/app/patient/appointments?action=book" class="btn btn-primary">
                                <i class="fas fa-plus" style="margin-right: 0.5rem;"></i>Book New Appointment
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="grid three mt-6">
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-calendar-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Book Appointment</h3>
                </div>
                <div class="card-body">
                    <p>Schedule a new appointment with any specialist</p>
                    <div class="form-actions">
                        <a href="${pageContext.request.contextPath}/app/patient/appointments?action=book" class="btn btn-primary">Book Now</a>
                        <a href="${pageContext.request.contextPath}/app/patient/appointments" class="btn btn-secondary">View All</a>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-file-medical" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Medical Records</h3>
                </div>
                <div class="card-body">
                    <p>Access your complete medical history and reports</p>
                    <div class="form-actions">
                        <a href="#" class="btn btn-primary">View Records</a>
                        <a href="#" class="btn btn-secondary">Download</a>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-pills" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Prescriptions</h3>
                </div>
                <div class="card-body">
                    <p>View your current and past prescriptions</p>
                    <div class="form-actions">
                        <a href="#" class="btn btn-primary">View Prescriptions</a>
                        <a href="#" class="btn btn-secondary">Refill Request</a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recent Health Updates -->
        <div class="grid two mt-6">
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-heartbeat" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Recent Health Updates</h3>
                </div>
                <div class="card-body">
                    <div class="alert alert-success mb-3">
                        <i class="fas fa-check-circle"></i>
                        <strong>Blood pressure</strong> - Normal range (120/80)
                    </div>
                    <div class="alert alert-info mb-3">
                        <i class="fas fa-info-circle"></i>
                        <strong>Weight</strong> - 70 kg (stable)
                    </div>
                    <div class="alert alert-warning mb-3">
                        <i class="fas fa-exclamation-triangle"></i>
                        <strong>Next checkup</strong> - Due in 2 weeks
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-bell" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Notifications</h3>
                </div>
                <div class="card-body">
                    <c:if test="${not empty upcomingAppointments}">
                        <c:forEach var="appointment" items="${upcomingAppointments}" begin="0" end="2">
                            <div class="alert alert-info mb-3">
                                <i class="fas fa-calendar"></i>
                                <strong>Appointment reminder</strong> - ${appointment.appointmentDate} at ${appointment.appointmentTime}
                            </div>
                        </c:forEach>
                    </c:if>
                    <div class="alert alert-success mb-3">
                        <i class="fas fa-file-medical"></i>
                        <strong>New report available</strong> - Blood test results
                    </div>
                    <div class="alert alert-warning mb-3">
                        <i class="fas fa-pills"></i>
                        <strong>Prescription reminder</strong> - Take medicine after meals
                    </div>
                </div>
            </div>
        </div>

        <!-- Health Tips -->
        <div class="card mt-6">
            <div class="card-header">
                <h3><i class="fas fa-lightbulb" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Health Tips</h3>
            </div>
            <div class="card-body">
                <div class="grid three">
                    <div class="text-center">
                        <i class="fas fa-water text-primary" style="font-size: 2rem; margin-bottom: 1rem;"></i>
                        <h4>Stay Hydrated</h4>
                        <p>Drink at least 8 glasses of water daily for optimal health</p>
                    </div>
                    <div class="text-center">
                        <i class="fas fa-walking text-primary" style="font-size: 2rem; margin-bottom: 1rem;"></i>
                        <h4>Regular Exercise</h4>
                        <p>30 minutes of daily exercise improves overall well-being</p>
                    </div>
                    <div class="text-center">
                        <i class="fas fa-bed text-primary" style="font-size: 2rem; margin-bottom: 1rem;"></i>
                        <h4>Quality Sleep</h4>
                        <p>7-8 hours of sleep helps in recovery and health maintenance</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        function hideRescheduleForm() {
            window.location.href = '?action=';
        }

        // Auto-refresh dashboard every 30 seconds for real-time updates
        document.addEventListener('DOMContentLoaded', function() {
            setInterval(function() {
                if (!document.querySelector('.card-header h3').textContent.includes('Reschedule')) {
                    // Only refresh if we're not showing the reschedule form
                    fetch(window.location.href)
                        .then(response => response.text())
                        .then(html => {
                            const parser = new DOMParser();
                            const doc = parser.parseFromString(html, 'text/html');
                            
                            // Update upcoming appointments table
                            const newTable = doc.querySelector('.table-container');
                            const currentTable = document.querySelector('.table-container');
                            if (newTable && currentTable) {
                                currentTable.innerHTML = newTable.innerHTML;
                            }
                            
                            // Update dashboard cards
                            const newCards = doc.querySelectorAll('.dashboard-card .number');
                            const currentCards = document.querySelectorAll('.dashboard-card .number');
                            newCards.forEach((card, index) => {
                                if (currentCards[index]) {
                                    currentCards[index].textContent = card.textContent;
                                }
                            });
                        })
                        .catch(error => console.log('Auto-refresh failed:', error));
                }
            }, 30000);
        });

        // Form validation for reschedule form
        document.getElementById('rescheduleForm')?.addEventListener('submit', function(e) {
            const doctorId = document.getElementById('rescheduleDoctorId').value;
            const appointmentDate = document.getElementById('rescheduleAppointmentDate').value;
            const appointmentTime = document.getElementById('rescheduleAppointmentTime').value;
            
            if (!doctorId || !appointmentDate || !appointmentTime) {
                e.preventDefault();
                alert('Please fill in all required fields');
                return false;
            }
        });
    </script>
</body>
</html>
