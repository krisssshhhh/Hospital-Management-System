package com.hms.servlet;

import com.hms.dao.PatientDAO;
import com.hms.dao.UserDAO;
import com.hms.model.Patient;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

/**
 * Patient Management Servlet
 * Handles CRUD operations for patients with automatic user account creation
 */
public class PatientServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("delete".equals(action)) {
            deletePatient(req, resp);
        } else {
            listPatients(req, resp);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("add".equals(action)) {
            addPatient(req, resp);
        } else if ("update".equals(action)) {
            updatePatient(req, resp);
        } else {
            addPatient(req, resp);
        }
    }
    
    /**
     * Lists all patients with role-based access control
     */
    private void listPatients(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String userRole = (String) req.getSession().getAttribute("role");
            
            // Redirect doctors to their own patient endpoint
            if ("doctor".equals(userRole)) {
                resp.sendRedirect(req.getContextPath() + "/app/doctor/patients");
                return;
            }
            
            // Redirect patients to their dashboard (they shouldn't access patient list)
            if ("patient".equals(userRole)) {
                resp.sendRedirect(req.getContextPath() + "/app/patient/dashboard");
                return;
            }
            
            // Only admins should access this endpoint
            if (!"admin".equals(userRole)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Admin role required.");
                return;
            }
            
            PatientDAO patientDAO = new PatientDAO();
            req.setAttribute("patients", patientDAO.findAllWithCredentials());
            req.setAttribute("userRole", userRole);
            req.setAttribute("username", req.getSession().getAttribute("user"));
            req.setAttribute("totalPatients", patientDAO.findAll().size());
            
            req.getRequestDispatcher("/WEB-INF/jsp/patients.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("error", "Error loading patients: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/patients.jsp").forward(req, resp);
        }
    }
    
    /**
     * Adds a new patient with automatic user account creation
     */
    private void addPatient(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String name = req.getParameter("name");
            String ageStr = req.getParameter("age");
            String gender = req.getParameter("gender");
            String contact = req.getParameter("contact");
            String address = req.getParameter("address");
            
            if (name == null || name.trim().isEmpty()) {
                req.setAttribute("error", "Patient name is required");
                listPatients(req, resp);
                return;
            }
            
            int age = 0;
            if (ageStr != null && !ageStr.trim().isEmpty()) {
                try {
                    age = Integer.parseInt(ageStr);
                } catch (NumberFormatException e) {
                    req.setAttribute("error", "Invalid age format");
                    listPatients(req, resp);
                    return;
                }
            }
            
            Patient patient = new Patient();
            patient.setName(name.trim());
            patient.setAge(age);
            patient.setGender(gender != null ? gender.trim() : "");
            patient.setContact(contact != null ? contact.trim() : "");
            patient.setAddress(address != null ? address.trim() : "");
            
            PatientDAO patientDAO = new PatientDAO();
            boolean success = patientDAO.save(patient);
            
            if (success) {
                // Create user account for the patient
                try {
                    UserDAO userDAO = new UserDAO();
                    
                    // Generate username from patient name (remove spaces, make lowercase)
                    String username = name.toLowerCase().replaceAll("\\s+", "") + "_" + System.currentTimeMillis() % 1000;
                    
                    // Generate a default password (patient's name + last 4 digits of contact)
                    String defaultPassword = name.toLowerCase().replaceAll("\\s+", "") + "_" + (contact != null && contact.length() >= 4 ? contact.substring(contact.length() - 4) : "1234");
                    
                    boolean userCreated = userDAO.createUser(username, defaultPassword, "patient");
                    
                    if (userCreated) {
                        HttpSession session = req.getSession();
                        session.setAttribute("success", "Patient added successfully! User account created with username: " + username + " and password: " + defaultPassword);
                        session.setAttribute("successPage", "patients");
                        
                        // Track the activity for dashboard
                        com.hms.servlet.AdminDashboardServlet.trackActivity("Patient Registration", "New patient registered: " + name, "Completed");
                    } else {
                        HttpSession session = req.getSession();
                        session.setAttribute("success", "Patient added successfully! But failed to create user account.");
                        session.setAttribute("successPage", "patients");
                    }
                } catch (Exception e) {
                    HttpSession session = req.getSession();
                    session.setAttribute("success", "Patient added successfully! But failed to create user account: " + e.getMessage());
                    session.setAttribute("successPage", "patients");
                }
            } else {
                req.setAttribute("error", "Failed to add patient");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/patients");
        } catch (Exception e) {
            req.setAttribute("error", "Error adding patient: " + e.getMessage());
            listPatients(req, resp);
        }
    }
    
    /**
     * Updates an existing patient's information
     */
    private void updatePatient(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String idStr = req.getParameter("id");
            String name = req.getParameter("name");
            String ageStr = req.getParameter("age");
            String gender = req.getParameter("gender");
            String contact = req.getParameter("contact");
            String address = req.getParameter("address");
            
            if (idStr == null || idStr.trim().isEmpty()) {
                req.setAttribute("error", "Patient ID is required");
                listPatients(req, resp);
                return;
            }
            
            int id = Integer.parseInt(idStr);
            int age = 0;
            if (ageStr != null && !ageStr.trim().isEmpty()) {
                try {
                    age = Integer.parseInt(ageStr);
                } catch (NumberFormatException e) {
                    req.setAttribute("error", "Invalid age format");
                    listPatients(req, resp);
                    return;
                }
            }
            
            Patient patient = new Patient();
            patient.setId(id);
            patient.setName(name != null ? name.trim() : "");
            patient.setAge(age);
            patient.setGender(gender != null ? gender.trim() : "");
            patient.setContact(contact != null ? contact.trim() : "");
            patient.setAddress(address != null ? address.trim() : "");
            
            PatientDAO patientDAO = new PatientDAO();
            boolean success = patientDAO.update(patient);
            if (success) {
                req.setAttribute("success", "Patient updated successfully!");
            } else {
                req.setAttribute("error", "Failed to update patient");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/patients");
        } catch (Exception e) {
            req.setAttribute("error", "Error updating patient: " + e.getMessage());
            listPatients(req, resp);
        }
    }
    
    /**
     * Deletes a patient after checking for existing appointments
     */
    private void deletePatient(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String idStr = req.getParameter("id");
            if (idStr == null || idStr.trim().isEmpty()) {
                req.setAttribute("error", "Patient ID is required");
                listPatients(req, resp);
                return;
            }
            
            int id = Integer.parseInt(idStr);
            PatientDAO patientDAO = new PatientDAO();
            
            // Check if patient has appointments before deletion
            if (patientDAO.hasAppointments(id)) {
                int appointmentCount = patientDAO.getAppointmentCount(id);
                String errorMsg = "Cannot delete patient: Patient has " + appointmentCount + " existing appointment(s). Please cancel or reassign all appointments first.";
                req.setAttribute("error", errorMsg);
                listPatients(req, resp);
                return;
            }
            
            // Get patient details before deletion to find username
            Patient patient = patientDAO.findById(id);
            String patientUsername = null;
            if (patient != null) {
                // Try to find username by patient name (this is a simple approach)
                patientUsername = patient.getName().toLowerCase().replaceAll("\\s+", "");
            }
            
            boolean success = patientDAO.deletePatient(id);
            
            if (success) {
                // Track the deletion activity for dashboard
                com.hms.servlet.AdminDashboardServlet.trackActivity("Patient Deletion", "Patient removed: " + patient.getName(), "Completed");
                
                // Try to delete user account if found
                if (patientUsername != null) {
                    try {
                        UserDAO userDAO = new UserDAO();
                        boolean userDeleted = userDAO.deleteUsersByPattern(patientUsername);
                                        // User account cleanup handled
            } catch (Exception e) {
                // Log error silently
            }
                }
                
                req.setAttribute("success", "Patient deleted successfully!");
            } else {
                req.setAttribute("error", "Failed to delete patient");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/patients");
        } catch (Exception e) {
            req.setAttribute("error", "Error deleting patient: " + e.getMessage());
            listPatients(req, resp);
        }
    }
}