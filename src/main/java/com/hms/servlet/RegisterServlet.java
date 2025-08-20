package com.hms.servlet;

import com.hms.dao.UserDAO;
import com.hms.dao.PatientDAO;
import com.hms.dao.DoctorDAO;
import com.hms.model.Patient;
import com.hms.model.Doctor;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

public class RegisterServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // ✅ fixed path
        req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String role = req.getParameter("role");
        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");

        // Security check: Prevent admin role registration
        if ("admin".equals(role)) {
            req.setAttribute("error", "Admin accounts cannot be created through public registration. Please contact system administrator.");
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
            return;
        }

        // Validate role is either patient or doctor
        if (!"patient".equals(role) && !"doctor".equals(role)) {
            req.setAttribute("error", "Invalid role selected. Only Patient and Doctor roles are allowed.");
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
            return;
        }

        try {
            UserDAO userDAO = new UserDAO();
            boolean userCreated = userDAO.createUser(username, password, role);
            
            if (userCreated) {
                // Now create the corresponding profile based on role
                boolean profileCreated = false;
                
                if ("patient".equals(role)) {
                    // Create patient profile
                    PatientDAO patientDAO = new PatientDAO();
                    Patient patient = new Patient();
                    patient.setName(fullName);
                    patient.setContact(email); // Use email as contact for now
                    patient.setAddress(""); // Can be updated later
                    
                    profileCreated = patientDAO.save(patient);
                    
                } else if ("doctor".equals(role)) {
                    // Create doctor profile
                    DoctorDAO doctorDAO = new DoctorDAO();
                    Doctor doctor = new Doctor();
                    doctor.setName(fullName);
                    doctor.setContact(email); // Use email as contact for now
                    doctor.setSpecialization(""); // Can be updated later
                    
                    profileCreated = doctorDAO.save(doctor);
                }
                
                if (profileCreated) {
                    req.setAttribute("success", "Registration successful! Profile created. Please login with your credentials.");
                    resp.sendRedirect(req.getContextPath() + "/login");
                } else {
                    // User created but profile failed - clean up user
                    userDAO.deleteUserByUsername(username);
                    req.setAttribute("error", "Registration failed: Could not create profile. Please try again.");
                    req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
                }
            } else {
                req.setAttribute("error", "Registration failed");
                req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
            }
        } catch (SQLException e) {
            // Handle specific database errors
            if (e.getMessage().contains("already exists")) {
                req.setAttribute("error", e.getMessage());
            } else {
                req.setAttribute("error", "Registration failed: " + e.getMessage());
            }
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("error", "Registration failed: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/register.jsp").forward(req, resp);
        }
    }
}