package com.hms.servlet;

import com.hms.dao.AppointmentDAO;
import com.hms.dao.DoctorDAO;
import com.hms.dao.PatientDAO;
import com.hms.model.Appointment;
import com.hms.model.Doctor;
import com.hms.model.Patient;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.ArrayList;

public class PatientAppointmentServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;
    private DoctorDAO doctorDAO;
    private PatientDAO patientDAO;

    @Override
    public void init() throws ServletException {
        appointmentDAO = new AppointmentDAO();
        doctorDAO = new DoctorDAO();
        patientDAO = new PatientDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("book".equals(action)) {
            showBookingForm(req, resp);
        } else if ("view".equals(action)) {
            viewAppointment(req, resp);
        } else if ("cancel".equals(action)) {
            cancelAppointment(req, resp);
        } else if ("modify".equals(action)) {
            showModifyForm(req, resp);
        } else {
            listPatientAppointments(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("book".equals(action)) {
            bookAppointment(req, resp);
        } else if ("modify".equals(action)) {
            modifyAppointment(req, resp);
        } else {
            bookAppointment(req, resp); // Default action
        }
    }

    private void listPatientAppointments(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            // Find the patient ID that corresponds to this user
            int patientId = findPatientIdByUserId(req, userId);
            if (patientId == -1) {
                req.setAttribute("error", "Patient profile not found. Please contact administrator.");
                req.setAttribute("appointments", new ArrayList<>());
                req.setAttribute("patientId", userId);
                req.getRequestDispatcher("/WEB-INF/jsp/patient-appointments.jsp").forward(req, resp);
                return;
            }
            
            List<Appointment> appointments = appointmentDAO.findByPatientId(patientId);
            
            req.setAttribute("appointments", appointments);
            req.setAttribute("patientId", patientId);
            
            // Get available doctors for booking
            List<Doctor> doctors = doctorDAO.findAll();
            req.setAttribute("doctors", doctors);
            
            req.getRequestDispatcher("/WEB-INF/jsp/patient-appointments.jsp").forward(req, resp);
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading appointments: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/jsp/patient-appointments.jsp").forward(req, resp);
        }
    }

    private void showBookingForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            List<Doctor> doctors = doctorDAO.findAll();
            req.setAttribute("doctors", doctors);
            req.setAttribute("showBookingForm", true);
            listPatientAppointments(req, resp);
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading booking form: " + e.getMessage());
            listPatientAppointments(req, resp);
        }
    }

    private void bookAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            // Find the patient ID that corresponds to this user
            int patientId = findPatientIdByUserId(req, userId);
            if (patientId == -1) {
                req.setAttribute("error", "Patient profile not found. Please contact administrator.");
                showBookingForm(req, resp);
                return;
            }
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            String appointmentDate = req.getParameter("appointmentDate");
            String appointmentTime = req.getParameter("appointmentTime");
            String reason = req.getParameter("reason");

            // Validation
            if (appointmentDate == null || appointmentDate.trim().isEmpty()) {
                req.setAttribute("error", "Appointment date is required");
                showBookingForm(req, resp);
                return;
            }

            if (appointmentTime == null || appointmentTime.trim().isEmpty()) {
                req.setAttribute("error", "Appointment time is required");
                showBookingForm(req, resp);
                return;
            }

            // Parse date and time
            LocalDate date = LocalDate.parse(appointmentDate);
            LocalTime time = LocalTime.parse(appointmentTime);

            // Check if appointment time is in the future
            if (date.isBefore(LocalDate.now()) || (date.isEqual(LocalDate.now()) && time.isBefore(LocalTime.now()))) {
                req.setAttribute("error", "Appointment time must be in the future");
                showBookingForm(req, resp);
                return;
            }

            // Check if doctor is available at that time
            if (appointmentDAO.isDoctorAvailable(doctorId, date, time)) {
                Appointment appointment = new Appointment();
                appointment.setPatientId(patientId);
                appointment.setDoctorId(doctorId);
                appointment.setAppointmentDate(date);
                appointment.setAppointmentTime(time);
                appointment.setStatus("pending");
                appointment.setReason(reason != null ? reason.trim() : "");

                boolean success = appointmentDAO.createAppointment(appointment);
                if (success) {
                    req.setAttribute("success", "Appointment booked successfully! Please wait for doctor confirmation.");
                } else {
                    req.setAttribute("error", "Failed to book appointment. Please try again.");
                }
            } else {
                req.setAttribute("error", "Doctor is not available at the selected time. Please choose another time.");
            }

            resp.sendRedirect(req.getContextPath() + "/app/patient/appointments");
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error booking appointment: " + e.getMessage());
            showBookingForm(req, resp);
        }
    }

    private void viewAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentId = req.getParameter("id");
            if (appointmentId == null || appointmentId.trim().isEmpty()) {
                req.setAttribute("error", "Appointment ID is required");
                listPatientAppointments(req, resp);
                return;
            }

            int id = Integer.parseInt(appointmentId);
            Appointment appointment = appointmentDAO.findById(id);
            
            if (appointment != null) {
                // Verify the appointment belongs to the logged-in patient
                HttpSession session = req.getSession(false);
                int patientId = (Integer) session.getAttribute("userId");
                
                if (appointment.getPatientId() == patientId) {
                    req.setAttribute("appointment", appointment);
                    req.setAttribute("viewMode", true);
                    
                    // Get doctor and patient details
                    Doctor doctor = doctorDAO.findById(appointment.getDoctorId());
                    Patient patient = patientDAO.findById(appointment.getPatientId());
                    req.setAttribute("doctor", doctor);
                    req.setAttribute("patient", patient);
                    
                    listPatientAppointments(req, resp);
                } else {
                    req.setAttribute("error", "You can only view your own appointments");
                    listPatientAppointments(req, resp);
                }
            } else {
                req.setAttribute("error", "Appointment not found");
                listPatientAppointments(req, resp);
            }
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading appointment: " + e.getMessage());
            listPatientAppointments(req, resp);
        }
    }

    private void showModifyForm(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentId = req.getParameter("id");
            if (appointmentId == null || appointmentId.trim().isEmpty()) {
                req.setAttribute("error", "Appointment ID is required");
                listPatientAppointments(req, resp);
                return;
            }

            int id = Integer.parseInt(appointmentId);
            Appointment appointment = appointmentDAO.findById(id);
            
            if (appointment != null) {
                // Verify the appointment belongs to the logged-in patient
                HttpSession session = req.getSession(false);
                int patientId = (Integer) session.getAttribute("userId");
                
                if (appointment.getPatientId() == patientId) {
                    if ("confirmed".equals(appointment.getStatus()) || "pending".equals(appointment.getStatus())) {
                        req.setAttribute("appointment", appointment);
                        req.setAttribute("modifyMode", true);
                        
                        // Get available doctors for modification
                        List<Doctor> doctors = doctorDAO.findAll();
                        req.setAttribute("doctors", doctors);
                        
                        listPatientAppointments(req, resp);
                    } else {
                        req.setAttribute("error", "Only pending or confirmed appointments can be modified");
                        listPatientAppointments(req, resp);
                    }
                } else {
                    req.setAttribute("error", "You can only modify your own appointments");
                    listPatientAppointments(req, resp);
                }
            } else {
                req.setAttribute("error", "Appointment not found");
                listPatientAppointments(req, resp);
            }
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading appointment: " + e.getMessage());
            listPatientAppointments(req, resp);
        }
    }

    private void modifyAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentId = req.getParameter("appointmentId");
            if (appointmentId == null || appointmentId.trim().isEmpty()) {
                req.setAttribute("error", "Appointment ID is required");
                listPatientAppointments(req, resp);
                return;
            }

            int id = Integer.parseInt(appointmentId);
            Appointment appointment = appointmentDAO.findById(id);
            
            if (appointment != null) {
                // Verify the appointment belongs to the logged-in patient
                HttpSession session = req.getSession(false);
                int patientId = (Integer) session.getAttribute("userId");
                
                if (appointment.getPatientId() == patientId) {
                    int doctorId = Integer.parseInt(req.getParameter("doctorId"));
                    String appointmentDate = req.getParameter("appointmentDate");
                    String appointmentTime = req.getParameter("appointmentTime");
                    String reason = req.getParameter("reason");

                    // Parse date and time
                    LocalDate date = LocalDate.parse(appointmentDate);
                    LocalTime time = LocalTime.parse(appointmentTime);

                    // Check if appointment time is in the future
                    if (date.isBefore(LocalDate.now()) || (date.isEqual(LocalDate.now()) && time.isBefore(LocalTime.now()))) {
                        req.setAttribute("error", "Appointment time must be in the future");
                        showModifyForm(req, resp);
                        return;
                    }

                    // Check if doctor is available at that time (excluding current appointment)
                    if (appointmentDAO.isDoctorAvailable(doctorId, date, time, id)) {
                        appointment.setDoctorId(doctorId);
                        appointment.setAppointmentDate(date);
                        appointment.setAppointmentTime(time);
                        appointment.setReason(reason != null ? reason.trim() : "");
                        appointment.setStatus("pending"); // Reset to pending for modification

                        boolean success = appointmentDAO.updateAppointment(appointment);
                        if (success) {
                            req.setAttribute("success", "Appointment modified successfully! Please wait for doctor confirmation.");
                        } else {
                            req.setAttribute("error", "Failed to modify appointment. Please try again.");
                        }
                    } else {
                        req.setAttribute("error", "Doctor is not available at the selected time. Please choose another time.");
                    }
                } else {
                    req.setAttribute("error", "You can only modify your own appointments");
                }
            } else {
                req.setAttribute("error", "Appointment not found");
            }

            resp.sendRedirect(req.getContextPath() + "/app/patient/appointments");
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error modifying appointment: " + e.getMessage());
            showModifyForm(req, resp);
        }
    }

    private void cancelAppointment(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String appointmentId = req.getParameter("id");
            if (appointmentId == null || appointmentId.trim().isEmpty()) {
                req.setAttribute("error", "Appointment ID is required");
                listPatientAppointments(req, resp);
                return;
            }

            int id = Integer.parseInt(appointmentId);
            Appointment appointment = appointmentDAO.findById(id);
            
            if (appointment != null) {
                // Verify the appointment belongs to the logged-in patient
                HttpSession session = req.getSession(false);
                int patientId = (Integer) session.getAttribute("userId");
                
                if (appointment.getPatientId() == patientId) {
                    if ("pending".equals(appointment.getStatus()) || "confirmed".equals(appointment.getStatus())) {
                        boolean success = appointmentDAO.cancelAppointment(id);
                        if (success) {
                            req.setAttribute("success", "Appointment cancelled successfully!");
                        } else {
                            req.setAttribute("error", "Failed to cancel appointment. Please try again.");
                        }
                    } else {
                        req.setAttribute("error", "Only pending or confirmed appointments can be cancelled");
                    }
                } else {
                    req.setAttribute("error", "You can only cancel your own appointments");
                }
            } else {
                req.setAttribute("error", "Appointment not found");
            }

            resp.sendRedirect(req.getContextPath() + "/app/patient/appointments");
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error cancelling appointment: " + e.getMessage());
            listPatientAppointments(req, resp);
        }
    }
    
    private int findPatientIdByUserId(HttpServletRequest req, int userId) {
        try {
            PatientDAO patientDAO = new PatientDAO();
            
            // Use the direct user_id relationship from the patients table
            // This is much more reliable than name matching
            List<Patient> patients = patientDAO.findAll();
            for (Patient patient : patients) {
                if (patient.getUserId() == userId) {
                    return patient.getId();
                }
            }
            
            // If not found, return -1
            return -1;
        } catch (Exception e) {
            // Error logged
            return -1;
        }
    }
}
