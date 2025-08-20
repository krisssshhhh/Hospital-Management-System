<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Doctor Dashboard - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <h1><i class="fas fa-stethoscope" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Doctor Dashboard</h1>
                <p class="text-muted">Welcome back, <strong>${username}</strong>! Here's your patient care overview.</p>
            </div>
            <div class="d-flex" style="gap: 1rem;">
                <span class="badge badge-info">Role: ${role}</span>
                <span class="badge badge-success">Medical Staff</span>
            </div>
        </div>



        <!-- Doctor Statistics -->
        <div class="grid four mb-6">
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-calendar-day"></i>
                </div>
                <div class="number" id="todayAppointments">5</div>
                <div class="label">Today's Appointments</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-clock"></i>
                </div>
                <div class="number" id="pendingAppointments">3</div>
                <div class="label">Pending</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="number" id="completedToday">2</div>
                <div class="label">Completed Today</div>
            </div>
            
            <div class="card dashboard-card">
                <div class="icon">
                    <i class="fas fa-users"></i>
                </div>
                <div class="number" id="totalPatients">25</div>
                <div class="label">Total Patients</div>
            </div>
        </div>

        <!-- Advanced Patient Management -->
        <div class="card">
            <div class="card-header">
                <h3><i class="fas fa-users" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Patient Management</h3>
                <div class="d-flex" style="gap: 1rem;">
                    <select id="statusFilter" class="form-control" style="width: auto;" onchange="filterPatients()">
                        <option value="">All Statuses</option>
                        <option value="pending">Pending</option>
                        <option value="confirmed">Confirmed</option>
                        <option value="in_progress">In Progress</option>
                        <option value="completed">Completed</option>
                        <option value="cancelled">Cancelled</option>
                    </select>
                    <input type="text" id="patientSearch" class="form-control" placeholder="Search patients..." style="width: 200px;" onkeyup="filterPatients()">
                    <button class="btn btn-sm btn-primary" onclick="loadAllPatients()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                </div>
            </div>
            <div class="card-body">
                <div id="patientManagementContent">
                    <div class="text-center" style="padding: 2rem;">
                        <i class="fas fa-users" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                        <h4 style="color: var(--gray-600); margin-bottom: 1rem;">Loading Patients...</h4>
                        <p style="color: var(--gray-500); margin-bottom: 1.5rem;">Please wait while we load your patient data.</p>
                        <button class="btn btn-primary" onclick="loadAllPatients()">
                            <i class="fas fa-sync-alt"></i> Load Patients
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Today's Schedule -->
        <div class="card">
            <div class="card-header">
                <h3><i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Today's Schedule</h3>
                <div class="d-flex align-items-center" style="gap: 1rem;">
                    <span class="badge badge-info">Only your appointments for today</span>
                    <button class="btn btn-sm btn-secondary" onclick="refreshSchedule()">
                        <i class="fas fa-sync-alt"></i> Refresh
                    </button>
                    <button class="btn btn-sm btn-primary" onclick="loadTodaySchedule()">
                        <i class="fas fa-calendar-day"></i> Load Schedule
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
                
                <div id="scheduleContent">
                    <div class="text-center" style="padding: 2rem;">
                        <i class="fas fa-calendar-times" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                        <h4 style="color: var(--gray-600); margin-bottom: 1rem;">Loading Schedule...</h4>
                        <p style="color: var(--gray-500); margin-bottom: 1.5rem;">Please wait while we load your appointments.</p>
                        <div class="d-flex justify-center" style="gap: 1rem;">
                            <button class="btn btn-primary" onclick="loadTodaySchedule()">
                                <i class="fas fa-calendar-day"></i> Load Schedule
                            </button>
                            <button class="btn btn-secondary" onclick="loadDashboardData()">
                                <i class="fas fa-sync-alt"></i> Load All Data
                            </button>
                        </div>
                        <div class="mt-3">
                            <small class="text-muted">If schedule doesn't load, try clicking 'Load Schedule' button above.</small>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Quick Actions -->
        <div class="grid three mt-6">
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-user-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Patient Management</h3>
                </div>
                <div class="card-body">
                    <p>Manage your patient records and medical history</p>
                    <div class="form-actions">
                        <a href="${pageContext.request.contextPath}/app/doctor/patients" class="btn btn-primary">View Patients</a>
                        <a href="#" class="btn btn-secondary">Add Notes</a>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-calendar-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Schedule Management</h3>
                </div>
                <div class="card-body">
                    <p>Manage your appointment schedule and availability</p>
                    <div class="form-actions">
                        <a href="#" class="btn btn-primary" onclick="viewSchedule()">View Schedule</a>
                        <button class="btn btn-secondary" onclick="showAvailabilityForm()">Set Availability</button>
                    </div>
                </div>
                
                <!-- Availability Form Modal -->
                <div id="availabilityModal" class="modal" style="display: none;">
                    <div class="modal-content">
                        <div class="modal-header">
                            <h3>Set Your Availability</h3>
                            <span class="close" onclick="closeAvailabilityModal()">&times;</span>
                        </div>
                        <div class="modal-body">
                            <form id="availabilityForm">
                                <div class="form-group">
                                    <label for="availableDate">Available Date:</label>
                                    <input type="date" id="availableDate" name="availableDate" required min="${LocalDate.now()}">
                                </div>
                                <div class="form-group">
                                    <label for="startTime">Start Time:</label>
                                    <input type="time" id="startTime" name="startTime" required>
                                </div>
                                <div class="form-group">
                                    <label for="endTime">End Time:</label>
                                    <input type="time" id="endTime" name="endTime" required>
                                </div>
                                <div class="form-group">
                                    <label for="maxPatients">Max Patients:</label>
                                    <input type="number" id="maxPatients" name="maxPatients" min="1" max="20" value="10" required>
                                </div>
                                <div class="form-actions">
                                    <button type="submit" class="btn btn-primary">Set Availability</button>
                                    <button type="button" class="btn btn-secondary" onclick="closeAvailabilityModal()">Cancel</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="card">
                <div class="card-header">
                    <h3><i class="fas fa-file-medical" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Medical Records</h3>
                </div>
                <div class="card-body">
                    <p>Access and update patient medical records</p>
                    <div class="form-actions">
                        <a href="#" class="btn btn-primary">View Records</a>
                        <a href="#" class="btn btn-secondary">Update Records</a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recent Patient Activity -->
        <div class="card mt-6">
            <div class="card-header">
                <h3><i class="fas fa-heartbeat" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Recent Patient Activity</h3>
            </div>
            <div class="card-body">
                <div id="recentActivityContent">
                    <div class="text-center" style="padding: 2rem;">
                        <i class="fas fa-heartbeat" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                        <h4 style="color: var(--gray-600); margin-bottom: 1rem;">Loading Recent Activity...</h4>
                        <p style="color: var(--gray-500); margin-bottom: 1.5rem;">Please wait while we load your recent patient activity.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        // Load dashboard data when page loads
        window.onload = function() {
            // Wait a bit for DOM to be fully ready and session to be established
            setTimeout(function() {
                loadDashboardData();
                loadRecentActivity(); // Load recent activity
            }, 100);
            
            // Load patients after a longer delay to ensure session is ready
            setTimeout(function() {
                loadAllPatients(); // Load patients
            }, 500);
            
            // Auto-refresh dashboard every 30 seconds
            setInterval(function() {
                refreshDashboard();
            }, 30000);
        };

        function loadDashboardData() {
            // Load real-time statistics from doctor dashboard
            fetch('${pageContext.request.contextPath}/app/doctor/dashboard?action=getStats', {
                method: 'GET',
                credentials: 'same-origin' // Ensure cookies are sent
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('HTTP error! status: ' + response.status);
                }
                return response.json();
            })
            .then(data => {
                if (data && typeof data === 'object') {
                    if (data.error) {
                        throw new Error(data.error);
                    }
                    
                    // Check if DOM elements exist before updating
                    const todayElement = document.getElementById('todayAppointments');
                    const pendingElement = document.getElementById('pendingAppointments');
                    const completedElement = document.getElementById('completedToday');
                    const totalElement = document.getElementById('totalPatients');
                    
                    if (!todayElement || !pendingElement || !completedElement || !totalElement) {
                        throw new Error('Required DOM elements not found');
                    }
                    
                    todayElement.textContent = data.todayAppointments || '0';
                    pendingElement.textContent = data.pendingAppointments || '0';
                    completedElement.textContent = data.completedToday || '0';
                    totalElement.textContent = data.totalPatients || '0';
                } else {
                    throw new Error('Invalid data format received');
                }
            })
            .catch(error => {
                console.error('Error loading dashboard data:', error);
                showAlert('error', 'Failed to load dashboard data: ' + error.message);
                
                // Fallback to static data if API fails
                document.getElementById('todayAppointments').textContent = '5';
                document.getElementById('pendingAppointments').textContent = '3';
                document.getElementById('completedToday').textContent = '2';
                document.getElementById('totalPatients').textContent = '25';
            });
        }

        function loadTodaySchedule() {
            fetch('${pageContext.request.contextPath}/app/doctor/dashboard?action=getTodaySchedule', {
                method: 'GET'
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('HTTP error! status: ' + response.status);
                }
                return response.json();
            })
            .then(data => {
                updateScheduleTable(data);
            })
            .catch(error => {
                console.error('Error loading schedule:', error);
                showAlert('error', 'Failed to load today\'s schedule: ' + error.message);
                
                // Show empty schedule message
                const scheduleContent = document.getElementById('scheduleContent');
                scheduleContent.innerHTML = `
                    <div class="text-center" style="padding: 2rem;">
                        <i class="fas fa-exclamation-triangle" style="font-size: 3rem; color: var(--warning-color); margin-bottom: 1rem;"></i>
                        <h4 style="color: var(--gray-600); margin-bottom: 1rem;">Schedule Loading Failed</h4>
                        <p style="color: var(--gray-500); margin-bottom: 1.5rem;">Unable to load appointment schedule. Please try again later.</p>
                        <button class="btn btn-primary" onclick="loadTodaySchedule()">
                            <i class="fas fa-sync-alt"></i> Retry
                        </button>
                    </div>
                `;
            });
        }

        function updateScheduleTable(scheduleData) {
            const scheduleContent = document.getElementById('scheduleContent');
            
            if (scheduleData.length === 0) {
                scheduleContent.innerHTML = '<div class="text-center" style="padding: 2rem;">' +
                    '<i class="fas fa-calendar-times" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i>' +
                    '<h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Appointments Today</h4>' +
                    '<p style="color: var(--gray-500); margin-bottom: 1.5rem;">You don\'t have any appointments scheduled for today.</p>' +
                    '</div>';
                return;
            }

            let tableHTML = '<div class="table-container">' +
                '<div class="alert alert-success mb-3" style="background: #d4edda; color: #155724; border: 1px solid #c3e6cb; padding: 0.75rem; border-radius: 0.25rem;">' +
                '<i class="fas fa-check-circle"></i> <strong>Schedule Loaded Successfully!</strong> Found ' + scheduleData.length + ' appointment(s) for today.' +
                '</div>' +
                '<table>' +
                '<thead>' +
                '<tr>' +
                '<th>Time</th>' +
                '<th>Patient</th>' +
                '<th>Status</th>' +
                '<th>Reason</th>' +
                '<th>Actions</th>' +
                '</tr>' +
                '</thead>' +
                '<tbody>';

            scheduleData.forEach(appointment => {
                const statusBadge = getStatusBadge(appointment.status);
                const actionButtons = getActionButtons(appointment);
                
                tableHTML += '<tr data-appointment-id="' + appointment.id + '">' +
                    '<td><strong>' + appointment.time + '</strong></td>' +
                    '<td><strong>' + appointment.patientName + '</strong></td>' +
                    '<td>' + statusBadge + '</td>' +
                    '<td>' + (appointment.reason || '<span class="text-muted">No reason specified</span>') + '</td>' +
                    '<td>' + actionButtons + '</td>' +
                    '</tr>';
            });

            tableHTML += '</tbody></table></div>';

            scheduleContent.innerHTML = tableHTML;
        }

        function getStatusBadge(status) {
            const badgeClasses = {
                'pending': 'badge-warning',
                'confirmed': 'badge-success',
                'in_progress': 'badge-primary',
                'completed': 'badge-info',
                'cancelled': 'badge-danger'
            };
            
            const badgeClass = badgeClasses[status] || 'badge-secondary';
            return '<span class="badge ' + badgeClass + '">' + status + '</span>';
        }

        function getActionButtons(appointment) {
            let buttons = '';
            
            switch(appointment.status) {
                case 'pending':
                    // For pending appointments: Confirm or Cancel (not Start)
                    buttons = `
                        <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${appointment.id}, 'confirmed')" title="Confirm Appointment">
                            <i class="fas fa-check"></i> Confirm
                        </button>
                        <button class="btn btn-sm btn-danger" onclick="updateAppointmentStatus(${appointment.id}, 'cancelled')" title="Cancel Appointment">
                            <i class="fas fa-times"></i> Cancel
                        </button>
                    `;
                    break;
                case 'confirmed':
                    // For confirmed appointments: Start Treatment or Add Notes
                    buttons = `
                        <button class="btn btn-sm btn-primary" onclick="updateAppointmentStatus(${appointment.id}, 'in_progress')" title="Start Treatment">
                            <i class="fas fa-play"></i> Start
                        </button>
                        <button class="btn btn-sm btn-info" onclick="addNotes(${appointment.id})" title="Add Notes">
                            <i class="fas fa-edit"></i> Notes
                        </button>
                    `;
                    break;
                case 'in_progress':
                    // For in-progress appointments: Complete or Add Notes
                    buttons = `
                        <button class="btn btn-sm btn-success" onclick="updateAppointmentStatus(${appointment.id}, 'completed')" title="Complete Treatment">
                            <i class="fas fa-check-double"></i> Complete
                        </button>
                        <button class="btn btn-sm btn-info" onclick="addNotes(${appointment.id})" title="Add Notes">
                            <i class="fas fa-edit"></i> Notes
                        </button>
                    `;
                    break;
                case 'completed':
                    // For completed appointments: Add Notes or View Details
                    buttons = `
                        <button class="btn btn-sm btn-info" onclick="addNotes(${appointment.id})" title="Add Notes">
                            <i class="fas fa-edit"></i> Notes
                        </button>
                        <button class="btn btn-sm btn-secondary" onclick="viewDetails(${appointment.id})" title="View Details">
                            <i class="fas fa-eye"></i> Details
                        </button>
                    `;
                    break;
                case 'cancelled':
                    // For cancelled appointments: View Details only
                    buttons = `
                        <button class="btn btn-sm btn-secondary" onclick="viewDetails(${appointment.id})" title="View Details">
                            <i class="fas fa-eye"></i> Details
                        </button>
                    `;
                    break;
                default:
                    // For unknown status: View Details only
                    buttons = `
                        <button class="btn btn-sm btn-secondary" onclick="viewDetails(${appointment.id})" title="View Details">
                            <i class="fas fa-eye"></i> Details
                        </button>
                    `;
            }
            
            return `<div class="table-actions">${buttons}</div>`;
        }

        function updateAppointmentStatus(appointmentId, newStatus) {
            if (!confirm('Are you sure you want to mark this appointment as ' + newStatus + '?')) {
                return;
            }

            const params = new URLSearchParams();
            params.append('action', 'updateAppointmentStatus');
            params.append('appointmentId', appointmentId);
            params.append('status', newStatus);

            fetch('${pageContext.request.contextPath}/app/dashboard', {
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
                    loadDashboardData(); // Refresh the entire dashboard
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
                params.append('action', 'updateAppointmentStatus');
                params.append('appointmentId', appointmentId);
                params.append('status', 'in_progress'); // Keep current status
                params.append('notes', notes);

                fetch('${pageContext.request.contextPath}/app/dashboard', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: params.toString()
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        showAlert('success', 'Notes added successfully!');
                        loadTodaySchedule(); // Refresh schedule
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

        function viewDetails(appointmentId) {
            alert('Viewing details for appointment ' + appointmentId + '. This would show detailed appointment information.');
        }

        function refreshSchedule() {
            loadTodaySchedule();
        }

        function refreshDashboard() {
            loadDashboardData();
        }

        // Patient Management Functions
        function loadAllPatients() {
            // Show loading state
            const content = document.getElementById('patientManagementContent');
            content.innerHTML = '<div class="text-center" style="padding: 2rem;"><i class="fas fa-spinner fa-spin" style="font-size: 3rem; color: var(--primary-color); margin-bottom: 1rem;"></i><h4 style="color: var(--gray-600); margin-bottom: 1rem;">Loading Patients...</h4><p style="color: var(--gray-500); margin-bottom: 1.5rem;">Please wait while we fetch your patient data.</p></div>';
            
            // Use the dashboard patients endpoint to get doctor-specific patients
            fetch('${pageContext.request.contextPath}/app/doctor/dashboard?action=getDashboardPatients', {
                method: 'GET',
                credentials: 'same-origin' // Ensure cookies are sent
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('HTTP error! status: ' + response.status);
                }
                return response.json();
            })
            .then(data => {
                if (data.error) {
                    console.error('Server error:', data.error);
                    showAlert('error', data.error);
                    updatePatientTable([]);
                    return;
                }
                console.log('Patients loaded successfully:', data);
                updatePatientTable(data);
            })
            .catch(error => {
                console.error('Error loading patients:', error);
                showAlert('error', 'Failed to load patients: ' + error.message);
                updatePatientTable([]);
            });
        }

        function updatePatientTable(patients) {
            const content = document.getElementById('patientManagementContent');
            
            if (patients.length === 0) {
                content.innerHTML = '<div class="text-center" style="padding: 2rem;"><i class="fas fa-users" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i><h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Patients Found</h4><p style="color: var(--gray-500); margin-bottom: 1.5rem;">No patients match your current filters.</p><button class="btn btn-primary" onclick="loadAllPatients()"><i class="fas fa-sync-alt"></i> Refresh</button></div>';
                return;
            }

            let tableHTML = '<div class="table-container"><table><thead><tr><th>Patient Name</th><th>Contact</th><th>Next Appointment</th><th>Status</th><th>Actions</th></tr></thead><tbody>';

            patients.forEach(patient => {
                const statusBadge = getStatusBadge(patient.status);
                const actionButtons = getPatientActionButtons(patient);
                
                tableHTML += '<tr data-patient-id="' + patient.id + '">' +
                    '<td><strong>' + patient.name + '</strong></td>' +
                    '<td>' + (patient.contact || 'N/A') + '</td>' +
                    '<td>' + (patient.nextAppointment || 'No upcoming') + '</td>' +
                    '<td>' + statusBadge + '</td>' +
                    '<td>' + actionButtons + '</td>' +
                    '</tr>';
            });

            tableHTML += '</tbody></table></div>';
            content.innerHTML = tableHTML;
        }

        function getStatusBadge(status) {
            switch(status) {
                case 'pending': return '<span class="badge badge-warning">Pending</span>';
                case 'confirmed': return '<span class="badge badge-info">Confirmed</span>';
                case 'in_progress': return '<span class="badge badge-primary">In Progress</span>';
                case 'completed': return '<span class="badge badge-success">Completed</span>';
                case 'cancelled': return '<span class="badge badge-danger">Cancelled</span>';
                default: return '<span class="badge badge-secondary">' + status + '</span>';
            }
        }

        function getPatientActionButtons(patient) {
            let buttons = '';
            
            switch(patient.status) {
                case 'pending':
                    buttons = '<button class="btn btn-sm btn-success" onclick="updatePatientStatus(' + patient.id + ', \'confirmed\')" title="Approve"><i class="fas fa-check"></i></button> ' +
                             '<button class="btn btn-sm btn-danger" onclick="updatePatientStatus(' + patient.id + ', \'cancelled\')" title="Cancel"><i class="fas fa-times"></i></button>';
                    break;
                case 'confirmed':
                    buttons = '<button class="btn btn-sm btn-primary" onclick="updatePatientStatus(' + patient.id + ', \'in_progress\')" title="Start"><i class="fas fa-play"></i></button> ' +
                             '<button class="btn btn-sm btn-info" onclick="addPatientNotes(' + patient.id + ')" title="Add Notes"><i class="fas fa-edit"></i></button>';
                    break;
                case 'in_progress':
                    buttons = '<button class="btn btn-sm btn-success" onclick="updatePatientStatus(' + patient.id + ', \'completed\')" title="Complete"><i class="fas fa-check-double"></i></button> ' +
                             '<button class="btn btn-sm btn-info" onclick="addPatientNotes(' + patient.id + ')" title="Add Notes"><i class="fas fa-edit"></i></button>';
                    break;
                case 'completed':
                    buttons = '<button class="btn btn-sm btn-info" onclick="addPatientNotes(' + patient.id + ')" title="Add Notes"><i class="fas fa-edit"></i></button> ' +
                             '<button class="btn btn-sm btn-secondary" onclick="viewPatientDetails(' + patient.id + ')" title="View Details"><i class="fas fa-eye"></i></button>';
                    break;
                default:
                    buttons = '<button class="btn btn-sm btn-secondary" onclick="viewPatientDetails(' + patient.id + ')" title="View Details"><i class="fas fa-eye"></i></button>';
            }
            
            return buttons;
        }

        function updatePatientStatus(patientId, newStatus) {
            if (!confirm('Are you sure you want to update this patient\'s appointment status to ' + newStatus + '?')) {
                return;
            }

            // We need to find the appointment ID for this patient
            // For now, let's show an alert that this needs to be implemented properly
            alert('This feature needs to be implemented to find the correct appointment ID for the patient. Please use the My Patients page to manage appointments.');
            return;

            const params = new URLSearchParams();
            params.append('action', 'updateStatus');
            params.append('appointmentId', patientId);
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
                    showAlert('success', 'Patient status updated successfully!');
                    loadAllPatients(); // Refresh patient list
                    loadDashboardData(); // Refresh dashboard stats
                } else {
                    showAlert('error', data.message || 'Failed to update patient status');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showAlert('error', 'Failed to update patient status');
            });
        }

        function addPatientNotes(patientId) {
            const notes = prompt('Enter notes for this patient:');
            if (notes !== null) {
                const params = new URLSearchParams();
                params.append('action', 'addPatientNotes');
                params.append('patientId', patientId);
                params.append('notes', notes);

                fetch('${pageContext.request.contextPath}/app/dashboard', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded',
                    },
                    body: params.toString()
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        showAlert('success', 'Notes added successfully!');
                        loadAllPatients(); // Refresh patient list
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

        function viewPatientDetails(patientId) {
            // Redirect to the doctor patients page to view patient details
            window.location.href = '${pageContext.request.contextPath}/app/doctor/patients?action=view&id=' + patientId;
        }

        function filterPatients() {
            const statusFilter = document.getElementById('statusFilter').value;
            const searchTerm = document.getElementById('patientSearch').value.toLowerCase();
            
            // For now, load all patients and filter client-side
            // In a production system, you'd want server-side filtering
            loadAllPatients();
            
            // Apply filters to the loaded data after a short delay
            setTimeout(() => {
                const patientRows = document.querySelectorAll('#patientManagementContent table tbody tr');
                patientRows.forEach(row => {
                    const statusCell = row.querySelector('td:nth-child(4)');
                    const nameCell = row.querySelector('td:nth-child(1)');
                    const contactCell = row.querySelector('td:nth-child(2)');
                    
                    if (statusCell && nameCell && contactCell) {
                        const status = statusCell.textContent.toLowerCase();
                        const name = nameCell.textContent.toLowerCase();
                        const contact = contactCell.textContent.toLowerCase();
                        
                        const matchesStatus = !statusFilter || status.includes(statusFilter.toLowerCase());
                        const matchesSearch = !searchTerm || name.includes(searchTerm) || contact.includes(searchTerm);
                        
                        row.style.display = (matchesStatus && matchesSearch) ? '' : 'none';
                    }
                });
            }, 500);
        }

        function showAlert(type, message) {
            const alertDiv = document.createElement('div');
            alertDiv.className = 'alert alert-' + (type === 'success' ? 'success' : 'danger');
            const iconName = (type === 'success') ? 'check-circle' : 'exclamation-triangle';
            alertDiv.innerHTML = '<i class="fas fa-' + iconName + '" style="margin-right: 0.5rem;"></i>' + message;
            
            const container = document.querySelector('.container');
            container.insertBefore(alertDiv, container.firstChild);
            
            // Auto-remove after 5 seconds
            setTimeout(function() {
                alertDiv.remove();
            }, 5000);
        }
        
        // Recent Activity Functions
        function loadDashboardData() {
            fetch('${pageContext.request.contextPath}/app/doctor/dashboard?action=getStats', {
                method: 'GET'
            })
            .then(response => response.json())
            .then(data => {
                if (data.error) {
                    showAlert('error', data.error);
                    return;
                }
                // Update dashboard statistics
                document.getElementById('todayAppointments').textContent = data.todayAppointments || 0;
                document.getElementById('pendingAppointments').textContent = data.pendingAppointments || 0;
                document.getElementById('completedToday').textContent = data.completedToday || 0;
                document.getElementById('totalPatients').textContent = data.totalPatients || 0;
            })
            .catch(error => {
                console.error('Error loading dashboard data:', error);
                showAlert('error', 'Failed to load dashboard data');
            });
        }

        function loadRecentActivity() {
            fetch('${pageContext.request.contextPath}/app/doctor/dashboard?action=getRecentActivity', {
                method: 'GET'
            })
            .then(response => response.json())
            .then(data => {
                if (data.error) {
                    showAlert('error', data.error);
                    return;
                }
                updateRecentActivity(data);
            })
            .catch(error => {
                console.error('Error loading recent activity:', error);
                showAlert('error', 'Failed to load recent activity');
            });
        }
        
        function updateRecentActivity(activities) {
            const content = document.getElementById('recentActivityContent');
            
            if (activities.length === 0) {
                content.innerHTML = '<div class="text-center" style="padding: 2rem;"><i class="fas fa-heartbeat" style="font-size: 3rem; color: var(--gray-400); margin-bottom: 1rem;"></i><h4 style="color: var(--gray-600); margin-bottom: 1rem;">No Recent Activity</h4><p style="color: var(--gray-500); margin-bottom: 1.5rem;">No recent patient activity to display.</p></div>';
                return;
            }
            
            let html = '';
            activities.forEach(activity => {
                const alertClass = getActivityAlertClass(activity.status);
                const iconClass = getActivityIconClass(activity.status);
                
                html += '<div class="alert ' + alertClass + ' mb-3">' +
                    '<i class="fas ' + iconClass + '" style="margin-right: 0.5rem;"></i>' +
                    '<strong>' + activity.patientName + '</strong> - ' + activity.description +
                    '</div>';
            });
            
            content.innerHTML = html;
        }
        
        function getActivityAlertClass(status) {
            switch(status) {
                case 'completed': return 'alert-success';
                case 'in_progress': return 'alert-warning';
                case 'confirmed': return 'alert-info';
                case 'pending': return 'alert-warning';
                default: return 'alert-info';
            }
        }
        
        function getActivityIconClass(status) {
            switch(status) {
                case 'completed': return 'fa-check-circle';
                case 'in_progress': return 'fa-exclamation-triangle';
                case 'confirmed': return 'fa-info-circle';
                case 'pending': return 'fa-clock';
                default: return 'fa-info-circle';
            }
        }
        
        // Availability Management Functions
        function showAvailabilityForm() {
            document.getElementById('availabilityModal').style.display = 'block';
            // Set default date to tomorrow
            const tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            document.getElementById('availableDate').value = tomorrow.toISOString().split('T')[0];
        }
        
        function closeAvailabilityModal() {
            document.getElementById('availabilityModal').style.display = 'none';
        }
        
        function viewSchedule() {
            // Redirect to doctor schedule page
            window.location.href = '${pageContext.request.contextPath}/app/doctor/schedule';
        }
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('availabilityModal');
            if (event.target === modal) {
                modal.close();
            }
        }
    </script>

    <style>
        .dashboard-card {
            text-align: center;
            padding: 1.5rem;
        }

        .dashboard-card .icon {
            font-size: 2rem;
            color: var(--primary-color);
            margin-bottom: 1rem;
        }

        .dashboard-card .number {
            font-size: 2.5rem;
            font-weight: bold;
            color: var(--primary-color);
            margin-bottom: 0.5rem;
        }

        .dashboard-card .label {
            color: var(--gray-600);
        }
        
        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }
        
        .modal-content {
            background-color: #fefefe;
            margin: 5% auto;
            padding: 0;
            border: 1px solid #888;
            width: 90%;
            max-width: 500px;
            border-radius: 8px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        
        .modal-header {
            padding: 1rem 1.5rem;
            border-bottom: 1px solid #e9ecef;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-header h3 {
            margin: 0;
            color: var(--primary-color);
        }
        
        .close {
            color: #aaa;
            font-size: 28px;
            font-weight: bold;
            cursor: pointer;
        }
        
        .close:hover,
        .close:focus {
            color: #000;
        }
        
        .modal-body {
            padding: 1.5rem;
        }
        
        .form-group {
            margin-bottom: 1rem;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 500;
            color: var(--gray-700);
        }
        
        .form-group input {
            width: 100%;
            padding: 0.5rem;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 1rem;
        }
        
        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 1.5rem;
        }
    </style>
    </style>
</body>
</html>
