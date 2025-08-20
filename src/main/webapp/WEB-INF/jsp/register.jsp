<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Hospital Management System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
</head>
<body class="hospital-bg">
    <div class="auth-container">
        <div class="auth-card">
            <div class="hospital-icon">
                <i class="fas fa-user-plus"></i>
            </div>
            
            <div class="auth-header">
                <div class="logo">
                    <i class="fas fa-hospital-alt"></i>
                    HMS
                </div>
                <h2>Create Account</h2>
                <p class="subtitle">Join our hospital management system</p>
            </div>

            <c:if test="${not empty error}">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle" style="margin-right: 0.5rem;"></i>
                    ${error}
                </div>
            </c:if>

            <c:if test="${not empty success}">
                <div class="alert alert-success">
                    <i class="fas fa-check-circle" style="margin-right: 0.5rem;"></i>
                    ${success}
                </div>
            </c:if>

            <form method="post" action="${pageContext.request.contextPath}/register" id="registerForm">
                <div class="form-row">
                    <div class="form-group">
                        <label for="username" class="form-label">
                            <i class="fas fa-user" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Username
                        </label>
                        <input type="text" id="username" name="username" class="form-control" 
                               placeholder="Choose a username" required autocomplete="username">
                    </div>
                    
                    <div class="form-group">
                        <label for="email" class="form-label">
                            <i class="fas fa-envelope" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Email
                        </label>
                        <input type="email" id="email" name="email" class="form-control" 
                               placeholder="Enter your email" required autocomplete="email">
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="password" class="form-label">
                            <i class="fas fa-lock" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Password
                        </label>
                        <div class="password-toggle-container">
                            <input type="password" id="password" name="password" class="form-control" 
                                   placeholder="Create a password" required autocomplete="new-password">
                            <button type="button" class="password-toggle-btn" onclick="togglePassword('password')" title="Toggle password visibility">
                                <i class="fas fa-eye" id="passwordToggle"></i>
                            </button>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="confirmPassword" class="form-label">
                            <i class="fas fa-lock" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Confirm Password
                        </label>
                        <div class="password-toggle-container">
                            <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" 
                                   placeholder="Confirm your password" required autocomplete="new-password">
                            <button type="button" class="password-toggle-btn" onclick="togglePassword('confirmPassword')" title="Toggle password visibility">
                                <i class="fas fa-eye" id="confirmPasswordToggle"></i>
                            </button>
                        </div>
                    </div>
                </div>

                <div class="form-group">
                    <label for="role" class="form-label">
                        <i class="fas fa-user-tag" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Role
                    </label>
                    <select id="role" name="role" class="form-control" required>
                        <option value="">Select your role</option>
                        <option value="patient">Patient</option>
                        <option value="doctor">Doctor</option>
                    </select>
                    <small class="form-text text-muted">
                        <i class="fas fa-info-circle"></i> 
                        Admin accounts are managed by system administrators only.
                    </small>
                </div>

                <div class="form-group">
                    <label for="fullName" class="form-label">
                        <i class="fas fa-id-card" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Full Name
                    </label>
                    <input type="text" id="fullName" name="fullName" class="form-control" 
                           placeholder="Enter your full name" required autocomplete="name">
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label for="phone" class="form-label">
                            <i class="fas fa-phone" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Phone Number
                        </label>
                        <input type="tel" id="phone" name="phone" class="form-control" 
                               placeholder="Enter your phone number" autocomplete="tel">
                    </div>
                    
                    <div class="form-group">
                        <label for="dateOfBirth" class="form-label">
                            <i class="fas fa-calendar" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                            Date of Birth
                        </label>
                        <input type="date" id="dateOfBirth" name="dateOfBirth" class="form-control">
                    </div>
                </div>

                <div class="form-group">
                    <label for="address" class="form-label">
                        <i class="fas fa-map-marker-alt" style="margin-right: 0.5rem; color: var(--primary-color);"></i>
                        Address
                    </label>
                    <textarea id="address" name="address" class="form-control" rows="3" 
                              placeholder="Enter your address"></textarea>
                </div>

                <div class="form-checkbox">
                    <input type="checkbox" id="terms" name="terms" required>
                    <label for="terms">I agree to the <a href="#" class="text-primary">Terms of Service</a> and <a href="#" class="text-primary">Privacy Policy</a></label>
                </div>

                <div class="form-checkbox">
                    <input type="checkbox" id="newsletter" name="newsletter">
                    <label for="newsletter">Subscribe to our newsletter for updates</label>
                </div>

                <div class="form-actions">
                    <button type="button" class="btn btn-secondary" onclick="goToLogin()">
                        <i class="fas fa-arrow-left" style="margin-right: 0.5rem;"></i>
                        Back to Login
                    </button>
                    <button type="submit" class="btn btn-primary" id="registerBtn">
                        <i class="fas fa-user-plus" style="margin-right: 0.5rem;"></i>
                        Create Account
                    </button>
                </div>
            </form>

            <div class="text-center" style="margin-top: 2rem;">
                <p style="color: var(--gray-600); margin-bottom: 1.5rem;">
                    Already have an account? 
                    <a href="${pageContext.request.contextPath}/login" class="text-primary" style="font-weight: 600;">
                        Sign in here
                    </a>
                </p>
                
                <div class="d-flex justify-center" style="gap: 1.5rem;">
                    <a href="#" class="btn btn-secondary btn-sm" style="color: var(--gray-600); text-decoration: none;">
                        <i class="fas fa-question-circle"></i>
                        Help
                    </a>
                    <a href="#" class="btn btn-secondary btn-sm" style="color: var(--gray-600); text-decoration: none;">
                        <i class="fas fa-shield-alt"></i>
                        Security
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- Include footer -->
    <jsp:include page="/WEB-INF/jsp/includes/footer.jsp"/>

    <script>
        // Add loading state to form submission
        document.getElementById('registerForm').addEventListener('submit', function(e) {
            const submitBtn = document.getElementById('registerBtn');
            submitBtn.innerHTML = '<span class="spinner"></span> Creating Account...';
            submitBtn.disabled = true;
            submitBtn.classList.add('loading');
        });

        // Auto-focus username field
        document.getElementById('username').focus();

        // Show/hide password toggle
        function togglePassword(fieldId) {
            const passwordField = document.getElementById(fieldId);
            const icon = document.getElementById(fieldId === 'password' ? 'passwordToggle' : 'confirmPasswordToggle');
            
            if (passwordField.type === 'password') {
                passwordField.type = 'text';
                icon.className = 'fas fa-eye-slash';
            } else {
                passwordField.type = 'password';
                icon.className = 'fas fa-eye';
            }
        }

        // Go to login page
        function goToLogin() {
            window.location.href = '${pageContext.request.contextPath}/login';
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
        document.getElementById('registerForm').addEventListener('submit', function(e) {
            const username = document.getElementById('username').value.trim();
            const email = document.getElementById('email').value.trim();
            const password = document.getElementById('password').value.trim();
            const confirmPassword = document.getElementById('confirmPassword').value.trim();
            const role = document.getElementById('role').value;
            const fullName = document.getElementById('fullName').value.trim();
            const terms = document.getElementById('terms').checked;
            
            if (!username) {
                e.preventDefault();
                alert('Please enter a username');
                document.getElementById('username').focus();
                return false;
            }
            
            if (!email) {
                e.preventDefault();
                alert('Please enter your email');
                document.getElementById('email').focus();
                return false;
            }
            
            if (!password) {
                e.preventDefault();
                alert('Please enter a password');
                document.getElementById('password').focus();
                return false;
            }
            
            if (password !== confirmPassword) {
                e.preventDefault();
                alert('Passwords do not match');
                document.getElementById('confirmPassword').focus();
                return false;
            }
            
            if (!role || (role !== 'patient' && role !== 'doctor')) {
                e.preventDefault();
                alert('Please select either Patient or Doctor role');
                document.getElementById('role').focus();
                return false;
            }
            
            if (!fullName) {
                e.preventDefault();
                alert('Please enter your full name');
                document.getElementById('fullName').focus();
                return false;
            }
            
            if (!terms) {
                e.preventDefault();
                alert('Please agree to the Terms of Service');
                return false;
            }
        });

        // Password strength indicator
        document.getElementById('password').addEventListener('input', function() {
            const password = this.value;
            const strength = getPasswordStrength(password);
            updatePasswordStrengthIndicator(strength);
        });

        function getPasswordStrength(password) {
            let score = 0;
            if (password.length >= 8) score++;
            if (/[a-z]/.test(password)) score++;
            if (/[A-Z]/.test(password)) score++;
            if (/[0-9]/.test(password)) score++;
            if (/[^A-Za-z0-9]/.test(password)) score++;
            return score;
        }

        function updatePasswordStrengthIndicator(strength) {
            const strengthText = ['Very Weak', 'Weak', 'Fair', 'Good', 'Strong'];
            const strengthColor = ['#dc2626', '#d97706', '#f59e0b', '#10b981', '#059669'];
            
            // You can add a visual strength indicator here if needed
            console.log(`Password strength: ${strengthText[strength-1] || 'Very Weak'}`);
        }
    </script>
</body>
</html>
