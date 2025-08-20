<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
  <title>Appointments - HMS</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
</head>
<body>
<jsp:include page="/WEB-INF/jsp/includes/header.jsp"/>
<div class="container">
  <h2>Appointments</h2>
  <form method="post" class="grid two">
    <select name="patientId" required>
      <option value="">Select Patient</option>
      <c:forEach var="p" items="${patients}">
        <option value="${p.id}">${p.name}</option>
      </c:forEach>
    </select>
    <select name="doctorId" required>
      <option value="">Select Doctor</option>
      <c:forEach var="d" items="${doctors}">
        <option value="${d.id}">${d.name} - ${d.specialization}</option>
      </c:forEach>
    </select>
    <input type="date" name="appointmentDate" required />
    <button type="submit">Book</button>
  </form>

  <table>
    <thead><tr><th>ID</th><th>Patient</th><th>Doctor</th><th>Date</th><th>Status</th><th>Actions</th></tr></thead>
    <tbody>
    <c:forEach var="a" items="${appointments}">
      <tr>
        <td>${a.id}</td>
        <td>${a.patientId}</td>
        <td>${a.doctorId}</td>
        <td>${a.appointmentDate}</td>
        <td>${a.status}</td>
        <td>
          <a class="btn" href="${pageContext.request.contextPath}/app/appointments?action=status&id=${a.id}&value=confirmed">Confirm</a>
          <a class="btn" href="${pageContext.request.contextPath}/app/appointments?action=status&id=${a.id}&value=completed">Complete</a>
        </td>
      </tr>
    </c:forEach>
    </tbody>
  </table>
</div>
<jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>
</body>
</html>
