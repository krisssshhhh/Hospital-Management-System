package com.hms.servlet;

import com.hms.dao.AppointmentDAO;
import com.hms.dao.PatientDAO;
import com.hms.dao.DoctorDAO;
import com.hms.model.Appointment;
import com.hms.model.Patient;
import com.hms.model.Doctor;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.ArrayList;
import java.util.stream.Collectors;

public class DoctorScheduleServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;
    private PatientDAO patientDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() throws ServletException {
        appointmentDAO = new AppointmentDAO();
        patientDAO = new PatientDAO();
        doctorDAO = new DoctorDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("user") == null) {
                resp.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            String username = (String) session.getAttribute("user");
            String role = (String) session.getAttribute("role");
            
            if (!"doctor".equals(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Only doctors can view this page.");
                return;
            }

            // Find the doctor ID for the logged-in user
            int doctorId = findDoctorIdByUsername(username);
            if (doctorId == -1) {
                req.setAttribute("error", "Doctor profile not found. Please contact administrator.");
                req.setAttribute("appointments", new ArrayList<>());
                req.getRequestDispatcher("/WEB-INF/jsp/doctor-schedule.jsp").forward(req, resp);
                return;
            }

            // Get today's appointments for this doctor
            LocalDate today = LocalDate.now();
            List<Appointment> todayAppointments = appointmentDAO.findByDoctorId(doctorId).stream()
                .filter(apt -> apt.getAppointmentDate().equals(today))
                .sorted((a1, a2) -> a1.getAppointmentTime().compareTo(a2.getAppointmentTime()))
                .collect(Collectors.toList());

            // Get patient details for each appointment
            List<AppointmentWithPatient> appointmentsWithPatients = new ArrayList<>();
            for (Appointment appointment : todayAppointments) {
                Patient patient = patientDAO.findById(appointment.getPatientId());
                if (patient != null) {
                    appointmentsWithPatients.add(new AppointmentWithPatient(appointment, patient));
                }
            }

            // Get doctor information
            Doctor doctor = doctorDAO.findById(doctorId);
            
            req.setAttribute("appointments", appointmentsWithPatients);
            req.setAttribute("doctor", doctor);
            req.setAttribute("today", today);
            req.setAttribute("totalAppointments", appointmentsWithPatients.size());
            
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-schedule.jsp").forward(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading schedule: " + e.getMessage());
            req.setAttribute("appointments", new ArrayList<>());
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-schedule.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Handle AJAX requests for updating appointment status
        String action = req.getParameter("action");
        
        if ("updateStatus".equals(action)) {
            updateAppointmentStatus(req, resp);
        } else {
            doGet(req, resp);
        }
    }

    private void updateAppointmentStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            resp.setContentType("application/json");
            
            String appointmentIdStr = req.getParameter("appointmentId");
            String newStatus = req.getParameter("status");
            String notes = req.getParameter("notes");
            
            if (appointmentIdStr == null || newStatus == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Missing required parameters\"}");
                return;
            }
            
            int appointmentId = Integer.parseInt(appointmentIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            
            if (!"doctor".equals(session.getAttribute("role"))) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
                return;
            }
            
            int doctorId = findDoctorIdByUsername(username);
            if (doctorId == -1) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Doctor profile not found\"}");
                return;
            }
            
            // Verify this appointment belongs to this doctor
            Appointment appointment = appointmentDAO.findById(appointmentId);
            if (appointment == null || appointment.getDoctorId() != doctorId) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied - appointment not found or not yours\"}");
                return;
            }
            
            // Update appointment status
            appointment.setStatus(newStatus);
            if (notes != null && !notes.trim().isEmpty()) {
                appointment.setReason(notes);
            }
            
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                resp.getWriter().write("{\"success\": true, \"message\": \"Appointment status updated successfully to " + newStatus + "\"}");
            } else {
                resp.getWriter().write("{\"success\": false, \"message\": \"Failed to update appointment status\"}");
            }
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error updating appointment status: " + e.getMessage() + "\"}");
        }
    }

    private int findDoctorIdByUsername(String username) {
        try {
            DoctorDAO doctorDAO = new DoctorDAO();
            
            // Handle special cases first
            if ("dr 2".equals(username)) {
                return 1; // Krish Kumar
            }
            
            // Find doctor by username - handle multiple formats
            String doctorName = username;
            
            // If username contains underscore, extract the name part (new format: name_timestamp)
            if (username.contains("_")) {
                doctorName = username.split("_")[0];
            }
            
            // Remove common prefixes like "dr." from username
            if (doctorName.toLowerCase().startsWith("dr.")) {
                doctorName = doctorName.substring(3).trim();
            }
            
            // Clean up the username - remove extra spaces and normalize
            doctorName = doctorName.trim().replaceAll("\\s+", " ");
            
            // Find doctor by name (case-insensitive)
            List<Doctor> doctors = doctorDAO.findAll();
            
            for (Doctor doctor : doctors) {
                // Try exact match first
                if (doctor.getName().toLowerCase().equals(doctorName.toLowerCase())) {
                    return doctor.getId();
                }
                
                // Try matching the username part after "dr_" to the doctor's first name
                if (username.startsWith("dr_")) {
                    String namePart = username.substring(3); // Remove "dr_"
                    String doctorFirstName = doctor.getName().split("\\s+")[1]; // Get first name after "Dr."
                    if (namePart.toLowerCase().equals(doctorFirstName.toLowerCase())) {
                        return doctor.getId();
                    }
                }
                
                // Try partial match only if username is not just "dr"
                if (!"dr".equals(doctorName.toLowerCase()) && 
                    (doctor.getName().toLowerCase().contains(doctorName.toLowerCase()) || 
                     doctorName.toLowerCase().contains(doctor.getName().toLowerCase()))) {
                    return doctor.getId();
                }
            }
            
            // If not found by name, return -1
            return -1;
        } catch (Exception e) {
            // Error logged
            return -1;
        }
    }

    // Helper class to combine appointment and patient data
    public static class AppointmentWithPatient {
        private Appointment appointment;
        private Patient patient;
        
        public AppointmentWithPatient(Appointment appointment, Patient patient) {
            this.appointment = appointment;
            this.patient = patient;
        }
        
        public Appointment getAppointment() { return appointment; }
        public Patient getPatient() { return patient; }
        
        // Convenience methods
        public int getId() { return appointment.getId(); }
        public String getTime() { return appointment.getAppointmentTime().toString(); }
        public String getDate() { return appointment.getAppointmentDate().toString(); }
        public String getStatus() { return appointment.getStatus(); }
        public String getReason() { return appointment.getReason(); }
        public String getPatientName() { return patient.getName(); }
        public int getPatientAge() { return patient.getAge(); }
        public String getPatientGender() { return patient.getGender(); }
        public String getPatientContact() { return patient.getContact(); }
        public String getPatientAddress() { return patient.getAddress(); }
    }
}
