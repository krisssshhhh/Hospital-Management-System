<%@ page contentType="text/html;charset=UTF-8" %>
<footer class="footer">
    <div class="container">
        <!-- Main Footer Content -->
        <div class="footer-content">
            <!-- Project Info Section -->
            <div class="footer-section">
                <h3 class="footer-title">Hospital Management System</h3>
                <p class="footer-tagline">Streamlining Healthcare Management</p>
                <p class="footer-developer">Developed by <strong>Krish Kumar</strong></p>
                <p class="footer-disclaimer">This is a demo project made by krish.</p>
            </div>

            <!-- Quick Links Section -->
            <div class="footer-section">
                <h4 class="footer-subtitle">Quick Links</h4>
                <ul class="footer-links">
                    <li><a href="${pageContext.request.contextPath}/app/dashboard"><i class="fas fa-home"></i> Home</a></li>
                    <li><a href="${pageContext.request.contextPath}/app/doctors"><i class="fas fa-user-md"></i> Doctors</a></li>
                    <li><a href="#contact"><i class="fas fa-envelope"></i> Contact Us</a></li>
                </ul>
            </div>

            <!-- Contact Info Section -->
            <div class="footer-section">
                <h4 class="footer-subtitle">Contact Information</h4>
                <div class="contact-info">
                    <p><i class="fas fa-map-marker-alt"></i> Ramgarh Cantt, Jharkhand, 825101</p>
                    <p><i class="fas fa-envelope"></i> <a href="mailto:krish892002@gmail.com">krish892002@gmail.com</a></p>
                    <p><i class="fas fa-phone"></i> <a href="tel:+916200905331">+91 6200905331</a></p>
                </div>
                <div class="contact-us-section">
                    <h5 class="contact-us-title">Contact Us</h5>
                    <p><i class="fas fa-envelope"></i> <a href="mailto:krish892002@gmail.com">krish892002@gmail.com</a></p>
                </div>
            </div>

            <!-- Legal & Social Section -->
            <div class="footer-section">
                <h4 class="footer-subtitle">Legal & Social</h4>
                <div class="legal-links">
                    <a href="#privacy"><i class="fas fa-shield-alt"></i> Privacy Policy</a>
                    <a href="#terms"><i class="fas fa-file-contract"></i> Terms & Conditions</a>
                </div>
                <div class="social-links">
                    <a href="https://github.com/krisssshhhh/" target="_blank" rel="noopener noreferrer" title="GitHub">
                        <i class="fab fa-github"></i>
                    </a>
                    <a href="https://www.linkedin.com/in/krish-kumar-se08/" target="_blank" rel="noopener noreferrer" title="LinkedIn">
                        <i class="fab fa-linkedin"></i>
                    </a>
                    <a href="https://www.instagram.com/nomad_.krish?igsh=bnltdjVybHdncGJ0&utm_source=qr" target="_blank" rel="noopener noreferrer" title="Instagram">
                        <i class="fab fa-instagram"></i>
                    </a>
                </div>
            </div>
        </div>

        <!-- Footer Bottom -->
        <div class="footer-bottom">
            <hr class="footer-divider">
            <div class="footer-bottom-content">
                <p class="copyright">&copy; 2025 Hospital Management System. All rights reserved.</p>
                <p class="built-with">Built with <i class="fas fa-heart"></i> for better healthcare</p>
            </div>
        </div>
    </div>
</footer>

<style>
.footer {
    background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
    color: white;
    padding: 3rem 0 1rem 0;
    margin-top: 4rem;
    box-shadow: 0 -4px 20px rgba(0, 0, 0, 0.1);
}

.footer-content {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 2rem;
    margin-bottom: 2rem;
}

.footer-section {
    padding: 0 1rem;
}

.footer-title {
    font-size: 1.5rem;
    font-weight: 700;
    margin-bottom: 0.5rem;
    color: #ffffff;
    text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
}

.footer-tagline {
    font-size: 1rem;
    color: #e3f2fd;
    margin-bottom: 1rem;
    font-style: italic;
}

.footer-developer {
    font-size: 0.9rem;
    color: #bbdefb;
    margin-bottom: 0.5rem;
}

.footer-developer strong {
    color: #90caf9;
}

.footer-disclaimer {
    font-size: 0.8rem;
    color: #90a4ae;
    font-style: italic;
    margin-bottom: 1rem;
    padding: 0.5rem;
    background: rgba(255, 255, 255, 0.1);
    border-radius: 4px;
    border-left: 3px solid #ff9800;
}

.footer-subtitle {
    font-size: 1.1rem;
    font-weight: 600;
    margin-bottom: 1rem;
    color: #ffffff;
    border-bottom: 2px solid #64b5f6;
    padding-bottom: 0.5rem;
}

.footer-links {
    list-style: none;
    padding: 0;
    margin: 0;
}

.footer-links li {
    margin-bottom: 0.75rem;
}

.footer-links a {
    color: #e3f2fd;
    text-decoration: none;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.footer-links a:hover {
    color: #64b5f6;
    transform: translateX(5px);
}

.footer-links i {
    width: 16px;
    color: #90caf9;
}

.contact-info p {
    margin-bottom: 0.75rem;
    display: flex;
    align-items: center;
    gap: 0.5rem;
    color: #e3f2fd;
}

.contact-info i {
    width: 16px;
    color: #90caf9;
}

.contact-info a {
    color: #e3f2fd;
    text-decoration: none;
    transition: color 0.3s ease;
}

.contact-info a:hover {
    color: #64b5f6;
    text-decoration: underline;
}

.contact-us-section {
    margin-top: 1.5rem;
    padding-top: 1rem;
    border-top: 1px solid rgba(255, 255, 255, 0.2);
}

.contact-us-title {
    font-size: 1rem;
    font-weight: 600;
    margin-bottom: 0.75rem;
    color: #ffffff;
    border-bottom: 1px solid #64b5f6;
    padding-bottom: 0.5rem;
    display: inline-block;
}

.contact-us-section p {
    margin-bottom: 0.5rem;
    display: flex;
    align-items: center;
    gap: 0.5rem;
    color: #e3f2fd;
}

.contact-us-section i {
    width: 16px;
    color: #90caf9;
}

.contact-us-section a {
    color: #e3f2fd;
    text-decoration: none;
    transition: color 0.3s ease;
}

.contact-us-section a:hover {
    color: #64b5f6;
    text-decoration: underline;
}

.legal-links {
    margin-bottom: 1.5rem;
}

.legal-links a {
    display: block;
    color: #e3f2fd;
    text-decoration: none;
    margin-bottom: 0.75rem;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.legal-links a:hover {
    color: #64b5f6;
    transform: translateX(5px);
}

.legal-links i {
    width: 16px;
    color: #90caf9;
}

.social-links {
    display: flex;
    gap: 1rem;
}

.social-links a {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 40px;
    height: 40px;
    background: rgba(255, 255, 255, 0.1);
    color: #e3f2fd;
    border-radius: 50%;
    text-decoration: none;
    transition: all 0.3s ease;
    font-size: 1.2rem;
}

.social-links a:hover {
    background: #64b5f6;
    color: white;
    transform: translateY(-3px);
    box-shadow: 0 4px 12px rgba(100, 181, 246, 0.4);
}

.footer-bottom {
    border-top: 1px solid rgba(255, 255, 255, 0.1);
    padding-top: 1.5rem;
}

.footer-divider {
    border: none;
    height: 1px;
    background: rgba(255, 255, 255, 0.2);
    margin: 0 0 1.5rem 0;
}

.footer-bottom-content {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 1rem;
}

.copyright {
    color: #bbdefb;
    font-size: 0.9rem;
    margin: 0;
}

.built-with {
    color: #90a4ae;
    font-size: 0.85rem;
    margin: 0;
    display: flex;
    align-items: center;
    gap: 0.5rem;
}

.built-with i {
    color: #f44336;
    animation: heartbeat 2s infinite;
}

@keyframes heartbeat {
    0%, 100% { transform: scale(1); }
    50% { transform: scale(1.1); }
}

/* Responsive Design */
@media (max-width: 768px) {
    .footer-content {
        grid-template-columns: 1fr;
        gap: 1.5rem;
    }
    
    .footer-section {
        text-align: center;
        padding: 0;
    }
    
    .footer-bottom-content {
        flex-direction: column;
        text-align: center;
    }
    
    .social-links {
        justify-content: center;
    }
    
    .footer-links a:hover,
    .legal-links a:hover {
        transform: none;
    }
}

@media (max-width: 480px) {
    .footer {
        padding: 2rem 0 1rem 0;
    }
    
    .footer-title {
        font-size: 1.3rem;
    }
    
    .footer-subtitle {
        font-size: 1rem;
    }
}
</style>