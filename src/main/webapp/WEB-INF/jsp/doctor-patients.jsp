<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Patients - Doctor Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <!-- Include header -->
    <jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>

    <div class="container">
        <div class="d-flex justify-between align-center" style="margin-bottom: 2rem;">
            <div>
                <h1><i class="fas fa-users" style="margin-right: 0.75rem; color: var(--primary-color);"></i>My Patients</h1>
                <p class="text-muted">Patients you have appointments with</p>
            </div>
            <div class="d-flex align-center" style="gap: 1rem;">
                <span class="badge badge-info">Total: ${totalPatients}</span>
                <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-secondary">
                    <i class="fas fa-arrow-left" style="margin-right: 0.5rem;"></i>Back to Dashboard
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

        <!-- Patients List -->
        <div class="card">
            <div class="card-header">
                <h3 class="card-title">
                    <i class="fas fa-list" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                    Patient List
                </h3>
            </div>
            <div class="card-body">
                <c:choose>
                    <c:when test="${not empty patients}">
                        <div class="table-container">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Patient</th>
                                        <th>Age</th>
                                        <th>Gender</th>
                                        <th>Contact</th>
                                        <th>Appointments</th>
                                        <th>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="patient" items="${patients}">
                                        <tr>
                                            <td>
                                                <div class="d-flex align-center">
                                                    <i class="fas fa-user-circle text-primary" style="font-size: 1.5rem; margin-right: 0.75rem;"></i>
                                                    <div>
                                                        <strong>${patient.name}</strong>
                                                    </div>
                                                </div>
                                            </td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${patient.age != null and patient.age > 0}">
                                                        ${patient.age} years
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="text-muted">N/A</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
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
                                            </td>
                                            <td>
                                                <c:if test="${not empty patient.contact}">
                                                    <a href="tel:${patient.contact}" class="text-primary">
                                                        <i class="fas fa-phone" style="margin-right: 0.5rem;"></i>
                                                        ${patient.contact}
                                                    </a>
                                                </c:if>
                                                <c:if test="${empty patient.contact}">
                                                    <span class="text-muted">N/A</span>
                                                </c:if>
                                            </td>
                                            <td>
                                                <span class="badge badge-info">${patient.appointmentCount}</span>
                                            </td>
                                            <td>
                                                <div class="table-actions">
                                                    <a href="?action=view&id=${patient.id}" class="btn btn-info btn-sm" title="View Details">
                                                        <i class="fas fa-eye"></i>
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
                        <div class="text-center" style="padding: 3rem;">
                            <i class="fas fa-users" style="font-size: 4rem; color: var(--gray-400); margin-bottom: 1rem;"></i>
                            <h3 style="color: var(--gray-600); margin-bottom: 1rem;">No Patients Found</h3>
                            <p style="color: var(--gray-500); margin-bottom: 2rem;">You haven't had any appointments with patients yet.</p>
                            <a href="${pageContext.request.contextPath}/app/dashboard" class="btn btn-primary">
                                <i class="fas fa-arrow-left" style="margin-right: 0.5rem;"></i>Back to Dashboard
                            </a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        function hidePatientView() {
            window.location.href = '?action=';
        }
    </script>
</body>
</html>
