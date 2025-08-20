<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Patients - HMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
    <style>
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
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="card-header">
            <div>
                <c:choose>
                    <c:when test="${isDoctorView}">
                        <h1><i class="fas fa-users" style="margin-right: 0.5rem; color: var(--primary-color);"></i>My Patients</h1>
                        <p class="text-muted">Patients you have appointments with (${totalPatients} total)</p>
                    </c:when>
                    <c:otherwise>
                        <h1><i class="fas fa-users" style="margin-right: 0.5rem; color: var(--primary-color);"></i>Patient Management</h1>
                        <p class="text-muted">Manage patient records and information</p>
                    </c:otherwise>
                </c:choose>
            </div>
            <c:if test="${!isDoctorView}">
                <button class="btn btn-primary" onclick="showAddPatientForm()">
                    <i class="fas fa-plus"></i>
                    Add Patient
                </button>
            </c:if>
        </div>

        <!-- Alerts -->
        <c:if test="${not empty error}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                ${error}
                <button type="button" class="btn-close" onclick="closeAlert(this)" aria-label="Close">
                    <i class="fas fa-times"></i>
                </button>
            </div>
        </c:if>
        
        <!-- Session-based Success Messages (only for this page) -->
        <c:if test="${not empty sessionScope.success and sessionScope.successPage == 'patients'}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <i class="fas fa-check-circle" style="margin-right: 0.5rem;"></i>
                ${sessionScope.success}
                <button type="button" class="btn-close" onclick="closeAlert(this)" aria-label="Close">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <c:remove var="success" scope="session"/>
            <c:remove var="successPage" scope="session"/>
        </c:if>
        
        <!-- Session-based Error Messages (only for this page) -->
        <c:if test="${not empty sessionScope.error and sessionScope.errorPage == 'patients'}">
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                ${sessionScope.error}
                <button type="button" class="btn-close" onclick="closeAlert(this)" aria-label="Close">
                    <i class="fas fa-times"></i>
                </button>
            </div>
            <c:remove var="error" scope="session"/>
            <c:remove var="errorPage" scope="session"/>
        </c:if>

        <!-- Add/Edit Patient Form -->
        <c:if test="${!isDoctorView}">
        <div class="card mb-4" id="patientForm" style="display: none;">
            <div class="card-header">
                <h3 id="formTitle">Add New Patient</h3>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/app/patients" id="patientFormElement">
                <input type="hidden" name="action" id="formAction" value="add">
                <input type="hidden" name="id" id="patientId" value="">
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="name" class="form-label">Full Name *</label>
                        <input type="text" id="name" name="name" class="form-control" required 
                               placeholder="Enter patient's full name">
                    </div>
                    <div class="form-group">
                        <label for="age" class="form-label">Age</label>
                        <input type="number" id="age" name="age" class="form-control" 
                               placeholder="Enter age" min="0" max="150">
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="gender" class="form-label">Gender</label>
                        <select id="gender" name="gender" class="form-control">
                            <option value="">Select Gender</option>
                            <option value="Male">Male</option>
                            <option value="Female">Female</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="contact" class="form-label">Contact Number</label>
                        <input type="tel" id="contact" name="contact" class="form-control" 
                               placeholder="Enter contact number">
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="address" class="form-label">Address</label>
                    <textarea id="address" name="address" class="form-control" rows="3" 
                              placeholder="Enter patient's address"></textarea>
                </div>
                
                <div class="form-actions">
                    <button type="button" class="btn btn-secondary" onclick="hidePatientForm()">Cancel</button>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save"></i>
                        <span id="submitText">Add Patient</span>
                    </button>
                </div>
            </form>
        </div>
        </c:if>

        <!-- Search and Filters -->
        <div class="card mb-4">
            <div class="form-row">
                <div class="form-group">
                    <label for="searchPatient" class="form-label">Search Patients</label>
                    <div class="d-flex" style="gap: 0.5rem;">
                        <input type="text" id="searchPatient" class="form-control" placeholder="Search by name, ID, or contact...">
                        <button class="btn btn-primary" onclick="searchPatients()">
                            <i class="fas fa-search"></i>
                        </button>
                    </div>
                </div>
                <div class="form-group">
                    <label for="filterStatus" class="form-label">Filter by Status</label>
                    <select id="filterStatus" class="form-control">
                        <option value="">All Patients</option>
                        <option value="active">Active</option>
                        <option value="inactive">Inactive</option>
                    </select>
                </div>
            </div>
        </div>

        <!-- Patients Table -->
        <div class="card">
            <div class="card-header">
                <h3>Patient List</h3>
                <span class="badge badge-info">${patients.size()} Patients</span>
            </div>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Age</th>
                            <th>Gender</th>
                            <th>Contact</th>
                            <th>Address</th>
                            <c:if test="${userRole == 'admin'}">
                                <th>Login Credentials</th>
                            </c:if>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="p" items="${patients}">
                            <tr>
                                <td><strong>${p.id}</strong></td>
                                <td>
                                    <div class="patient-info">
                                        <strong style="color: var(--primary-color);">${p.name}</strong>
                                    </div>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${empty p.age || p.age == 0}">
                                            <span class="text-muted">Not specified</span>
                                        </c:when>
                                        <c:otherwise>
                                            ${p.age} years
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${empty p.gender}">
                                            <span class="text-muted">Not specified</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge badge-info">${p.gender}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${empty p.contact}">
                                            <span class="text-muted">Not specified</span>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="fas fa-phone" style="margin-right: 0.5rem; color: var(--gray-600);"></i>${p.contact}
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${empty p.address}">
                                            <span class="text-muted">Not specified</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-truncate" title="${p.address}">${p.address}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <c:if test="${userRole == 'admin'}">
                                    <td>
                                        <c:choose>
                                            <c:when test="${not empty p.username}">
                                                <div class="credentials-info">
                                                    <div><strong>Username:</strong> <code>${p.username}</code></div>
                                                    <div><strong>Password:</strong> <code>${p.password}</code></div>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted">No user account</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                </c:if>
                                <td>
                                    <div class="table-actions">
                                        <button class="btn btn-sm btn-info" data-patient-id="${p.id}" onclick="editPatient(this.dataset.patientId)" title="Edit Patient">
                                            <i class="fas fa-edit"></i> Edit
                                        </button>
                                        <button class="btn btn-sm btn-danger" data-patient-id="${p.id}" data-patient-name="${p.name}" onclick="confirmDelete(this.dataset.patientId, this.dataset.patientName)" title="Delete Patient">
                                            <i class="fas fa-trash"></i> Delete
                                        </button>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        function showAddPatientForm() {
            document.getElementById('patientForm').style.display = 'block';
            document.getElementById('formTitle').textContent = 'Add New Patient';
            document.getElementById('formAction').value = 'add';
            document.getElementById('submitText').textContent = 'Add Patient';
            document.getElementById('patientFormElement').reset();
            document.getElementById('patientId').value = '';
            document.getElementById('patientForm').scrollIntoView({ behavior: 'smooth' });
        }
        
        function hidePatientForm() {
            document.getElementById('patientForm').style.display = 'none';
        }
        
        function editPatient(id) {
            window.location.href = '${pageContext.request.contextPath}/app/patients?action=edit&id=' + id;
        }
        
        function viewPatient(id) {
            window.location.href = '${pageContext.request.contextPath}/app/patients?action=view&id=' + id;
        }
        
        function deletePatient(id) {
            if (confirm('Are you sure you want to delete patient with ID: ' + id + '?')) {
                window.location.href = '${pageContext.request.contextPath}/app/patients?action=delete&id=' + id;
            }
        }
        
        function confirmDelete(id, name) {
            if (confirm('Are you sure you want to delete patient "' + name + '" (ID: ' + id + ')?')) {
                window.location.href = '${pageContext.request.contextPath}/app/patients?action=delete&id=' + id;
            }
        }
        
        function searchPatients() {
            const searchTerm = document.getElementById('searchPatient').value;
            const filterStatus = document.getElementById('filterStatus').value;
            window.location.href = '${pageContext.request.contextPath}/app/patients?action=search&term=' + encodeURIComponent(searchTerm) + '&status=' + encodeURIComponent(filterStatus);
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
        
        document.getElementById('patientFormElement').addEventListener('submit', function(e) {
            const name = document.getElementById('name').value.trim();
            if (!name) {
                e.preventDefault();
                alert('Patient name is required!');
                document.getElementById('name').focus();
                return false;
            }
        });
    </script>
</body>
</html>