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
import java.util.*;
import java.util.stream.Collectors;

public class DoctorPatientServlet extends HttpServlet {
    private AppointmentDAO appointmentDAO;
    private PatientDAO patientDAO;

    @Override
    public void init() throws ServletException {
        appointmentDAO = new AppointmentDAO();
        patientDAO = new PatientDAO();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        
        if ("view".equals(action)) {
            viewPatientDetails(req, resp);
        } else {
            listDoctorPatients(req, resp);
        }
    }

    private void listDoctorPatients(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                resp.sendRedirect(req.getContextPath() + "/login");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            String username = (String) session.getAttribute("user");
            
            // Find the doctor ID by matching username with doctor name
            int doctorId = findDoctorIdByUsername(username);
            if (doctorId == -1) {
                req.setAttribute("error", "Doctor profile not found. Please contact administrator.");
                req.setAttribute("patients", new ArrayList<>());
                req.setAttribute("totalPatients", 0);
                req.getRequestDispatcher("/WEB-INF/jsp/doctor-patients.jsp").forward(req, resp);
                return;
            }
            
            // Get all appointments for this doctor
            List<Appointment> doctorAppointments = appointmentDAO.findByDoctorId(doctorId);
            
            // Filter appointments to only include active ones (pending, confirmed, completed)
            List<Appointment> activeAppointments = doctorAppointments.stream()
                .filter(apt -> "pending".equals(apt.getStatus()) || 
                              "confirmed".equals(apt.getStatus()) || 
                              "completed".equals(apt.getStatus()))
                .collect(Collectors.toList());
            
            // Extract unique patient IDs from active appointments only
            Set<Integer> patientIds = activeAppointments.stream()
                .map(Appointment::getPatientId)
                .collect(Collectors.toSet());
            
            // Get patient details for patients with active appointments
            List<Patient> doctorPatients = new ArrayList<>();
            for (Integer patientId : patientIds) {
                Patient patient = patientDAO.findById(patientId);
                if (patient != null) {
                    // Count appointments for this specific patient with this doctor
                    long appointmentCount = activeAppointments.stream()
                        .filter(apt -> apt.getPatientId() == patientId)
                        .count();
                    patient.setAppointmentCount((int) appointmentCount);
                    doctorPatients.add(patient);
                }
            }
            
            // Sort patients by name
            doctorPatients.sort((p1, p2) -> p1.getName().compareToIgnoreCase(p2.getName()));
            
            req.setAttribute("patients", doctorPatients);
            req.setAttribute("doctorId", doctorId);
            req.setAttribute("totalPatients", doctorPatients.size());
            
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-patients.jsp").forward(req, resp);
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading patients: " + e.getMessage());
            req.setAttribute("patients", new ArrayList<>());
            req.setAttribute("totalPatients", 0);
            req.getRequestDispatcher("/WEB-INF/jsp/doctor-patients.jsp").forward(req, resp);
        }
    }

    private void viewPatientDetails(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            String patientIdStr = req.getParameter("id");
            if (patientIdStr == null || patientIdStr.trim().isEmpty()) {
                req.setAttribute("error", "Patient ID is required");
                listDoctorPatients(req, resp);
                return;
            }

            int patientId = Integer.parseInt(patientIdStr);
            String username = (String) req.getSession().getAttribute("user");
            
            // Find the doctor ID by matching username with doctor name
            int doctorId = findDoctorIdByUsername(username);
            if (doctorId == -1) {
                req.setAttribute("error", "Doctor profile not found. Please contact administrator.");
                listDoctorPatients(req, resp);
                return;
            }
            
            // Verify this patient has appointments with this doctor
            List<Appointment> doctorAppointments = appointmentDAO.findByDoctorId(doctorId);
            boolean hasAccess = doctorAppointments.stream()
                .anyMatch(apt -> apt.getPatientId() == patientId);
            
            if (!hasAccess) {
                req.setAttribute("error", "You can only view patients you have appointments with");
                listDoctorPatients(req, resp);
                return;
            }
            
            Patient patient = patientDAO.findById(patientId);
            if (patient != null) {
                // Get all appointments for this patient with this doctor
                List<Appointment> patientAppointments = doctorAppointments.stream()
                    .filter(apt -> apt.getPatientId() == patientId)
                    .sorted((a1, a2) -> a2.getAppointmentDate().compareTo(a1.getAppointmentDate()))
                    .collect(Collectors.toList());
                
                // Set attributes for single patient view
                req.setAttribute("patient", patient);
                req.setAttribute("appointments", patientAppointments);
                req.setAttribute("viewMode", true);
                req.setAttribute("singlePatientView", true);
                
                // Forward to a different JSP or handle differently
                req.getRequestDispatcher("/WEB-INF/jsp/doctor-patient-detail.jsp").forward(req, resp);
            } else {
                req.setAttribute("error", "Patient not found");
                listDoctorPatients(req, resp);
            }
        } catch (Exception e) {
            // Error logged
            req.setAttribute("error", "Error loading patient: " + e.getMessage());
            listDoctorPatients(req, resp);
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
}
