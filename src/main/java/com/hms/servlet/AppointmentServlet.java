package com.hms.servlet;

import com.hms.dao.AppointmentDAO;
import com.hms.dao.PatientDAO;
import com.hms.dao.DoctorDAO;
import com.hms.model.Appointment;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public class AppointmentServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            AppointmentDAO appointmentDAO = new AppointmentDAO();
            if ("status".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                String status = req.getParameter("value");
                appointmentDAO.updateStatus(id, status);
                resp.sendRedirect(req.getContextPath() + "/app/appointments");
                return;
            }
            List<com.hms.model.Appointment> list = appointmentDAO.findAll();
            PatientDAO pdao = new PatientDAO();
            DoctorDAO ddao = new DoctorDAO();
            req.setAttribute("appointments", list);
            req.setAttribute("patients", pdao.findAll());
            req.setAttribute("doctors", ddao.findAll());
            req.getRequestDispatcher("/WEB-INF/jsp/appointments.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            Appointment a = new Appointment();
            a.setPatientId(Integer.parseInt(req.getParameter("patientId")));
            a.setDoctorId(Integer.parseInt(req.getParameter("doctorId")));
            a.setAppointmentDate(LocalDate.parse(req.getParameter("appointmentDate")));
            a.setAppointmentTime(LocalTime.of(9, 0));
            a.setStatus("pending");
            new AppointmentDAO().save(a);
            resp.sendRedirect(req.getContextPath() + "/app/appointments");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}