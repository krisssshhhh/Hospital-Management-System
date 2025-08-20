<%@ page isErrorPage="true" contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <title>Error - HMS</title>
  <style>
    body { font-family: Arial, sans-serif; background: #f8d7da; padding: 20px; }
    .box { background: #fff; border: 1px solid #f5c2c7; padding: 20px; border-radius: 6px; }
    h2 { color: #842029; }
    pre { background: #f1f1f1; padding: 10px; border-radius: 4px; overflow-x: auto; }
  </style>
</head>
<body>
  <div class="box">
    <h2>⚠️ Oops! An error occurred</h2>
    <p><strong>Message:</strong> ${pageContext.exception.message}</p>

    <h3>Stack Trace:</h3>
    <pre>
<%
   if (exception != null) {
       exception.printStackTrace(new java.io.PrintWriter(out));
   }
%>
    </pre>

    <p><a href="<%= request.getContextPath() %>/login">🔙 Back to Login</a></p>
  </div>
</body>
</html>