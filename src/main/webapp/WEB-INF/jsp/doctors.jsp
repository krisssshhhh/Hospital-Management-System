<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
  <title>Doctors - HMS</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
<jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>
<div class="container">
  <!-- Message Display Section -->
  <c:if test="${not empty sessionScope.successMessage and sessionScope.successPage == 'doctors'}">
    <div class="alert alert-${sessionScope.successType} alert-dismissible fade show" role="alert">
      <i class="fas fa-check-circle"></i> ${sessionScope.successMessage}
      <button type="button" class="btn-close" onclick="closeAlert(this)" aria-label="Close">
        <i class="fas fa-times"></i>
      </button>
    </div>
    <c:remove var="successMessage" scope="session"/>
    <c:remove var="successType" scope="session"/>
    <c:remove var="successPage" scope="session"/>
  </c:if>
  
  <c:if test="${not empty sessionScope.errorMessage and sessionScope.errorPage == 'doctors'}">
    <div class="alert alert-${sessionScope.errorType} alert-dismissible fade show" role="alert">
      <i class="fas fa-exclamation-triangle"></i> ${sessionScope.errorMessage}
      <button type="button" class="btn-close" onclick="closeAlert(this)" aria-label="Close">
        <i class="fas fa-times"></i>
      </button>
    </div>
    <c:remove var="errorMessage" scope="session"/>
    <c:remove var="errorPage" scope="session"/>
  </c:if>

  <div class="card-header">
    <div>
      <h1><i class="fas fa-user-md" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Doctors Directory</h1>
      <p class="text-muted">View all registered doctors in the hospital system.</p>
    </div>
    <div class="d-flex" style="gap: 1rem;">
      <span class="badge badge-info">Role: ${userRole}</span>
      <span class="badge badge-success">User: ${username}</span>
    </div>
  </div>

  <!-- Admin Only: Add Doctor Form -->
  <c:if test="${userRole == 'admin'}">
    <div class="card mb-4">
      <div class="card-header">
        <h3><i class="fas fa-plus-circle" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Add New Doctor</h3>
        <p class="text-muted">Only administrators can add new doctors to the system.</p>
      </div>
      <div class="card-body">
        <form method="post" class="grid three">
          <div class="form-group">
            <label for="name">Doctor Name *</label>
            <input type="text" id="name" name="name" placeholder="e.g., Dr. John Smith" required class="form-control" />
          </div>
          <div class="form-group">
            <label for="specialization">Specialization</label>
            <input type="text" id="specialization" name="specialization" placeholder="e.g., Cardiology, Neurology" class="form-control" />
          </div>
          <div class="form-group">
            <label for="contact">Contact Number</label>
            <input type="text" id="contact" name="contact" placeholder="e.g., +91 98765 43210" class="form-control" />
          </div>
          <div class="form-actions" style="grid-column: 1 / -1;">
            <button type="submit" class="btn btn-primary">
              <i class="fas fa-plus"></i> Add Doctor
            </button>
          </div>
        </form>
      </div>
    </div>
  </c:if>

  <!-- Role-based Information -->
  <c:choose>
    <c:when test="${userRole == 'admin'}">
      <div class="alert alert-info mb-4">
        <i class="fas fa-info-circle"></i> <strong>Administrator Access:</strong> You can view, add, and delete doctors from the system.
      </div>
    </c:when>
    <c:when test="${userRole == 'doctor'}">
      <div class="alert alert-info mb-4">
        <i class="fas fa-info-circle"></i> <strong>Doctor Access:</strong> You can view the list of doctors but cannot add or delete them.
      </div>
    </c:when>
    <c:when test="${userRole == 'patient'}">
      <div class="alert alert-info mb-4">
        <i class="fas fa-info-circle"></i> <strong>Patient Access:</strong> You can view the list of doctors to choose from for appointments.
      </div>
    </c:when>
    <c:otherwise>
      <div class="alert alert-warning mb-4">
        <i class="fas fa-exclamation-triangle"></i> <strong>Limited Access:</strong> You can only view the list of doctors.
      </div>
    </c:otherwise>
  </c:choose>

  <!-- Doctors List -->
  <div class="card">
    <div class="card-header">
      <h3><i class="fas fa-list" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Available Doctors</h3>
      <div class="d-flex align-items-center" style="gap: 1rem;">
        <span class="badge badge-primary">Total: ${doctors.size()} doctors</span>
        <c:if test="${userRole == 'admin'}">
          <span class="badge badge-warning">Admin: Full access</span>
        </c:if>
      </div>
    </div>
    <div class="card-body">
      <div class="table-container">
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Doctor Name</th>
              <th>Specialization</th>
              <th>Contact</th>
              <th>Appointments</th>
              <c:if test="${userRole == 'admin'}">
                <th>Login Credentials</th>
                <th>Actions</th>
              </c:if>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="d" items="${doctors}">
              <tr>
                <td><strong>${d.id}</strong></td>
                <td>
                  <div class="doctor-info">
                    <strong style="color: var(--primary-color);">${d.name}</strong>
                  </div>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${empty d.specialization}">
                      <span class="text-muted">Not specified</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-secondary">${d.specialization}</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${empty d.contact}">
                      <span class="text-muted">Not specified</span>
                    </c:when>
                    <c:otherwise>
                      <i class="fas fa-phone" style="margin-right: 0.5rem; color: var(--gray-600);"></i>${d.contact}
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <c:choose>
                    <c:when test="${d.appointmentCount > 0}">
                      <span class="badge badge-warning">${d.appointmentCount} active</span>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-success">0</span>
                    </c:otherwise>
                  </c:choose>
                  <!-- Debug: Show raw appointment count value -->
                  <small class="text-muted">(Raw: ${d.appointmentCount})</small>
                </td>
                <c:if test="${userRole == 'admin'}">
                  <td>
                    <c:choose>
                      <c:when test="${not empty d.username}">
                        <div class="credentials-info">
                          <div><strong>Username:</strong> <code>${d.username}</code></div>
                          <div><strong>Password:</strong> <code>${d.password}</code></div>
                        </div>
                      </c:when>
                      <c:otherwise>
                        <span class="text-muted">No user account</span>
                      </c:otherwise>
                    </c:choose>
                  </td>
                  <td>
                    <div class="table-actions">
                      <c:choose>
                        <c:when test="${d.appointmentCount > 0}">
                          <button class="btn btn-sm btn-secondary" disabled title="Cannot delete: Doctor has ${d.appointmentCount} active appointment(s)">
                            <i class="fas fa-ban"></i> Cannot Delete
                          </button>
                        </c:when>
                        <c:otherwise>
                          <button class="btn btn-sm btn-danger" onclick="confirmDelete(${d.id}, '${d.name}')" title="Delete Doctor">
                            <i class="fas fa-trash"></i> Delete
                          </button>
                        </c:otherwise>
                      </c:choose>
                    </div>
                  </td>
                </c:if>
              </tr>
            </c:forEach>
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
          <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-primary">Go to Dashboard</a>
        </div>
      </div>
    </div>
    
    <c:if test="${userRole == 'patient'}">
      <div class="card">
        <div class="card-header">
          <h3><i class="fas fa-calendar-plus" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Book Appointment</h3>
        </div>
        <div class="card-body">
          <p>Book an appointment with any of the available doctors</p>
          <div class="form-actions">
            <a href="${pageContext.request.contextPath}/app/patient/appointments" class="btn btn-primary">Book Appointment</a>
          </div>
        </div>
      </div>
    </c:if>
    
    <c:if test="${userRole == 'doctor'}">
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
    </c:if>
  </div>
</div>

<jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

<script>
function confirmDelete(doctorId, doctorName) {
    if (confirm('Are you sure you want to delete Dr. ' + doctorName + '?\n\nThis action cannot be undone and will remove the doctor from the system.')) {
        window.location.href = '${pageContext.request.contextPath}/app/doctors?action=delete&id=' + doctorId;
    }
}

function closeAlert(button) {
    const alertElement = button.closest('.alert');
    if (alertElement) {
        // Add fade out effect
        alertElement.classList.add('fade');
        
        // Remove the alert after animation
        setTimeout(() => {
            if (alertElement && alertElement.parentNode) {
                alertElement.parentNode.removeChild(alertElement);
            }
        }, 300);
    }
}
</script>

<style>
.doctor-info {
    display: flex;
    flex-direction: column;
}

.table-actions {
    display: flex;
    gap: 0.5rem;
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

/* Alert Close Button Styling */
.alert {
    position: relative;
    padding: 1rem 3rem 1rem 1rem;
    margin-bottom: 1rem;
    border: 1px solid transparent;
    border-radius: 0.375rem;
    transition: all 0.3s ease;
}

.alert-success {
    color: #0f5132;
    background-color: #d1e7dd;
    border-color: #badbcc;
}

.alert-warning {
    color: #664d03;
    background-color: #fff3cd;
    border-color: #ffecb5;
}

.alert-danger {
    color: #842029;
    background-color: #f8d7da;
    border-color: #f5c2c7;
}

.btn-close {
    position: absolute;
    top: 0.75rem;
    right: 0.75rem;
    background: none;
    border: none;
    font-size: 1.25rem;
    line-height: 1;
    color: inherit;
    opacity: 0.75;
    cursor: pointer;
    padding: 0.25rem;
    border-radius: 0.25rem;
    transition: all 0.2s ease;
}

.btn-close:hover {
    opacity: 1;
    background-color: rgba(0, 0, 0, 0.1);
    transform: scale(1.1);
}

.btn-close:focus {
    outline: none;
    box-shadow: 0 0 0 0.2rem rgba(0, 0, 0, 0.1);
}

.alert.fade {
    opacity: 0;
    transform: translateY(-10px);
}

.alert.show {
    opacity: 1;
    transform: translateY(0);
}
</style>
</body>
</html> 
