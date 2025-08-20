<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patient Details - Doctor Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="d-flex justify-between align-center" style="margin-bottom: 2rem;">
            <div>
                <h1><i class="fas fa-user-circle" style="margin-right: 0.75rem; color: var(--primary-color);"></i>Patient Details</h1>
                <p class="text-muted">Detailed information about ${patient.name}</p>
            </div>
            <div class="d-flex align-center" style="gap: 1rem;">
                <a href="?action=" class="btn btn-secondary">
                    <i class="fas fa-arrow-left" style="margin-right: 0.5rem;"></i>Back to Patients
                </a>
                <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-primary">
                    <i class="fas fa-home" style="margin-right: 0.5rem;"></i>Dashboard
                </a>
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

        <!-- Patient Information -->
        <div class="card" style="margin-bottom: 2rem;">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fas fa-user" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                    Personal Information
                </h3>
            </div>
            <div class="card-body">
                <div class="row">
                    <div class="col-md-6">
                        <div class="info-group">
                            <label><strong>Full Name:</strong></label>
                            <span>${patient.name}</span>
                        </div>
                        <div class="info-group">
                            <label><strong>Age:</strong></label>
                            <span>
                                <c:choose>
                                    <c:when test="${patient.age != null and patient.age > 0}">
                                        ${patient.age} years
                                    </c:when>
                                    <c:otherwise>
                                        <span class="text-muted">N/A</span>
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="info-group">
                            <label><strong>Gender:</strong></label>
                            <span>
                                <c:choose>
                                    <c:when test="${patient.gender == 'Male'}">
                                        <span class="badge badge-info">Male</span>
                                    </c:when>
                                    <c:when test="${patient.gender == 'Female'}">
                                        <span class="badge badge-warning">Female</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-secondary">${patient.gender}</span>
                                    </c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="info-group">
                            <label><strong>Contact:</strong></label>
                            <span>
                                <c:if test="${not empty patient.contact}">
                                    <a href="tel:${patient.contact}" class="text-primary">
                                        <i class="fas fa-phone" style="margin-right: 0.5rem;"></i>
                                        ${patient.contact}
                                    </a>
                                </c:if>
                                <c:if test="${empty patient.contact}">
                                    <span class="text-muted">N/A</span>
                                </c:if>
                            </span>
                        </div>
                        <div class="info-group">
                            <label><strong>Username:</strong></label>
                            <span>
                                <c:if test="${not empty patient.username}">
                                    <span class="text-primary">
                                        <i class="fas fa-user" style="margin-right: 0.5rem;"></i>
                                        ${patient.username}
                                    </span>
                                </c:if>
                                <c:if test="${empty patient.username}">
                                    <span class="text-muted">N/A</span>
                                </c:if>
                            </span>
                        </div>
                        <div class="info-group">
                            <label><strong>Address:</strong></label>
                            <span>
                                <c:if test="${not empty patient.address}">
                                    <i class="fas fa-map-marker-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                                    ${patient.address}
                                </c:if>
                                <c:if test="${empty patient.address}">
                                    <span class="text-muted">N/A</span>
                                </c:if>
                            </span>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Appointments History -->
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                    Appointment History
                </h3>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty appointments and appointments.size() > 0}">
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Time</th>
                                        <th>Status</th>
                                        <th>Notes</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="appointment" items="${appointments}" varStatus="status">
                                        <c:if test="${appointment != null}">
                                        <tr>
                                            <td>
                                                <c:if test="${not empty appointment.appointmentDate}">
                                                    ${appointment.appointmentDate}
                                                </c:if>
                                                <c:if test="${empty appointment.appointmentDate}">
                                                    <span class="text-muted">N/A</span>
                                                </c:if>
                                            </td>
                                            <td>
                                                <c:if test="${not empty appointment.appointmentTime}">
                                                    ${appointment.appointmentTime}
                                                </c:if>
                                                <c:if test="${empty appointment.appointmentTime}">
                                                    <span class="text-muted">N/A</span>
                                                </c:if>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${appointment.status == 'pending'}">
                                                        <span class="badge badge-warning">${appointment.status}</span>
                                                    </c:when>
                                                    <c:when test="${appointment.status == 'confirmed'}">
                                                        <span class="badge badge-info">${appointment.status}</span>
                                                    </c:when>
                                                    <c:when test="${appointment.status == 'in_progress'}">
                                                        <span class="badge badge-primary">${appointment.status}</span>
                                                    </c:when>
                                                    <c:when test="${appointment.status == 'completed'}">
                                                        <span class="badge badge-success">${appointment.status}</span>
                                                    </c:when>
                                                    <c:when test="${appointment.status == 'cancelled'}">
                                                        <span class="badge badge-danger">${appointment.status}</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-secondary">${appointment.status}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:if test="${not empty appointment.notes}">
                                                    ${appointment.notes}
                                                </c:if>
                                                <c:if test="${empty appointment.notes}">
                                                    <span class="text-muted">No notes</span>
                                                </c:if>
                                            </td>
                                            <td>
                                                <div class="table-actions">
                                                    <c:if test="${appointment.status == 'pending'}">
                                                        <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${appointment.id}, 'confirmed')" title="Confirm Appointment">
                                                            <i class="fas fa-check"></i> Confirm
                                                        </button>
                                                        <button class="btn btn-sm btn-danger" onclick="updateAppointmentStatus(${appointment.id}, 'cancelled')" title="Cancel Appointment">
                                                            <i class="fas fa-times"></i> Cancel
                                                        </button>
                                                        <button class="btn btn-sm btn-warning" onclick="rescheduleAppointment(${appointment.id})" title="Reschedule Appointment">
                                                            <i class="fas fa-calendar-alt"></i> Reschedule
                                                        </button>
                                                    </c:if>
                                                    <c:if test="${appointment.status == 'confirmed'}">
                                                        <button class="btn btn-sm btn-primary" onclick="updateAppointmentStatus(${appointment.id}, 'in_progress')" title="Start Treatment">
                                                            <i class="fas fa-play"></i> Start
                                                        </button>
                                                        <button class="btn btn-sm btn-warning" onclick="rescheduleAppointment(${appointment.id})" title="Reschedule Appointment">
                                                            <i class="fas fa-calendar-alt"></i> Reschedule
                                                        </button>
                                                    </c:if>
                                                    <c:if test="${appointment.status == 'in_progress'}">
                                                        <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${appointment.id}, 'completed')" title="Complete Treatment">
                                                            <i class="fas fa-check-double"></i> Complete
                                                        </button>
                                                        <button class="btn btn-sm btn-info" onclick="addAppointmentNotes(${appointment.id})" title="Add Notes">
                                                            <i class="fas fa-edit"></i> Notes
                                                        </button>
                                                    </c:if>
                                                    <c:if test="${appointment.status == 'completed'}">
                                                        <button class="btn btn-sm btn-info" onclick="addAppointmentNotes(${appointment.id})" title="Add Notes">
                                                            <i class="fas fa-edit"></i> Notes
                                                        </button>
                                                        <button class="btn btn-sm btn-secondary" onclick="viewAppointmentDetails(${appointment.id})" title="View Details">
                                                            <i class="fas fa-eye"></i> Details
                                                        </button>
                                                    </c:if>
                                                    <c:if test="${appointment.status == 'cancelled'}">
                                                        <button class="btn btn-sm btn-secondary" onclick="viewAppointmentDetails(${appointment.id})" title="View Details">
                                                            <i class="fas fa-eye"></i> Details
                                                        </button>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                        </c:if>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="text-center" style="padding: 2rem;">
                            <i class="fas fa-calendar-times" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                            <h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Appointments</h4>
                            <p style="color: var(--gray-500); margin-bottom: 1.5rem;">No appointment history found for this patient.</p>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        function updateAppointmentStatus(appointmentId, newStatus) {
            if (!confirm('Are you sure you want to mark this appointment as ' + newStatus + '?')) {
                return;
            }

            const params = new URLSearchParams();
            params.append('action', 'updateAppointmentStatus');
            params.append('appointmentId', appointmentId);
            params.append('status', newStatus);

            fetch('${pageContext.request.contextPath}/app/doctor/dashboard', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Appointment status updated successfully!');
                    location.reload(); // Refresh the page to show updated status
                } else {
                    alert('Error: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to update appointment status');
            });
        }

        function rescheduleAppointment(appointmentId) {
            const newDate = prompt('Enter new appointment date (YYYY-MM-DD):');
            if (newDate === null || newDate.trim() === '') {
                return;
            }

            const newTime = prompt('Enter new appointment time (HH:MM):');
            if (newTime === null || newTime.trim() === '') {
                return;
            }

            if (!confirm('Are you sure you want to reschedule this appointment to ' + newDate + ' at ' + newTime + '?')) {
                return;
            }

            const params = new URLSearchParams();
            params.append('action', 'rescheduleAppointment');
            params.append('appointmentId', appointmentId);
            params.append('newDate', newDate);
            params.append('newTime', newTime);

            fetch('${pageContext.request.contextPath}/app/doctor/dashboard', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Appointment rescheduled successfully!');
                    location.reload(); // Refresh the page to show updated schedule
                } else {
                    alert('Error: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to reschedule appointment');
            });
        }

        function addAppointmentNotes(appointmentId) {
            const notes = prompt('Enter notes for this appointment:');
            if (notes === null || notes.trim() === '') {
                return;
            }

            const params = new URLSearchParams();
            params.append('action', 'addAppointmentNotes');
            params.append('appointmentId', appointmentId);
            params.append('notes', notes);

            fetch('${pageContext.request.contextPath}/app/doctor/dashboard', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Notes added successfully!');
                    location.reload(); // Refresh the page to show updated notes
                } else {
                    alert('Error: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to add notes');
            });
        }

        function viewAppointmentDetails(appointmentId) {
            alert('Viewing details for appointment ' + appointmentId + '. This would show detailed appointment information including medical notes, treatment history, and patient feedback.');
        }
    </script>
</body>
</html>
