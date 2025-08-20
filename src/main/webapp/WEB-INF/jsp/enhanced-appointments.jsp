<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
  <title>Enhanced Appointments - HMS</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
<jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>
<div class="container">
  <div class="card-header">
    <div>
      <h1><i class="fas fa-calendar-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Enhanced Appointments Management</h1>
      <p class="text-muted">Manage all appointments with full patient and doctor information.</p>
    </div>
    <div class="d-flex" style="gap: 1rem;">
      <span class="badge badge-info">Role: ${role}</span>
      <span class="badge badge-success">User: ${username}</span>
    </div>
  </div>

  <!-- Message Display -->
  <c:if test="${not empty success}">
    <div class="alert alert-success alert-dismissible fade show" role="alert">
      <i class="fas fa-check-circle"></i> ${success}
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>
  
  <c:if test="${not empty error}">
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
      <i class="fas fa-exclamation-triangle"></i> ${error}
      <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </div>
  </c:if>

  <!-- Add New Appointment Form -->
  <div class="card mb-4">
    <div class="card-header">
      <h3><i class="fas fa-plus-circle" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Schedule New Appointment</h3>
      <p class="text-muted">Create new appointments for patients with full details</p>
    </div>
    <div class="card-body">
      <form method="post" class="grid three">
        <div class="form-group">
          <label for="patientId">Patient *</label>
          <select name="patientId" id="patientId" required class="form-control">
            <option value="">Select Patient</option>
            <c:forEach var="p" items="${patients}">
              <option value="${p.id}">${p.name} (ID: ${p.id}) - ${p.contact}</option>
            </c:forEach>
          </select>
        </div>
        
        <div class="form-group">
          <label for="doctorId">Doctor *</label>
          <select name="doctorId" id="doctorId" required class="form-control">
            <option value="">Select Doctor</option>
            <c:forEach var="d" items="${doctors}">
              <option value="${d.id}">${d.name} - ${d.specialization}</option>
            </c:forEach>
          </select>
        </div>
        
        <div class="form-group">
          <label for="appointmentDate">Date *</label>
          <input type="date" name="appointmentDate" id="appointmentDate" required class="form-control" />
        </div>
        
        <div class="form-group">
          <label for="appointmentTime">Time *</label>
          <input type="time" name="appointmentTime" id="appointmentTime" required class="form-control" />
        </div>
        
        <div class="form-group">
          <label for="reason">Reason</label>
          <input type="text" name="reason" id="reason" placeholder="Appointment reason" class="form-control" />
        </div>
        
        <!-- Priority field temporarily hidden until database migration
        <div class="form-group">
          <label for="priority">Priority</label>
          <select name="priority" id="priority" class="form-control">
            <option value="normal">Normal</option>
            <option value="urgent">Urgent</option>
            <option value="emergency">Emergency</option>
          </select>
        </div>
        -->
        
        <div class="form-actions" style="grid-column: 1 / -1;">
          <button type="submit" name="action" value="add" class="btn btn-primary">
            <i class="fas fa-plus"></i> Schedule Appointment
          </button>
          <button type="button" class="btn btn-warning" onclick="clearForm()">
            <i class="fas fa-eraser"></i> Clear Form
          </button>
        </div>
      </form>
    </div>
  </div>

  <!-- Emergency Actions Panel -->
  <div class="card mb-4 emergency-panel">
    <div class="card-header emergency-header">
      <h3><i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem; color: #dc3545;"></i>Emergency Actions</h3>
      <p class="text-muted">Quick actions for urgent situations</p>
    </div>
    <div class="card-body">
      <div class="grid three">
        <div class="emergency-action">
          <h4><i class="fas fa-user-plus" style="color: #dc3545;"></i> Quick Patient</h4>
          <p>Add new patient in emergency</p>
          <a href="${pageContext.request.contextPath}/app/patients" class="btn btn-danger btn-sm">
            <i class="fas fa-plus"></i> Add Patient
          </a>
        </div>
        
        <div class="emergency-action">
          <h4><i class="fas fa-calendar-times" style="color: #dc3545;"></i> Cancel Urgent</h4>
          <p>Cancel appointments immediately</p>
          <button class="btn btn-danger btn-sm" onclick="showEmergencyCancel()">
            <i class="fas fa-times"></i> Emergency Cancel
          </button>
        </div>
        
        <div class="emergency-action">
          <h4><i class="fas fa-clock" style="color: #dc3545;"></i> Reschedule All</h4>
          <p>Bulk reschedule appointments</p>
          <button class="btn btn-warning btn-sm" onclick="showBulkReschedule()">
            <i class="fas fa-calendar-plus"></i> Bulk Reschedule
          </button>
        </div>
      </div>
    </div>
  </div>

  <!-- Appointments List -->
  <div class="card">
    <div class="card-header">
      <h3><i class="fas fa-list" style="margin-right: 0.7rem; color: var(--primary-color);"></i>All Appointments</h3>
      <div class="d-flex align-items-center" style="gap: 1rem;">
        <span class="badge badge-primary">Total: ${appointments.size()} appointments</span>
        <span class="badge badge-warning">Pending: ${appointments.stream().filter(a -> 'pending'.equals(a.status)).count()}</span>
        <span class="badge badge-success">Confirmed: ${appointments.stream().filter(a -> 'confirmed'.equals(a.status)).count()}</span>
      </div>
    </div>
    <div class="card-body">
      <div class="table-container">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Patient Name</th>
              <th>Doctor Name</th>
              <th>Date & Time</th>
              <!-- <th>Priority</th> --> <!-- Temporarily hidden until database migration -->
              <th>Status</th>
              <th>Reason</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="a" items="${appointments}">
              <tr class="appointment-row">
                <td><strong>${a.id}</strong></td>
                <td>
                  <div class="patient-info">
                    <strong style="color: var(--primary-color);">${a.patientName}</strong>
                    <small class="text-muted">ID: ${a.patientId}</small>
                  </div>
                </td>
                <td>
                  <div class="doctor-info">
                    <strong style="color: var(--secondary-color);">${a.doctorName}</strong>
                    <small class="text-muted">ID: ${a.doctorId}</small>
                  </div>
                </td>
                <td>
                  <div class="datetime-info">
                    <div><strong>${a.appointmentDate}</strong></div>
                    <small class="text-muted">${a.appointmentTime}</small>
                  </div>
                </td>
                <!-- Priority column temporarily hidden
                <td>
                  <c:choose>
                    <c:when test="${a.priority == 'emergency'}">
                      <span class="badge badge-danger"><i class="fas fa-exclamation-triangle"></i> Emergency</span>
                    </c:when>
                    <c:when test="${a.priority == 'urgent'}">
                      <span class="badge badge-warning"><i class="fas fa-clock"></i> Urgent</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-secondary">Normal</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                -->
                <td>
                  <c:choose>
                    <c:when test="${a.status == 'pending'}">
                      <span class="badge badge-warning">Pending</span>
                    </c:when>
                    <c:when test="${a.status == 'confirmed'}">
                      <span class="badge badge-info">Confirmed</span>
                    </c:when>
                    <c:when test="${a.status == 'completed'}">
                      <span class="badge badge-success">Completed</span>
                    </c:when>
                    <c:when test="${a.status == 'cancelled'}">
                      <span class="badge badge-danger">Cancelled</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-secondary">${a.status}</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${empty a.reason}">
                      <span class="text-muted">No reason specified</span>
                    </c:when>
                    <c:otherwise>
                      ${a.reason}
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <div class="table-actions">
                    <c:choose>
                      <c:when test="${a.status == 'pending'}">
                        <a href="${pageContext.request.contextPath}/app/admin/appointments?action=status&id=${a.id}&value=confirmed" 
                           class="btn btn-sm btn-info" title="Confirm Appointment">
                          <i class="fas fa-check"></i> Confirm
                        </a>
                      </c:when>
                      <c:when test="${a.status == 'confirmed'}">
                        <a href="${pageContext.request.contextPath}/app/admin/appointments?action=status&id=${a.id}&value=completed" 
                           class="btn btn-sm btn-success" title="Mark as Completed">
                          <i class="fas fa-check-double"></i> Complete
                        </a>
                      </c:when>
                    </c:choose>
                    
                    <c:if test="${a.status != 'cancelled' && a.status != 'completed'}">
                      <a href="${pageContext.request.contextPath}/app/admin/appointments?action=reschedule&id=${a.id}" 
                         class="btn btn-sm btn-warning" title="Reschedule Appointment">
                        <i class="fas fa-calendar-plus"></i> Reschedule
                      </a>
                      
                      <a href="${pageContext.request.contextPath}/app/admin/appointments?action=status&id=${a.id}&value=cancelled" 
                         class="btn btn-sm btn-danger" title="Cancel Appointment"
                         onclick="return confirm('Are you sure you want to cancel this appointment?')">
                        <i class="fas fa-times"></i> Cancel
                      </a>
                    </c:if>
                    
                    <button class="btn btn-sm btn-secondary" onclick="deleteAppointment(${a.id})" title="Delete Appointment">
                      <i class="fas fa-trash"></i> Delete
                    </button>
                    
                    <button class="btn btn-sm btn-outline-info" onclick="viewAppointmentDetails(${a.id})" title="View Details">
                      <i class="fas fa-eye"></i> Details
                    </button>
                  </div>
                </td>
              </tr>
            </c:forEach>
            
            <c:if test="${empty appointments}">
              <tr>
                <td colspan="7" class="text-center text-muted">No appointments found</td>
              </tr>
            </c:if>
          </tbody>
        </table>
      </div>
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
          <a href="${pageContext.request.contextPath}/app/admin/dashboard" class="btn btn-primary">Go to Dashboard</a>
        </div>
      </div>
    </div>
    
    <div class="card">
      <div class="card-header">
        <h3><i class="fas fa-users" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Manage Patients</h3>
      </div>
      <div class="card-body">
        <p>Add, edit, and view patient information</p>
        <div class="form-actions">
          <a href="${pageContext.request.contextPath}/app/patients" class="btn btn-primary">Manage Patients</a>
        </div>
      </div>
    </div>
    
    <div class="card">
      <div class="card-header">
        <h3><i class="fas fa-user-md" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Manage Doctors</h3>
      </div>
      <div class="card-body">
        <p>Manage doctor profiles and schedules</p>
        <div class="form-actions">
          <a href="${pageContext.request.contextPath}/app/doctors" class="btn btn-primary">Manage Doctors</a>
        </div>
      </div>
    </div>
  </div>
</div>

<jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

<script>
function deleteAppointment(appointmentId) {
    if (confirm('Are you sure you want to delete this appointment?\n\nThis action cannot be undone.')) {
        window.location.href = '${pageContext.request.contextPath}/app/admin/appointments?action=delete&id=' + appointmentId;
    }
}

function clearForm() {
    document.getElementById('patientId').value = '';
    document.getElementById('doctorId').value = '';
    document.getElementById('appointmentDate').value = '';
    document.getElementById('appointmentTime').value = '';
    document.getElementById('reason').value = '';
    document.getElementById('priority').value = 'normal';
}

function showEmergencyCancel() {
    alert('Emergency Cancel Feature:\n\nThis will allow you to cancel multiple appointments quickly in emergency situations.\n\nPlease use the individual cancel buttons for now, or contact system administrator for bulk operations.');
}

function showBulkReschedule() {
    alert('Bulk Reschedule Feature:\n\nThis will allow you to reschedule multiple appointments at once.\n\nPlease use the individual reschedule buttons for now, or contact system administrator for bulk operations.');
}

function viewAppointmentDetails(appointmentId) {
    // For now, show a simple alert. This can be enhanced with a modal later
    alert('Appointment Details Feature:\n\nThis will show detailed information about appointment ID: ' + appointmentId + '\n\nFeature coming soon with full patient and doctor details.');
}

// Set default date to today
document.getElementById('appointmentDate').value = new Date().toISOString().split('T')[0];

// Set default time to current time + 1 hour
const now = new Date();
now.setHours(now.getHours() + 1);
document.getElementById('appointmentTime').value = now.toTimeString().slice(0, 5);

// Add form validation
document.addEventListener('DOMContentLoaded', function() {
    const form = document.querySelector('form');
    form.addEventListener('submit', function(e) {
        const patientId = document.getElementById('patientId').value;
        const doctorId = document.getElementById('doctorId').value;
        const date = document.getElementById('appointmentDate').value;
        const time = document.getElementById('appointmentTime').value;
        
        if (!patientId || !doctorId || !date || !time) {
            e.preventDefault();
            alert('Please fill in all required fields (Patient, Doctor, Date, and Time)');
            return false;
        }
        
        // Check if date is in the past
        const selectedDate = new Date(date + 'T' + time);
        const currentDate = new Date();
        
        if (selectedDate < currentDate) {
            e.preventDefault();
            alert('Cannot schedule appointments in the past. Please select a future date and time.');
            return false;
        }
    });
});
</script>

<style>
.patient-info, .doctor-info, .datetime-info {
    display: flex;
    flex-direction: column;
}

.table-actions {
    display: flex;
    gap: 0.5rem;
    flex-wrap: wrap;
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

.appointment-row.emergency-row {
    background-color: #fff5f5;
    border-left: 4px solid #dc3545;
}

.appointment-row.emergency-row:hover {
    background-color: #ffe6e6;
}

.btn-sm {
    padding: 0.25rem 0.5rem;
    font-size: 0.875rem;
}

.badge {
    font-size: 0.75rem;
    padding: 0.25rem 0.5rem;
}

.grid.three {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
    gap: 1.5rem;
}

.form-group {
    display: flex;
    flex-direction: column;
}

.form-group label {
    margin-bottom: 0.5rem;
    font-weight: 500;
    color: var(--gray-700);
}

.form-control {
    padding: 0.75rem;
    border: 1px solid #dee2e6;
    border-radius: 0.25rem;
    font-size: 1rem;
}

.form-control:focus {
    outline: none;
    border-color: var(--primary-color);
    box-shadow: 0 0 0 0.2rem rgba(0, 123, 255, 0.25);
}

/* Emergency Panel Styling */
.emergency-panel {
    border: 2px solid #dc3545;
    background: linear-gradient(135deg, #fff5f5 0%, #ffe6e6 100%);
}

.emergency-header {
    background: linear-gradient(135deg, #dc3545 0%, #c82333 100%);
    color: white;
}

.emergency-header h3 {
    color: white;
    margin: 0;
}

.emergency-header p {
    color: rgba(255, 255, 255, 0.8);
    margin: 0.5rem 0 0 0;
}

.emergency-action {
    text-align: center;
    padding: 1rem;
    background: white;
    border-radius: 0.5rem;
    box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
    transition: transform 0.2s ease;
}

.emergency-action:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
}

.emergency-action h4 {
    color: #dc3545;
    margin-bottom: 0.5rem;
    font-size: 1.1rem;
}

.emergency-action p {
    color: #6c757d;
    margin-bottom: 1rem;
    font-size: 0.9rem;
}

/* Enhanced Button Styling */
.btn-outline-info {
    color: #17a2b8;
    border-color: #17a2b8;
    background-color: transparent;
}

.btn-outline-info:hover {
    color: white;
    background-color: #17a2b8;
    border-color: #17a2b8;
}

/* Priority Badge Enhancements */
.badge-danger {
    background-color: #dc3545;
    color: white;
    animation: pulse 2s infinite;
}

.badge-warning {
    background-color: #ffc107;
    color: #212529;
}

.badge-secondary {
    background-color: #6c757d;
    color: white;
}

@keyframes pulse {
    0% { opacity: 1; }
    50% { opacity: 0.7; }
    100% { opacity: 1; }
}

/* Form Enhancements */
.form-actions {
    display: flex;
    gap: 1rem;
    justify-content: center;
    margin-top: 1rem;
}

/* Responsive Design */
@media (max-width: 768px) {
    .grid.three {
        grid-template-columns: 1fr;
    }
    
    .table-actions {
        flex-direction: column;
        gap: 0.25rem;
    }
    
    .btn-sm {
        width: 100%;
        text-align: center;
    }
}
</style>
</body>
</html>
