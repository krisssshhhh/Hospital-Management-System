package com.hms.servlet;

import com.hms.dao.DoctorDAO;
import com.hms.dao.UserDAO;
import com.hms.model.Doctor;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Doctor Management Servlet
 * Handles CRUD operations for doctors with role-based access control
 */
public class DoctorServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("delete".equals(action)) {
            deleteDoctor(req, resp);
        } else {
            listDoctors(req, resp);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        addDoctor(req, resp);
    }
    
    /**
     * Lists all doctors with role-based access control
     */
    private void listDoctors(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            DoctorDAO dao = new DoctorDAO();
            String userRole = (String) req.getSession().getAttribute("role");
            
            if ("admin".equals(userRole)) {
                req.setAttribute("doctors", dao.findAllWithCredentials());
            } else {
                req.setAttribute("doctors", dao.findAll());
            }
            
            req.setAttribute("userRole", userRole);
            req.setAttribute("username", req.getSession().getAttribute("user"));
            
            req.getRequestDispatcher("/WEB-INF/jsp/doctors.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Error loading doctors: " + e.getMessage());
            req.setAttribute("errorType", "danger");
            req.getRequestDispatcher("/WEB-INF/jsp/doctors.jsp").forward(req, resp);
        }
    }
    
    /**
     * Adds a new doctor with automatic user account creation
     */
    private void addDoctor(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String name = req.getParameter("name");
            String specialization = req.getParameter("specialization");
            String contact = req.getParameter("contact");
            
            if (name == null || name.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Doctor name is required");
                req.setAttribute("errorType", "danger");
                listDoctors(req, resp);
                return;
            }
            
            Doctor doctor = new Doctor();
            doctor.setName(name.trim());
            doctor.setSpecialization(specialization != null ? specialization.trim() : "");
            doctor.setContact(contact != null ? contact.trim() : "");
            
            DoctorDAO dao = new DoctorDAO();
            boolean success = dao.save(doctor);
            
            if (success) {
                // Create user account for the doctor
                UserDAO userDAO = new UserDAO();
                String username = name.toLowerCase().replaceAll("\\s+", "") + "_" + System.currentTimeMillis() % 1000;
                String defaultPassword = name.toLowerCase().replaceAll("\\s+", "") + "_" + (contact != null && contact.length() >= 4 ? contact.substring(contact.length() - 4) : "1234");
                
                boolean userCreated = userDAO.createUser(username, defaultPassword, "doctor");
                
                if (userCreated) {
                    HttpSession session = req.getSession();
                    session.setAttribute("successMessage", "Doctor added successfully! User account created with username: " + username + " and password: " + defaultPassword);
                    session.setAttribute("successType", "success");
                    session.setAttribute("successPage", "doctors");
                    
                    // Track the activity for dashboard
                    com.hms.servlet.AdminDashboardServlet.trackActivity("Doctor Profile", "Doctor added: " + name, "Completed");
                } else {
                    HttpSession session = req.getSession();
                    session.setAttribute("successMessage", "Doctor added successfully! But failed to create user account.");
                    session.setAttribute("successType", "warning");
                    session.setAttribute("successPage", "doctors");
                }
            } else {
                req.setAttribute("errorMessage", "Failed to add doctor");
                req.setAttribute("errorType", "danger");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/doctors");
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Error adding doctor: " + e.getMessage());
            req.setAttribute("errorType", "danger");
            listDoctors(req, resp);
        }
    }
    
    /**
     * Deletes a doctor after checking for existing appointments
     */
    private void deleteDoctor(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                req.setAttribute("errorMessage", "Doctor ID is required");
                req.setAttribute("errorType", "danger");
                listDoctors(req, resp);
                return;
            }
            
            int id = Integer.parseInt(idStr);
            DoctorDAO dao = new DoctorDAO();
            Doctor doctor = dao.findById(id);
            
            if (doctor == null) {
                req.setAttribute("errorMessage", "Doctor not found");
                req.setAttribute("errorType", "danger");
                listDoctors(req, resp);
                return;
            }
            
            // Check if doctor has active appointments
            if (dao.hasAppointments(id)) {
                int appointmentCount = dao.getAppointmentCount(id);
                String errorMsg = "Cannot delete doctor: Doctor has " + appointmentCount + " existing appointment(s). Please cancel or reassign all appointments first.";
                req.setAttribute("errorMessage", errorMsg);
                req.setAttribute("errorType", "danger");
                listDoctors(req, resp);
                return;
            }
            
            // Safe to delete doctor
            dao.delete(id);
            
            // Track the deletion activity for dashboard
            com.hms.servlet.AdminDashboardServlet.trackActivity("Doctor Deletion", "Doctor removed: " + doctor.getName(), "Completed");
            
            // Try to delete user account if found
            String doctorUsername = doctor.getName().toLowerCase().replaceAll("\\s+", "");
            try {
                UserDAO userDAO = new UserDAO();
                boolean userDeleted = userDAO.deleteUsersByPattern(doctorUsername);
                // User account cleanup handled
            } catch (Exception e) {
                // Log error silently
            }
            
            req.setAttribute("successMessage", "Doctor deleted successfully!");
            req.setAttribute("successType", "success");
            resp.sendRedirect(req.getContextPath() + "/app/doctors");
        } catch (Exception e) {
            req.setAttribute("errorMessage", "Error deleting doctor: " + e.getMessage());
            req.setAttribute("errorType", "danger");
            listDoctors(req, resp);
        }
    }
}