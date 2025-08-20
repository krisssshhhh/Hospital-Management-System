<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Hospital Management System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <div class="auth-container">
        <div class="auth-card">
            <div class="hospital-icon">
                <i class="fas fa-heartbeat"></i>
            </div>
            
            <div class="auth-header">
                <div class="logo">
                    <i class="fas fa-hospital-alt"></i>
                    HMS
                </div>
                <h2>Welcome Back</h2>
                <p class="subtitle">Sign in to access your hospital dashboard</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                    ${error}
                </div>
            </c:if>

            <form method="post" action="${pageContext.request.contextPath}/login" id="loginForm">
                <div class="form-group">
                    <label for="username" class="form-label">
                        <i class="fas fa-user-md" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Username
                    </label>
                    <input type="text" id="username" name="username" class="form-control" 
                           placeholder="Enter your username" required autocomplete="username">
                </div>

                <div class="form-group">
                    <label for="password" class="form-label">
                        <i class="fas fa-lock" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Password
                    </label>
                    <div class="password-toggle-container">
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Enter your password" required autocomplete="current-password">
                        <button type="button" class="password-toggle-btn" onclick="togglePassword()" title="Toggle password visibility">
                            <i class="fas fa-eye" id="passwordToggle"></i>
                        </button>
                    </div>
                </div>

                <div class="form-checkbox">
                    <input type="checkbox" id="remember" name="remember">
                    <label for="remember">Remember me for 30 days</label>
                </div>

                <div class="form-actions">
                    <button type="submit" class="btn btn-primary w-full" id="loginBtn">
                        <i class="fas fa-sign-in-alt" style="margin-right: 0.5rem;"></i>
                        Sign In
                    </button>
                </div>
            </form>

            <div class="text-center" style="margin-top: 2rem;">
                <p style="color: var(--gray-600); margin-bottom: 1.5rem;">
                    Don't have an account? 
                    <a href="${pageContext.request.contextPath}/register" class="text-primary" style="font-weight: 600;">
                        Sign up here
                    </a>
                </p>
                
                <div class="d-flex justify-center" style="gap: 1.5rem;">
                    <a href="#" class="btn btn-secondary btn-sm" style="color: var(--gray-600); text-decoration: none;">
                        <i class="fas fa-question-circle"></i>
                        Help
                    </a>
                    <a href="#" class="btn btn-secondary btn-sm" style="color: var(--gray-600); text-decoration: none;">
                        <i class="fas fa-key"></i>
                        Forgot Password?
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        // Add loading state to form submission
        document.getElementById('loginForm').addEventListener('submit', function(e) {
            const submitBtn = document.getElementById('loginBtn');
            submitBtn.innerHTML = '<span class="spinner"></span> Signing In...';
            submitBtn.disabled = true;
            submitBtn.classList.add('loading');
        });

        // Auto-focus username field
        document.getElementById('username').focus();

        // Show/hide password toggle
        function togglePassword() {
            const passwordField = document.getElementById('password');
            const icon = document.getElementById('passwordToggle');
            
            if (passwordField.type === 'password') {
                passwordField.type = 'text';
                icon.className = 'fas fa-eye-slash';
            } else {
                passwordField.type = 'password';
                icon.className = 'fas fa-eye';
            }
        }

        // Add some interactive effects
        document.querySelectorAll('.form-control').forEach(input => {
            input.addEventListener('focus', function() {
                this.parentElement.style.transform = 'scale(1.02)';
            });
            
            input.addEventListener('blur', function() {
                this.parentElement.style.transform = 'scale(1)';
            });
        });

        // Enhanced form validation
        document.getElementById('loginForm').addEventListener('submit', function(e) {
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value.trim();
            
            if (!username) {
                e.preventDefault();
                alert('Please enter your username');
                document.getElementById('username').focus();
                return false;
            }
            
            if (!password) {
                e.preventDefault();
                alert('Please enter your password');
                document.getElementById('password').focus();
                return false;
            }
        });
    </script>
</body>
</html>
