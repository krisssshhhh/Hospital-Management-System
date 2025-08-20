<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Appointments - Patient Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <jsp:include page="includes/header.jsp" />
    
    <div class="container">
        <div class="d-flex justify-between align-center" style="margin-bottom: 2rem;">
            <h1><i class="fas fa-calendar-check" style="margin-right: 0.75rem; color: var(--primary-color);"></i>My Appointments</h1>
            <button class="btn btn-primary" onclick="showBookingForm()">
                <i class="fas fa-plus" style="margin-right: 0.5rem;"></i>Book New Appointment
            </button>
        </div>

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

        <!-- Appointment Booking Form -->
        <c:if test="${showBookingForm}">
            <div class="card" style="margin-bottom: 2rem;">
                <div class="card-header">
                    <h3 class="card-title">
                        <i class="fas fa-calendar-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Book New Appointment
                    </h3>
                    <button class="btn btn-secondary btn-sm" onclick="hideBookingForm()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="card-body">
                    <form method="post" action="${pageContext.request.contextPath}/app/patient/appointments" id="bookingForm">
                        <input type="hidden" name="action" value="book">
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="doctorId" class="form-label">Select Doctor</label>
                                <select id="doctorId" name="doctorId" class="form-control" required>
                                    <option value="">Choose a doctor</option>
                                    <c:forEach var="doctor" items="${doctors}">
                                        <option value="${doctor.id}">${doctor.name} - ${doctor.specialization}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="appointmentDate" class="form-label">Appointment Date</label>
                                <input type="date" id="appointmentDate" name="appointmentDate" class="form-control" 
                                       min="${java.time.LocalDate.now()}" required>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="appointmentTime" class="form-label">Preferred Time</label>
                                <select id="appointmentTime" name="appointmentTime" class="form-control" required>
                                    <option value="">Select time</option>
                                    <option value="09:00">9:00 AM</option>
                                    <option value="10:00">10:00 AM</option>
                                    <option value="11:00">11:00 AM</option>
                                    <option value="12:00">12:00 PM</option>
                                    <option value="14:00">2:00 PM</option>
                                    <option value="15:00">3:00 PM</option>
                                    <option value="16:00">4:00 PM</option>
                                    <option value="17:00">5:00 PM</option>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="reason" class="form-label">Reason for Visit</label>
                                <textarea id="reason" name="reason" class="form-control" rows="3" 
                                          placeholder="Please describe your symptoms or reason for the appointment"></textarea>
                            </div>
                        </div>

                        <div class="form-actions">
                            <button type="button" class="btn btn-secondary" onclick="hideBookingForm()">
                                <i class="fas fa-times" style="margin-right: 0.5rem;"></i>Cancel
                            </button>
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-calendar-check" style="margin-right: 0.5rem;"></i>Book Appointment
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </c:if>

        <!-- Appointment Modification Form -->
        <c:if test="${modifyMode}">
            <div class="card" style="margin-bottom: 2rem;">
                <div class="card-header">
                    <h3 class="card-title">
                        <i class="fas fa-edit" style="margin-right: 0.5rem; color: var(--warning-color);"></i>
                        Modify Appointment
                    </h3>
                    <button class="btn btn-secondary btn-sm" onclick="hideModifyForm()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="card-body">
                    <form method="post" action="${pageContext.request.contextPath}/app/patient/appointments" id="modifyForm">
                        <input type="hidden" name="action" value="modify">
                        <input type="hidden" name="appointmentId" value="${appointment.id}">
                        
                        <div class="form-row">
                            <div class="form-group">
                                <label for="modifyDoctorId" class="form-label">Select Doctor</label>
                                <select id="modifyDoctorId" name="doctorId" class="form-control" required>
                                    <c:forEach var="doctor" items="${doctors}">
                                        <option value="${doctor.id}" ${doctor.id == appointment.doctorId ? 'selected' : ''}>
                                            ${doctor.name} - ${doctor.specialization}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="modifyAppointmentDate" class="form-label">Appointment Date</label>
                                <input type="date" id="modifyAppointmentDate" name="appointmentDate" class="form-control" 
                                       value="${appointment.appointmentDate}" 
                                       min="${java.time.LocalDate.now()}" required>
                            </div>
                        </div>

                        <div class="form-row">
                            <div class="form-group">
                                <label for="modifyAppointmentTime" class="form-label">Preferred Time</label>
                                <select id="modifyAppointmentTime" name="appointmentTime" class="form-control" required>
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
                                <label for="modifyReason" class="form-label">Reason for Visit</label>
                                <textarea id="modifyReason" name="reason" class="form-control" rows="3" 
                                          placeholder="Please describe your symptoms or reason for the appointment">${appointment.reason}</textarea>
                            </div>
                        </div>

                        <div class="form-actions">
                            <button type="button" class="btn btn-secondary" onclick="hideModifyForm()">
                                <i class="fas fa-times" style="margin-right: 0.5rem;"></i>Cancel
                            </button>
                            <button type="submit" class="btn btn-warning">
                                <i class="fas fa-save" style="margin-right: 0.5rem;"></i>Update Appointment
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </c:if>

        <!-- Appointment Details View -->
        <c:if test="${viewMode}">
            <div class="card" style="margin-bottom: 2rem;">
                <div class="card-header">
                    <h3 class="card-title">
                        <i class="fas fa-eye" style="margin-right: 0.5rem; color: var(--info-color);"></i>
                        Appointment Details
                    </h3>
                    <button class="btn btn-secondary btn-sm" onclick="hideViewMode()">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                <div class="card-body">
                    <div class="grid two">
                        <div>
                            <h4>Patient Information</h4>
                            <p><strong>Name:</strong> ${patient.name}</p>
                            <p><strong>Age:</strong> ${patient.age}</p>
                            <p><strong>Contact:</strong> ${patient.contact}</p>
                        </div>
                        <div>
                            <h4>Doctor Information</h4>
                            <p><strong>Name:</strong> ${doctor.name}</p>
                            <p><strong>Specialization:</strong> ${doctor.specialization}</p>
                            <p><strong>Contact:</strong> ${doctor.contact}</p>
                        </div>
                    </div>
                    <div style="margin-top: 1.5rem;">
                        <h4>Appointment Details</h4>
                        <p><strong>Date:</strong> ${appointment.appointmentDate}</p>
                        <p><strong>Time:</strong> ${appointment.appointmentTime}</p>
                        <p><strong>Status:</strong> <span class="badge badge-${appointment.status == 'confirmed' ? 'success' : appointment.status == 'pending' ? 'warning' : 'secondary'}">${appointment.status}</span></p>
                        <p><strong>Reason:</strong> ${appointment.reason}</p>
                    </div>
                </div>
            </div>
        </c:if>

        <!-- Appointments List -->
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fas fa-list" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                    My Appointments
                </h3>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty appointments}">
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
                                    <c:forEach var="appointment" items="${appointments}">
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
                                                <span class="badge badge-${appointment.status == 'confirmed' ? 'success' : appointment.status == 'pending' ? 'warning' : appointment.status == 'cancelled' ? 'danger' : 'secondary'}">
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
                                                    <a href="?action=view&id=${appointment.id}" class="btn btn-info btn-sm" title="View Details">
                                                        <i class="fas fa-eye"></i>
                                                    </a>
                                                    <c:if test="${appointment.status == 'pending' || appointment.status == 'confirmed'}">
                                                        <a href="?action=modify&id=${appointment.id}" class="btn btn-warning btn-sm" title="Modify">
                                                            <i class="fas fa-edit"></i>
                                                        </a>
                                                        <a href="?action=cancel&id=${appointment.id}" class="btn btn-danger btn-sm" 
                                                           onclick="return confirm('Are you sure you want to cancel this appointment?')" title="Cancel">
                                                            <i class="fas fa-times"></i>
                                                        </a>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center" style="padding: 3rem;">
                            <i class="fas fa-calendar-times" style="font-size: 4rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                            <h3 style="color: var(--gray-600); margin-bottom: 1rem;">No Appointments Found</h3>
                            <p style="color: var(--gray-500); margin-bottom: 2rem;">You haven't booked any appointments yet.</p>
                            <button class="btn btn-primary" onclick="showBookingForm()">
                                <i class="fas fa-plus" style="margin-right: 0.5rem;"></i>Book Your First Appointment
                            </button>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <jsp:include page="includes/footer.jsp" />

    <script>
        function showBookingForm() {
            window.location.href = '?action=book';
        }

        function hideBookingForm() {
            window.location.href = '?action=';
        }

        function hideModifyForm() {
            window.location.href = '?action=';
        }

        function hideViewMode() {
            window.location.href = '?action=';
        }

        // Set minimum date for appointment booking
        document.addEventListener('DOMContentLoaded', function() {
            const today = new Date().toISOString().split('T')[0];
            const dateInputs = document.querySelectorAll('input[type="date"]');
            dateInputs.forEach(input => {
                input.setAttribute('min', today);
            });

            // Auto-refresh appointments every 30 seconds for real-time updates
            setInterval(function() {
                if (!document.querySelector('.card-header h3').textContent.includes('Book') && 
                    !document.querySelector('.card-header h3').textContent.includes('Modify') &&
                    !document.querySelector('.card-header h3').textContent.includes('Details')) {
                    // Only refresh if we're on the main appointments list
                    fetch(window.location.href)
                        .then(response => response.text())
                        .then(html => {
                            const parser = new DOMParser();
                            const doc = parser.parseFromString(html, 'text/html');
                            const newTable = doc.querySelector('.table-container');
                            const currentTable = document.querySelector('.table-container');
                            if (newTable && currentTable) {
                                currentTable.innerHTML = newTable.innerHTML;
                            }
                        })
                        .catch(error => console.log('Auto-refresh failed:', error));
                }
            }, 30000);
        });

        // Form validation
        document.getElementById('bookingForm')?.addEventListener('submit', function(e) {
            const doctorId = document.getElementById('doctorId').value;
            const appointmentDate = document.getElementById('appointmentDate').value;
            const appointmentTime = document.getElementById('appointmentTime').value;
            
            if (!doctorId || !appointmentDate || !appointmentTime) {
                e.preventDefault();
                alert('Please fill in all required fields');
                return false;
            }
        });

        document.getElementById('modifyForm')?.addEventListener('submit', function(e) {
            const doctorId = document.getElementById('modifyDoctorId').value;
            const appointmentDate = document.getElementById('modifyAppointmentDate').value;
            const appointmentTime = document.getElementById('modifyAppointmentTime').value;
            
            if (!doctorId || !appointmentDate || !appointmentTime) {
                e.preventDefault();
                alert('Please fill in all required fields');
                return false;
            }
        });
    </script>
</body>
</html>
