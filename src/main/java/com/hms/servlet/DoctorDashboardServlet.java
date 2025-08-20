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
import java.time.LocalTime;
import java.util.*;

/**
 * Handles doctor dashboard functionality including patient management and appointments
 */
public class DoctorDashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("updateStatus".equals(action)) {
            updateAppointmentStatus(req, resp);
        } else if ("getStats".equals(action)) {
            getDashboardStats(req, resp);
        } else if ("getTodaySchedule".equals(action)) {
            getTodaySchedule(req, resp);
        } else if ("getRecentActivity".equals(action)) {
            getRecentActivity(req, resp);
        } else if ("getDashboardPatients".equals(action)) {
            getDashboardPatients(req, resp);
        } else {
            showDashboard(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("updateAppointmentStatus".equals(action)) {
            updateAppointmentStatus(req, resp);
        } else if ("rescheduleAppointment".equals(action)) {
            rescheduleAppointment(req, resp);
        } else if ("addAppointmentNotes".equals(action)) {
            addAppointmentNotes(req, resp);
        } else if ("updateStatus".equals(action)) {
            updateAppointmentStatus(req, resp);
        } else if ("addNotes".equals(action)) {
            addAppointmentNotes(req, resp);
        } else {
            showDashboard(req, resp);
        }
    }

    private void showDashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            if (doctorId == -1) {
                req.setAttribute("error", "Doctor profile not found. Please contact administrator.");
                req.getRequestDispatcher("/WEB-INF/jsp/doctor-dashboard.jsp").forward(req, resp);
                return;
            }

            // Get dashboard statistics
            Map<String, Object> stats = getDashboardStatistics(doctorId);
            req.setAttribute("stats", stats);
            
            // Get today's schedule
            List<Appointment> todaySchedule = getTodayAppointments(doctorId);
            req.setAttribute("todaySchedule", todaySchedule);
            
            // Get recent activity
            List<Appointment> recentActivity = getRecentActivity(doctorId);
            req.setAttribute("recentActivity", recentActivity);
            
            // Get all patients for this doctor to display names
            List<Patient> patients = getDoctorPatients(doctorId);
            req.setAttribute("patients", patients);
            
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading dashboard: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-dashboard.jsp").forward(req, resp);
        }
    }

    private Map<String, Object> getDashboardStatistics(int doctorId) throws Exception {
        Map<String, Object> stats = new HashMap<>();
        
        LocalDate today = LocalDate.now();
        
        // Get all appointments for this doctor
        AppointmentDAO appointmentDAO = new AppointmentDAO();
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
        
        // Total unique patients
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

    private List<Appointment> getTodayAppointments(int doctorId) throws Exception {
        AppointmentDAO appointmentDAO = new AppointmentDAO();
        List<Appointment> allAppointments = appointmentDAO.findByDoctorId(doctorId);
        
        return allAppointments.stream()
            .filter(apt -> apt.getAppointmentDate().equals(LocalDate.now()))
            .sorted((a1, a2) -> a1.getAppointmentTime().compareTo(a2.getAppointmentTime()))
            .collect(java.util.stream.Collectors.toList());
    }

    private List<Appointment> getRecentActivity(int doctorId) throws Exception {
        AppointmentDAO appointmentDAO = new AppointmentDAO();
        List<Appointment> allAppointments = appointmentDAO.findByDoctorId(doctorId);
        
        return allAppointments.stream()
            .sorted((a1, a2) -> a2.getAppointmentDate().compareTo(a1.getAppointmentDate()))
            .limit(5)
            .collect(java.util.stream.Collectors.toList());
    }

    private List<Patient> getDoctorPatients(int doctorId) throws Exception {
        AppointmentDAO appointmentDAO = new AppointmentDAO();
        List<Appointment> allAppointments = appointmentDAO.findByDoctorId(doctorId);
        Set<Integer> patientIds = allAppointments.stream()
            .map(Appointment::getPatientId)
            .collect(java.util.stream.Collectors.toSet());
        
        PatientDAO patientDAO = new PatientDAO();
        List<Patient> patients = new ArrayList<>();
        for (Integer patientId : patientIds) {
            Patient patient = patientDAO.findById(patientId);
            if (patient != null) {
                patients.add(patient);
            }
        }
        
        // Sort by name
        patients.sort((p1, p2) -> p1.getName().compareToIgnoreCase(p2.getName()));
        return patients;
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
            
            // Verify this appointment belongs to this doctor
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            if (appointment == null || appointment.getDoctorId() != doctorId) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied - appointment not found or not authorized\"}");
                return;
            }
            
            // Update appointment status
            appointment.setStatus(newStatus);
            if (notes != null && !notes.trim().isEmpty()) {
                appointment.setNotes(notes);
            }
            
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                resp.getWriter().write("{\"success\": true, \"message\": \"Appointment status updated successfully\"}");
            } else {
                resp.getWriter().write("{\"success\": false, \"message\": \"Failed to update appointment status\"}");
            }
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error updating appointment status: " + e.getMessage() + "\"}");
        }
    }

    private void rescheduleAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            resp.setContentType("application/json");
            
            String appointmentIdStr = req.getParameter("appointmentId");
            String newDate = req.getParameter("newDate");
            String newTime = req.getParameter("newTime");
            
            if (appointmentIdStr == null || newDate == null || newTime == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Missing required parameters\"}");
                return;
            }
            
            int appointmentId = Integer.parseInt(appointmentIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            // Verify this appointment belongs to this doctor
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            if (appointment == null || appointment.getDoctorId() != doctorId) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied - appointment not found or not authorized\"}");
                return;
            }
            
            // Parse and update appointment date and time
            try {
                LocalDate date = LocalDate.parse(newDate);
                LocalTime time = LocalTime.parse(newTime);
                
                appointment.setAppointmentDate(date);
                appointment.setAppointmentTime(time);
                
                boolean success = appointmentDAO.updateAppointment(appointment);
                
                if (success) {
                    resp.getWriter().write("{\"success\": true, \"message\": \"Appointment rescheduled successfully\"}");
                } else {
                    resp.getWriter().write("{\"success\": false, \"message\": \"Failed to reschedule appointment\"}");
                }
            } catch (Exception e) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Invalid date or time format\"}");
            }
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error rescheduling appointment: " + e.getMessage() + "\"}");
        }
    }

    private void addAppointmentNotes(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            resp.setContentType("application/json");
            
            String appointmentIdStr = req.getParameter("appointmentId");
            String notes = req.getParameter("notes");
            
            if (appointmentIdStr == null || notes == null) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Missing required parameters\"}");
                return;
            }
            
            int appointmentId = Integer.parseInt(appointmentIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int doctorId = findDoctorIdByUsername(username);
            
            // Verify this appointment belongs to this doctor
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            if (appointment == null || appointment.getDoctorId() != doctorId) {
                resp.getWriter().write("{\"success\": false, \"message\": \"Access denied - appointment not found or not authorized\"}");
                return;
            }
            
            // Update appointment notes
            appointment.setNotes(notes);
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                resp.getWriter().write("{\"success\": true, \"message\": \"Notes added successfully\"}");
            } else {
                resp.getWriter().write("{\"success\": false, \"message\": \"Failed to add notes\"}");
            }
        } catch (Exception e) {
            // Error logged
            resp.getWriter().write("{\"success\": false, \"message\": \"Error adding notes: " + e.getMessage() + "\"}");
        }
    }

    private void getDashboardStats(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
            
            Map<String, Object> stats = getDashboardStatistics(doctorId);
            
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
                .collect(java.util.stream.Collectors.toList());
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"appointments\": " + appointmentsToJson(todayAppointments) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting schedule");
        }
    }

    private void getRecentActivity(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
            List<Appointment> recentAppointments = appointmentDAO.findByDoctorId(doctorId)
                .stream()
                .sorted((a1, a2) -> a2.getAppointmentDate().compareTo(a1.getAppointmentDate()))
                .limit(5)
                .collect(java.util.stream.Collectors.toList());
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"appointments\": " + appointmentsToJson(recentAppointments) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting recent activity");
        }
    }

    private void getDashboardPatients(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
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
            
            List<Map<String, Object>> patients = getPatientsWithLatestStatus(doctorId);
            
            resp.setContentType("application/json");
            resp.getWriter().write("{\"success\": true, \"patients\": " + patientsToJson(patients) + "}");
            
        } catch (Exception e) {
            // Error logged
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error getting patients");
        }
    }

    private List<Map<String, Object>> getPatientsWithLatestStatus(int doctorId) throws Exception {
        List<Map<String, Object>> patients = new ArrayList<>();
        
        AppointmentDAO appointmentDAO = new AppointmentDAO();
        PatientDAO patientDAO = new PatientDAO();
        
        List<Appointment> appointments = appointmentDAO.findByDoctorId(doctorId);
        
        // Group by patient and get latest status
        Map<Integer, Appointment> latestAppointments = new HashMap<>();
        for (Appointment apt : appointments) {
            Appointment existing = latestAppointments.get(apt.getPatientId());
            if (existing == null || apt.getAppointmentDate().isAfter(existing.getAppointmentDate()) ||
                (apt.getAppointmentDate().equals(existing.getAppointmentDate()) && 
                 apt.getAppointmentTime().isAfter(existing.getAppointmentTime()))) {
                latestAppointments.put(apt.getPatientId(), apt);
            }
        }
        
        // Create patient data with status
        for (Map.Entry<Integer, Appointment> entry : latestAppointments.entrySet()) {
            int patientId = entry.getKey();
            Appointment apt = entry.getValue();
            Patient patient = patientDAO.findById(patientId);
            
            if (patient != null) {
                Map<String, Object> patientData = new HashMap<>();
                patientData.put("id", patient.getId());
                patientData.put("name", patient.getName());
                patientData.put("contact", patient.getContact());
                patientData.put("status", apt.getStatus());
                patientData.put("nextAppointment", apt.getAppointmentDate() + " " + apt.getAppointmentTime());
                patients.add(patientData);
            }
        }
        
        return patients;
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

    private String patientsToJson(List<Map<String, Object>> patients) {
        StringBuilder json = new StringBuilder();
        json.append("[");
        
        for (int i = 0; i < patients.size(); i++) {
            Map<String, Object> patient = patients.get(i);
            
            // Safely extract and escape values
            int id = (Integer) patient.get("id");
            String name = escapeJsonValue(patient.get("name"));
            String contact = escapeJsonValue(patient.get("contact"));
            String status = escapeJsonValue(patient.get("status"));
            String nextAppointment = escapeJsonValue(patient.get("nextAppointment"));
            
            // Build JSON object safely
            json.append("{");
            json.append("\"id\":").append(id).append(",");
            json.append("\"name\":\"").append(name).append("\",");
            json.append("\"contact\":\"").append(contact).append("\",");
            json.append("\"status\":\"").append(status).append("\",");
            json.append("\"nextAppointment\":\"").append(nextAppointment).append("\"");
            json.append("}");
            
            if (i < patients.size() - 1) {
                json.append(",");
            }
        }
        
        json.append("]");
        return json.toString();
    }

    private String escapeJsonValue(Object obj) {
        if (obj == null) {
            return "";
        }
        String str = obj.toString();
        
        // Escape all problematic characters for JSON
        return str.replace("\\", "\\\\")
                 .replace("\"", "\\\"")
                 .replace("\b", "\\b")
                 .replace("\f", "\\f")
                 .replace("\n", "\\n")
                 .replace("\r", "\\r")
                 .replace("\t", "\\t");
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
}
