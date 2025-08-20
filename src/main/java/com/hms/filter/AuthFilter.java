package com.hms.filter;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;

public class AuthFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        
        // Check if user is logged in
        boolean loggedIn = (session != null && session.getAttribute("user") != null);
        if (!loggedIn) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        
        // Get user role and requested URL
        String role = (String) session.getAttribute("role");
        String requestURI = req.getRequestURI();
        
        // Role-based access control
        if (role != null) {
            // Admin endpoints - only admin can access
            if (requestURI.contains("/app/admin/") || 
                requestURI.equals(req.getContextPath() + "/app/patients") || 
                requestURI.equals(req.getContextPath() + "/app/doctors") || 
                requestURI.equals(req.getContextPath() + "/app/appointments")) {
                
                if (!"admin".equals(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Admin role required.");
                    return;
                }
            }
            
            // Doctor endpoints - only doctor can access
            if (requestURI.contains("/app/doctor/")) {
                if (!"doctor".equals(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Doctor role required.");
                    return;
                }
            }
            
            // Patient endpoints - only patient can access
            if (requestURI.contains("/app/patient/")) {
                if (!"patient".equals(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Patient role required.");
                    return;
                }
            }
        }
        
        chain.doFilter(request, response);
    }
}
