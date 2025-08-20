<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Schedule - Doctor Dashboard - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <h1><i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>My Schedule</h1>
                <p class="text-muted">Welcome, <strong>${doctor.name}</strong>! Here's your appointment schedule for today.</p>
            </div>
            <div class="d-flex" style="gap: 1rem;">
                <span class="badge badge-info">Role: ${sessionScope.role}</span>
                <span class="badge badge-success">Today: ${today}</span>
                <span class="badge badge-primary">Total: ${totalAppointments} appointments</span>
            </div>
        </div>

        <!-- Error Messages -->
        <c:if test="${not empty error}">
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                ${error}
            </div>
        </c:if>

        <!-- Success Messages -->
        <c:if test="${not empty success}">
            <div class="alert alert-success">
                <i class="fas fa-check-circle" style="margin-right: 0.5rem;"></i>
                ${success}
            </div>
        </c:if>

        <!-- Schedule Overview -->
        <div class="card mb-4">
            <div class="card-header">
                <h3><i class="fas fa-calendar-day" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Today's Appointments</h3>
                <div class="d-flex align-items-center" style="gap: 1rem;">
                    <span class="badge badge-info">Only your appointments for today</span>
                    <button class="btn btn-sm btn-secondary" onclick="location.reload()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                </div>
            </div>
            <div class="card-body">
                <!-- Status Legend -->
                <div class="status-legend" style="margin-bottom: 1rem; padding: 0.75rem; background: var(--gray-100); border-radius: 0.5rem;">
                    <h6 style="margin-bottom: 0.5rem; color: var(--gray-700);"><i class="fas fa-info-circle"></i> Appointment Status Guide:</h6>
                    <div class="d-flex flex-wrap" style="gap: 0.5rem;">
                        <span class="badge badge-warning">Pending</span> <small>Awaiting your approval</small>
                        <span class="badge badge-success">Confirmed</span> <small>Approved, ready to start</small>
                        <span class="badge badge-primary">In Progress</span> <small>Treatment ongoing</small>
                        <span class="badge badge-info">Completed</span> <small>Treatment finished</small>
                        <span class="badge badge-danger">Cancelled</span> <small>Appointment cancelled</small>
                    </div>
                </div>

                <!-- Appointments Table -->
                <c:choose>
                    <c:when test="${empty appointments}">
                        <div class="text-center" style="padding: 2rem;">
                            <i class="fas fa-calendar-times" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                            <h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Appointments Today</h4>
                            <p style="color: var(--gray-500); margin-bottom: 1.5rem;">You don't have any appointments scheduled for today.</p>
                            <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-primary">
                                <i class="fas fa-arrow-left"></i> Back to Dashboard
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Time</th>
                                        <th>Patient Details</th>
                                        <th>Status</th>
                                        <th>Reason</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="apt" items="${appointments}">
                                        <tr data-appointment-id="${apt.id}">
                                            <td>
                                                <strong style="font-size: 1.1rem;">${apt.time}</strong>
                                            </td>
                                            <td>
                                                <div class="patient-info">
                                                    <strong style="color: var(--primary-color);">${apt.patientName}</strong>
                                                    <div class="patient-details" style="font-size: 0.9rem; color: var(--gray-600); margin-top: 0.25rem;">
                                                        <span><i class="fas fa-user"></i> Age: ${apt.patientAge}</span>
                                                        <span><i class="fas fa-venus-mars"></i> Gender: ${apt.patientGender}</span>
                                                        <span><i class="fas fa-phone"></i> ${apt.patientContact}</span>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${apt.status == 'pending'}">
                                                        <span class="badge badge-warning">Pending</span>
                                                    </c:when>
                                                    <c:when test="${apt.status == 'confirmed'}">
                                                        <span class="badge badge-success">Confirmed</span>
                                                    </c:when>
                                                    <c:when test="${apt.status == 'in_progress'}">
                                                        <span class="badge badge-primary">In Progress</span>
                                                    </c:when>
                                                    <c:when test="${apt.status == 'completed'}">
                                                        <span class="badge badge-info">Completed</span>
                                                    </c:when>
                                                    <c:when test="${apt.status == 'cancelled'}">
                                                        <span class="badge badge-danger">Cancelled</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge badge-secondary">${apt.status}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${empty apt.reason}">
                                                        <span class="text-muted">No reason specified</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        ${apt.reason}
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="table-actions">
                                                    <c:choose>
                                                        <c:when test="${apt.status == 'pending'}">
                                                            <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${apt.id}, 'confirmed')" title="Confirm Appointment">
                                                                <i class="fas fa-check"></i> Confirm
                                                            </button>
                                                            <button class="btn btn-sm btn-danger" onclick="updateAppointmentStatus(${apt.id}, 'cancelled')" title="Cancel Appointment">
                                                                <i class="fas fa-times"></i> Cancel
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${apt.status == 'confirmed'}">
                                                            <button class="btn btn-sm btn-primary" onclick="updateAppointmentStatus(${apt.id}, 'in_progress')" title="Start Treatment">
                                                                <i class="fas fa-play"></i> Start
                                                            </button>
                                                            <button class="btn btn-sm btn-info" onclick="addNotes(${apt.id})" title="Add Notes">
                                                                <i class="fas fa-edit"></i> Notes
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${apt.status == 'in_progress'}">
                                                            <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${apt.id}, 'completed')" title="Complete Treatment">
                                                                <i class="fas fa-check-double"></i> Complete
                                                            </button>
                                                            <button class="btn btn-sm btn-info" onclick="addNotes(${apt.id})" title="Add Notes">
                                                                <i class="fas fa-edit"></i> Notes
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${apt.status == 'completed'}">
                                                            <button class="btn btn-sm btn-info" onclick="addNotes(${apt.id})" title="Add Notes">
                                                                <i class="fas fa-edit"></i> Notes
                                                            </button>
                                                            <button class="btn btn-sm btn-secondary" onclick="viewDetails(${apt.id})" title="View Details">
                                                                <i class="fas fa-eye"></i> Details
                                                            </button>
                                                        </c:when>
                                                        <c:when test="${apt.status == 'cancelled'}">
                                                            <button class="btn btn-sm btn-secondary" onclick="viewDetails(${apt.id})" title="View Details">
                                                                <i class="fas fa-eye"></i> Details
                                                            </button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button class="btn btn-sm btn-secondary" onclick="viewDetails(${apt.id})" title="View Details">
                                                                <i class="fas fa-eye"></i> Details
                                                            </button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="grid three mt-6">
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-arrow-left" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Back to Dashboard</h3>
                </div>
                <div class="card-body">
                    <p>Return to your main dashboard overview</p>
                    <div class="form-actions">
                        <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-primary">Go to Dashboard</a>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-users" style="margin-right: 0.5rem; color: var(--primary-color);"></i>My Patients</h3>
                </div>
                <div class="card-body">
                    <p>View and manage your patient records</p>
                    <div class="form-actions">
                        <a href="${pageContext.request.contextPath}/app/doctor/patients" class="btn btn-primary">View Patients</a>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-calendar-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Add Notes</h3>
                </div>
                <div class="card-body">
                    <p>Add medical notes to any appointment</p>
                    <div class="form-actions">
                        <button class="btn btn-primary" onclick="addNotesToAny()">Add Notes</button>
                    </div>
                </div>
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
            params.append('action', 'updateStatus');
            params.append('appointmentId', appointmentId);
            params.append('status', newStatus);

            fetch('${pageContext.request.contextPath}/app/doctor/schedule', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    showAlert('success', data.message);
                    setTimeout(() => location.reload(), 1500); // Reload after 1.5 seconds
                } else {
                    showAlert('error', data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showAlert('error', 'Failed to update appointment status');
            });
        }

        function addNotes(appointmentId) {
            const notes = prompt('Enter notes for this appointment:');
            if (notes !== null) {
                const params = new URLSearchParams();
                params.append('action', 'updateStatus');
                params.append('appointmentId', appointmentId);
                params.append('status', '${apt.status}'); // Keep current status
                params.append('notes', notes);

                fetch('${pageContext.request.contextPath}/app/doctor/schedule', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: params.toString()
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        showAlert('success', data.message);
                        setTimeout(() => location.reload(), 1500);
                    } else {
                        showAlert('error', data.message);
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    showAlert('error', 'Failed to add notes');
                });
            }
        }

        function addNotesToAny() {
            const appointmentId = prompt('Enter the appointment ID to add notes:');
            if (appointmentId !== null && !isNaN(appointmentId)) {
                addNotes(parseInt(appointmentId));
            }
        }

        function viewDetails(appointmentId) {
            alert('Viewing details for appointment ID: ' + appointmentId + '\n\nThis feature can be expanded to show detailed patient history, previous appointments, and medical records.');
        }

        function showAlert(type, message) {
            const alertClass = type === 'success' ? 'alert-success' : 'alert-danger';
            const icon = type === 'success' ? 'fa-check-circle' : 'fa-exclamation-triangle';
            
            const alertDiv = document.createElement('div');
            alertDiv.className = `alert ${alertClass}`;
            alertDiv.innerHTML = `
                <i class="fas ${icon}" style="margin-right: 0.5rem;"></i>
                ${message}
            `;
            
            // Insert at the top of the container
            const container = document.querySelector('.container');
            container.insertBefore(alertDiv, container.firstChild);
            
            // Auto-remove after 5 seconds
            setTimeout(() => {
                if (alertDiv.parentNode) {
                    alertDiv.parentNode.removeChild(alertDiv);
                }
            }, 5000);
        }
    </script>

    <style>
        .patient-info {
            display: flex;
            flex-direction: column;
        }
        
        .patient-details {
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
        }
        
        .patient-details span {
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }
        
        .table-actions {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        
        .status-legend {
            background: #f8f9fa !important;
            border: 1px solid #dee2e6;
        }
        
        .status-legend h6 {
            color: #495057 !important;
        }
        
        .badge {
            font-size: 0.75rem;
            padding: 0.25rem 0.5rem;
        }
        
        .table-container {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        th, td {
            padding: 0.75rem;
            text-align: left;
            border-bottom: 1px solid #dee2e6;
        }
        
        th {
            background-color: #f8f9fa;
            font-weight: 600;
            color: #495057;
        }
        
        tr:hover {
            background-color: #f8f9fa;
        }
        
        .btn-sm {
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
        }
    </style>
</body>
</html>
