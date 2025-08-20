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
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

public class EnhancedAppointmentServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        
        String role = (String) session.getAttribute("role");
        if (!"admin".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied. Admin access required.");
            return;
        }
        
        String action = req.getParameter("action");
        
        try {
            if ("delete".equals(action)) {
                deleteAppointment(req, resp);
                return;
            } else if ("status".equals(action)) {
                updateAppointmentStatus(req, resp);
                return;
            } else if ("reschedule".equals(action)) {
                showRescheduleForm(req, resp);
                return;
            }
            
            // Default: show appointments list
            listAppointments(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error: " + e.getMessage());
            listAppointments(req, resp);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        try {
            if ("add".equals(action)) {
                addAppointment(req, resp);
            } else if ("update".equals(action)) {
                updateAppointment(req, resp);
            } else if ("reschedule".equals(action)) {
                rescheduleAppointment(req, resp);
            } else {
                // Default action
                addAppointment(req, resp);
            }
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error: " + e.getMessage());
            listAppointments(req, resp);
        }
    }
    
    private void updateAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            int patientId = Integer.parseInt(req.getParameter("patientId"));
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            LocalDate appointmentDate = LocalDate.parse(req.getParameter("appointmentDate"));
            LocalTime appointmentTime = LocalTime.parse(req.getParameter("appointmentTime"));
            String reason = req.getParameter("reason");
            String priority = req.getParameter("priority");
            
            Appointment appointment = new Appointment();
            appointment.setId(id);
            appointment.setPatientId(patientId);
            appointment.setDoctorId(doctorId);
            appointment.setAppointmentDate(appointmentDate);
            appointment.setAppointmentTime(appointmentTime);
            appointment.setStatus("confirmed");
            appointment.setReason(reason);
            appointment.setPriority(priority != null ? priority : "normal");
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                req.setAttribute("success", "Appointment updated successfully!");
            } else {
                req.setAttribute("error", "Failed to update appointment");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error updating appointment: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
    
    private void listAppointments(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            PatientDAO patientDAO = new PatientDAO();
            DoctorDAO doctorDAO = new DoctorDAO();
            
            List<Appointment> appointments = appointmentDAO.findAll();
            List<Patient> patients = patientDAO.findAll();
            List<Doctor> doctors = doctorDAO.findAll();
            
            // Create maps for quick lookup
            Map<Integer, Patient> patientMap = new HashMap<>();
            Map<Integer, Doctor> doctorMap = new HashMap<>();
            
            for (Patient patient : patients) {
                patientMap.put(patient.getId(), patient);
            }
            
            for (Doctor doctor : doctors) {
                doctorMap.put(doctor.getId(), doctor);
            }
            
            // Add patient and doctor names to appointments
            for (Appointment appointment : appointments) {
                Patient patient = patientMap.get(appointment.getPatientId());
                Doctor doctor = doctorMap.get(appointment.getDoctorId());
                
                if (patient != null) {
                    appointment.setPatientName(patient.getName());
                }
                if (doctor != null) {
                    appointment.setDoctorName(doctor.getName());
                }
            }
            
            req.setAttribute("appointments", appointments);
            req.setAttribute("patients", patients);
            req.setAttribute("doctors", doctors);
            req.setAttribute("username", req.getSession().getAttribute("user"));
            req.setAttribute("role", req.getSession().getAttribute("role"));
            
            req.getRequestDispatcher("/WEB-INF/jsp/enhanced-appointments.jsp").forward(req, resp);
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading appointments: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/enhanced-appointments.jsp").forward(req, resp);
        }
    }
    
    private void addAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int patientId = Integer.parseInt(req.getParameter("patientId"));
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            LocalDate appointmentDate = LocalDate.parse(req.getParameter("appointmentDate"));
            LocalTime appointmentTime = LocalTime.parse(req.getParameter("appointmentTime"));
            String reason = req.getParameter("reason");
            String priority = req.getParameter("priority");
            
            Appointment appointment = new Appointment();
            appointment.setPatientId(patientId);
            appointment.setDoctorId(doctorId);
            appointment.setAppointmentDate(appointmentDate);
            appointment.setAppointmentTime(appointmentTime);
            appointment.setStatus("pending");
            appointment.setReason(reason);
            appointment.setPriority(priority != null ? priority : "normal");
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            boolean success = appointmentDAO.save(appointment);
            
            if (success) {
                req.setAttribute("success", "Appointment scheduled successfully!");
            } else {
                req.setAttribute("error", "Failed to schedule appointment");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error scheduling appointment: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
    
    private void updateAppointmentStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            String status = req.getParameter("value");
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            boolean success = appointmentDAO.updateStatus(id, status);
            
            if (success) {
                req.setAttribute("success", "Appointment status updated successfully!");
            } else {
                req.setAttribute("error", "Failed to update appointment status");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error updating appointment status: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
    
    private void deleteAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            boolean success = appointmentDAO.delete(id);
            
            if (success) {
                req.setAttribute("success", "Appointment deleted successfully!");
            } else {
                req.setAttribute("error", "Failed to delete appointment");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error deleting appointment: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
    
    private void showRescheduleForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            PatientDAO patientDAO = new PatientDAO();
            DoctorDAO doctorDAO = new DoctorDAO();
            
            Appointment appointment = appointmentDAO.findById(id);
            List<Patient> patients = patientDAO.findAll();
            List<Doctor> doctors = doctorDAO.findAll();
            
            if (appointment != null) {
                req.setAttribute("appointment", appointment);
                req.setAttribute("patients", patients);
                req.setAttribute("doctors", doctors);
                req.setAttribute("editMode", true);
                req.setAttribute("username", req.getSession().getAttribute("user"));
                req.setAttribute("role", req.getSession().getAttribute("role"));
                
                req.getRequestDispatcher("/WEB-INF/jsp/enhanced-appointments.jsp").forward(req, resp);
            } else {
                req.setAttribute("error", "Appointment not found");
                resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            }
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading appointment: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
    
    private void rescheduleAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            int patientId = Integer.parseInt(req.getParameter("patientId"));
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            LocalDate appointmentDate = LocalDate.parse(req.getParameter("appointmentDate"));
            LocalTime appointmentTime = LocalTime.parse(req.getParameter("appointmentTime"));
            String reason = req.getParameter("reason");
            
            Appointment appointment = new Appointment();
            appointment.setId(id);
            appointment.setPatientId(patientId);
            appointment.setDoctorId(doctorId);
            appointment.setAppointmentDate(appointmentDate);
            appointment.setAppointmentTime(appointmentTime);
            appointment.setStatus("confirmed"); // Reset to confirmed when rescheduled
            appointment.setReason(reason);
            
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            boolean success = appointmentDAO.updateAppointment(appointment);
            
            if (success) {
                req.setAttribute("success", "Appointment rescheduled successfully!");
            } else {
                req.setAttribute("error", "Failed to reschedule appointment");
            }
            
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
            
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error rescheduling appointment: " + e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/app/admin/appointments");
        }
    }
}
