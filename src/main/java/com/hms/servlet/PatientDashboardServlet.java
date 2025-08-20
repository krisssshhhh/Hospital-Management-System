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

/**
 * Handles patient dashboard functionality including appointment management
 */
public class PatientDashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("cancel".equals(action)) {
            cancelAppointment(req, resp);
        } else if ("reschedule".equals(action)) {
            rescheduleAppointment(req, resp);
        } else {
            showDashboard(req, resp);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("cancel".equals(action)) {
            cancelAppointment(req, resp);
        } else if ("reschedule".equals(action)) {
            rescheduleAppointment(req, resp);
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
            int patientId = findPatientIdByUsername(req);
            
            if (patientId == -1) {
                req.setAttribute("error", "Patient profile not found. Please contact administrator.");
                req.getRequestDispatcher("/WEB-INF/jsp/patient-dashboard.jsp").forward(req, resp);
                return;
            }

            // Get patient details
            PatientDAO patientDAO = new PatientDAO();
            Patient patient = patientDAO.findById(patientId);
            req.setAttribute("patient", patient);
            
            // Get upcoming appointments
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            List<Appointment> upcomingAppointments = appointmentDAO.findUpcomingByPatientId(patientId);
            req.setAttribute("upcomingAppointments", upcomingAppointments);
            
            // Get recent appointments
            List<Appointment> recentAppointments = appointmentDAO.findByPatientId(patientId);
            recentAppointments = recentAppointments.stream()
                .sorted((a1, a2) -> a2.getAppointmentDate().compareTo(a1.getAppointmentDate()))
                .limit(5)
                .collect(java.util.stream.Collectors.toList());
            req.setAttribute("recentAppointments", recentAppointments);
            
            // Get available doctors for booking
            DoctorDAO doctorDAO = new DoctorDAO();
            List<Doctor> doctors = doctorDAO.findAll();
            req.setAttribute("doctors", doctors);
            
            req.setAttribute("username", username);
            req.setAttribute("role", "patient");
            
            req.getRequestDispatcher("/WEB-INF/jsp/patient-dashboard.jsp").forward(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading dashboard: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/patient-dashboard.jsp").forward(req, resp);
        }
    }
    
    private void cancelAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentIdStr = req.getParameter("appointmentId");
            
            if (appointmentIdStr == null) {
                req.setAttribute("error", "Appointment ID is required");
                showDashboard(req, resp);
                return;
            }
            
            int appointmentId = Integer.parseInt(appointmentIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int patientId = findPatientIdByUsername(req);
            
            if (patientId == -1) {
                req.setAttribute("error", "Patient profile not found");
                showDashboard(req, resp);
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            
            if (appointment == null || appointment.getPatientId() != patientId) {
                req.setAttribute("error", "Appointment not found or access denied");
                showDashboard(req, resp);
                return;
            }
            
            if ("cancelled".equals(appointment.getStatus()) || "completed".equals(appointment.getStatus())) {
                req.setAttribute("error", "Cannot cancel " + appointment.getStatus() + " appointment");
                showDashboard(req, resp);
                return;
            }
            
            appointment.setStatus("cancelled");
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                req.setAttribute("success", "Appointment cancelled successfully");
            } else {
                req.setAttribute("error", "Failed to cancel appointment");
            }
            
            showDashboard(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error cancelling appointment: " + e.getMessage());
            showDashboard(req, resp);
        }
    }
    
    private void rescheduleAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentIdStr = req.getParameter("appointmentId");
            String newDate = req.getParameter("newDate");
            String newTime = req.getParameter("newTime");
            
            if (appointmentIdStr == null || newDate == null || newTime == null) {
                req.setAttribute("error", "All fields are required for rescheduling");
                showDashboard(req, resp);
                return;
            }
            
            int appointmentId = Integer.parseInt(appointmentIdStr);
            HttpSession session = req.getSession(false);
            String username = (String) session.getAttribute("user");
            int patientId = findPatientIdByUsername(req);
            
            if (patientId == -1) {
                req.setAttribute("error", "Patient profile not found");
                showDashboard(req, resp);
                return;
            }
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            Appointment appointment = appointmentDAO.findById(appointmentId);
            
            if (appointment == null || appointment.getPatientId() != patientId) {
                req.setAttribute("error", "Appointment not found or access denied");
                showDashboard(req, resp);
                return;
            }
            
            if ("cancelled".equals(appointment.getStatus()) || "completed".equals(appointment.getStatus())) {
                req.setAttribute("error", "Cannot reschedule " + appointment.getStatus() + " appointment");
                showDashboard(req, resp);
                return;
            }
            
            // Parse new date and time
            LocalDate newAppointmentDate = LocalDate.parse(newDate);
            java.time.LocalTime newAppointmentTime = java.time.LocalTime.parse(newTime);
            
            // Check if doctor is available at new time
            if (!appointmentDAO.isDoctorAvailable(appointment.getDoctorId(), newAppointmentDate, newAppointmentTime, appointmentId)) {
                req.setAttribute("error", "Doctor is not available at the selected time");
                showDashboard(req, resp);
                return;
            }
            
            appointment.setAppointmentDate(newAppointmentDate);
            appointment.setAppointmentTime(newAppointmentTime);
            appointment.setStatus("pending"); // Reset to pending for doctor approval
            
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                req.setAttribute("success", "Appointment rescheduled successfully");
            } else {
                req.setAttribute("error", "Failed to reschedule appointment");
            }
            
            showDashboard(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error rescheduling appointment: " + e.getMessage());
            showDashboard(req, resp);
        }
    }
    
    /**
     * Finds patient ID by username from session
     */
    private int findPatientIdByUsername(HttpServletRequest req) {
        try {
            HttpSession session = req.getSession(false);
            if (session == null) {
                return -1;
            }
            
            Integer userId = (Integer) session.getAttribute("userId");
            if (userId == null) {
                return -1;
            }
            
            PatientDAO patientDAO = new PatientDAO();
            List<Patient> patients = patientDAO.findAll();
            
            for (Patient patient : patients) {
                if (patient.getUserId() != null && patient.getUserId().equals(userId)) {
                    return patient.getId();
                }
            }
            
            return -1;
            
        } catch (Exception e) {
            // Error logged
            return -1;
        }
    }
}
