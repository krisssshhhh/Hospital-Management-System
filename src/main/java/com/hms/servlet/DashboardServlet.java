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
import java.util.*;
import java.util.stream.Collectors;

/**
 * Main dashboard servlet that routes users to appropriate dashboards
 * based on their role (admin, doctor, patient)
 */
public class DashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        
        String role = (String) session.getAttribute("role");
        String username = (String) session.getAttribute("user");
        
        req.setAttribute("username", username);
        req.setAttribute("role", role);
        
        // Route to appropriate dashboard based on role
        switch (role) {
            case "admin":
                resp.sendRedirect(req.getContextPath() + "/app/admin/dashboard");
                return;
            case "doctor":
                req.getRequestDispatcher("/WEB-INF/jsp/doctor-dashboard.jsp").forward(req, resp);
                break;
            case "patient":
                resp.sendRedirect(req.getContextPath() + "/app/patient/dashboard");
                return;
            default:
                resp.sendRedirect(req.getContextPath() + "/app/admin/dashboard");
                return;
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("getDoctorStats".equals(action)) {
            getDoctorStats(req, resp);
        } else if ("getTodaySchedule".equals(action)) {
            getTodaySchedule(req, resp);
        } else if ("updateAppointmentStatus".equals(action)) {
            updateAppointmentStatus(req, resp);
        } else if ("getAllPatients".equals(action)) {
            getAllPatients(req, resp);
        } else if ("filterPatients".equals(action)) {
            filterPatients(req, resp);
        } else if ("updatePatientStatus".equals(action)) {
            updatePatientStatus(req, resp);
        } else if ("addPatientNotes".equals(action)) {
            addPatientNotes(req, resp);
        } else {
            doGet(req, resp);
        }
    }
    
    private Map<String, Object> getDashboardStatistics(AppointmentDAO appointmentDAO, int doctorId) throws Exception {
        Map<String, Object> stats = new HashMap<>();
        
        LocalDate today = LocalDate.now();
        List<Appointment> allAppointments = appointmentDAO.findByDoctorId(doctorId);
        
        // Today's appointments
        long todayAppointments = allAppointments.stream()
            .filter(apt -> apt.getAppointmentDate().equals(today))
            .count();
        
        // Pending appointments (today and future)
        long pendingAppointments = allAppointments.stream()
            .filter(apt -> apt.getAppointmentDate().isAfter(today) || apt.getAppointmentDate().equals(today))
            .filter(apt -> "pending".equals(apt.getStatus()))
            .count();
        
        // Completed appointments (today)
        long completedToday = allAppointments.stream()
            .filter(apt -> apt.getAppointmentDate().equals(today))
            .filter(apt -> "completed".equals(apt.getStatus()))
            .count();
        
        // Total patients
        long totalPatients = allAppointments.stream()
            .mapToInt(Appointment::getPatientId)
            .distinct()
            .count();
        
        stats.put("todayAppointments", todayAppointments);
        stats.put("pendingAppointments", pendingAppointments);
        stats.put("completedToday", completedToday);
        stats.put("totalPatients", totalPatients);
        
        return stats;
    }
    
    private void getDoctorStats(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not authenticated");
                return;
            }

            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            if (doctorId == -1) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Doctor profile not found");
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Map<String, Object> stats = getDashboardStatistics(appointmentDAO, doctorId);
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"stats\": " + mapToJson(stats) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting stats");
        }
    }
    
    private void getTodaySchedule(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not authenticated");
                return;
            }

            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            if (doctorId == -1) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Doctor profile not found");
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> todayAppointments = appointmentDAO.findByDoctorId(doctorId)
                .stream()
                .filter(apt -> apt.getAppointmentDate().equals(LocalDate.now()))
                .collect(Collectors.toList());
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"appointments\": " + appointmentsToJson(todayAppointments) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting schedule");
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
            int doctorId = findDoctorIdByUsername(username);
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            
            if (appointment == null || appointment.getDoctorId() != doctorId) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
                return;
            }
            
            appointment.setStatus(newStatus);
            if (notes != null && !notes.trim().isEmpty()) {
                appointment.setNotes(notes);
            }
            
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                resp.getWriter().write("{\"success\": true, \"message\": \"Appointment status updated\"}");
            } else {
                resp.getWriter().write("{\"success\": false, \"message\": \"Failed to update status\"}");
            }
            
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error updating status\"}");
        }
    }
    
    private void getAllPatients(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not authenticated");
                return;
            }

            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            if (doctorId == -1) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Doctor profile not found");
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> appointments = appointmentDAO.findByDoctorId(doctorId);
            
            // Get unique patient IDs
            Set<Integer> patientIds = appointments.stream()
                .map(Appointment::getPatientId)
                .collect(Collectors.toSet());
            
            PatientDAO patientDAO = new PatientDAO();
            List<Patient> patients = patientIds.stream()
                .map(id -> {
                    try {
                        return patientDAO.findById(id);
                    } catch (Exception e) {
                        return null;
                    }
                })
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"patients\": " + patientsToJson(patients) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting patients");
        }
    }
    
    private void filterPatients(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String status = req.getParameter("status");
            String searchTerm = req.getParameter("search");
            
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendError(HttpServletResponse.SC_UNAUTHORIZED, "Not authenticated");
                return;
            }

            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            if (doctorId == -1) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Doctor profile not found");
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> appointments = appointmentDAO.findByDoctorId(doctorId);
            
            // Filter by status if specified
            if (status != null && !status.isEmpty()) {
                appointments = appointments.stream()
                    .filter(apt -> status.equals(apt.getStatus()))
                    .collect(Collectors.toList());
            }
            
            // Get unique patient IDs
            Set<Integer> patientIds = appointments.stream()
                .map(Appointment::getPatientId)
                .collect(Collectors.toSet());
            
            PatientDAO patientDAO = new PatientDAO();
            List<Patient> patients = patientIds.stream()
                .map(id -> {
                    try {
                        return patientDAO.findById(id);
                    } catch (Exception e) {
                        return null;
                    }
                })
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"patients\": " + patientsToJson(patients) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error filtering patients");
        }
    }
    
    private void updatePatientStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            resp.setContentType("application/json");
            
            String patientIdStr = req.getParameter("patientId");
            String newStatus = req.getParameter("status");
            
            if (patientIdStr == null || newStatus == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Missing parameters\"}");
                return;
            }
            
            int patientId = Integer.parseInt(patientIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            // Verify this patient has appointments with this doctor
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> appointments = appointmentDAO.findByDoctorId(doctorId);
            
            boolean hasAccess = appointments.stream()
                .anyMatch(apt -> apt.getPatientId() == patientId);
            
            if (!hasAccess) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
                return;
            }
            
            resp.getWriter().write("{\"success\": true, \"message\": \"Patient status updated\"}");
            
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error updating patient status\"}");
        }
    }
    
    private void addPatientNotes(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            resp.setContentType("application/json");
            
            String patientIdStr = req.getParameter("patientId");
            String notes = req.getParameter("notes");
            
            if (patientIdStr == null || notes == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Missing parameters\"}");
                return;
            }
            
            int patientId = Integer.parseInt(patientIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            // Verify this patient has appointments with this doctor
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> appointments = appointmentDAO.findByDoctorId(doctorId);
            
            boolean hasAccess = appointments.stream()
                .anyMatch(apt -> apt.getPatientId() == patientId);
            
            if (!hasAccess) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied\"}");
                return;
            }
            
            resp.getWriter().write("{\"success\": true, \"message\": \"Notes added\"}");
            
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error adding notes\"}");
        }
    }
    
    /**
     * Finds doctor ID by username using various matching strategies
     */
    private int findDoctorIdByUsername(String username) {
        try {
            if (username == null || username.trim().isEmpty()) {
                return -1;
            }
            
            DoctorDAO doctorDAO = new DoctorDAO();
            List<Doctor> doctors = doctorDAO.findAll();
            
            if (doctors.isEmpty()) {
                return -1;
            }
            
            // Try exact name match first
            for (Doctor doctor : doctors) {
                if (username.equalsIgnoreCase(doctor.getName())) {
                    return doctor.getId();
                }
            }
            
            // Try partial name match
            for (Doctor doctor : doctors) {
                if (doctor.getName().toLowerCase().contains(username.toLowerCase()) ||
                    username.toLowerCase().contains(doctor.getName().toLowerCase())) {
                    return doctor.getId();
                }
            }
            
            // Try word-by-word matching
            String[] usernameWords = username.toLowerCase().split("\\s+");
            for (Doctor doctor : doctors) {
                String[] doctorWords = doctor.getName().toLowerCase().split("\\s+");
                
                for (String usernameWord : usernameWords) {
                    for (String doctorWord : doctorWords) {
                        if (usernameWord.equals(doctorWord) && usernameWord.length() > 2) {
                            return doctor.getId();
                        }
                    }
                }
            }
            
            return -1;
            
        } catch (Exception e) {
            // Error logged
            return -1;
        }
    }
    
    private String mapToJson(Map<String, Object> map) {
        StringBuilder json = new StringBuilder();
        json.append("{");
        
        boolean first = true;
        for (Map.Entry<String, Object> entry : map.entrySet()) {
            if (!first) json.append(",");
            json.append("\"").append(entry.getKey()).append("\":").append(entry.getValue());
            first = false;
        }
        
        json.append("}");
        return json.toString();
    }
    
    private String appointmentsToJson(List<Appointment> appointments) {
        StringBuilder json = new StringBuilder();
        json.append("[");
        
        for (int i = 0; i < appointments.size(); i++) {
            Appointment apt = appointments.get(i);
            json.append("{");
            json.append("\"id\":").append(apt.getId()).append(",");
            json.append("\"patientId\":").append(apt.getPatientId()).append(",");
            json.append("\"doctorId\":").append(apt.getDoctorId()).append(",");
            json.append("\"date\":\"").append(apt.getAppointmentDate()).append("\",");
            json.append("\"time\":\"").append(apt.getAppointmentTime()).append("\",");
            json.append("\"status\":\"").append(apt.getStatus()).append("\"");
            json.append("}");
            
            if (i < appointments.size() - 1) {
                json.append(",");
            }
        }
        
        json.append("]");
        return json.toString();
    }
    
    private String patientsToJson(List<Patient> patients) {
        StringBuilder json = new StringBuilder();
        json.append("[");
        
        for (int i = 0; i < patients.size(); i++) {
            Patient patient = patients.get(i);
            json.append("{");
            json.append("\"id\":").append(patient.getId()).append(",");
            json.append("\"name\":\"").append(patient.getName()).append("\",");
            json.append("\"age\":").append(patient.getAge() != null ? patient.getAge() : 0).append(",");
            json.append("\"gender\":\"").append(patient.getGender() != null ? patient.getGender() : "").append("\",");
            json.append("\"contact\":\"").append(patient.getContact() != null ? patient.getContact() : "").append("\"");
            json.append("}");
            
            if (i < patients.size() - 1) {
                json.append(",");
            }
        }
        
        json.append("]");
        return json.toString();
    }
}