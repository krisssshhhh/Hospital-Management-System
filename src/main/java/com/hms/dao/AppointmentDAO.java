package com.hms.dao;

import com.hms.model.Appointment;
import com.hms.util.DBConnection;
import java.sql.*;
import java.sql.Date;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.*;

public class AppointmentDAO {
    public List<Appointment> findAll() throws SQLException {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT * FROM appointments ORDER BY appointment_date DESC, appointment_time ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Appointment a = map(rs);
                list.add(a);
            }
        }
        return list;
    }

    public List<Appointment> findByPatientId(int patientId) throws SQLException {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT * FROM appointments WHERE patient_id = ? ORDER BY appointment_date DESC, appointment_time ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Appointment a = map(rs);
                    list.add(a);
                }
            }
        }
        return list;
    }

    public List<Appointment> findUpcomingByPatientId(int patientId) throws SQLException {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT * FROM appointments WHERE patient_id = ? AND appointment_date >= CURDATE() AND status IN ('pending', 'confirmed') ORDER BY appointment_date ASC, appointment_time ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Appointment a = map(rs);
                    list.add(a);
                }
            }
        }
        return list;
    }

    public List<Appointment> findByDoctorId(int doctorId) throws SQLException {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT * FROM appointments WHERE doctor_id = ? ORDER BY appointment_date DESC, appointment_time ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Appointment a = map(rs);
                    list.add(a);
                }
            }
        }
        return list;
    }

    public Appointment findById(int id) throws SQLException {
        String sql = "SELECT * FROM appointments WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        }
        return null;
    }

    public boolean save(Appointment a) throws SQLException {
        String sql = "INSERT INTO appointments(patient_id, doctor_id, appointment_date, appointment_time, status, reason) VALUES(?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getPatientId());
            ps.setInt(2, a.getDoctorId());
            ps.setDate(3, java.sql.Date.valueOf(a.getAppointmentDate()));
            ps.setTime(4, java.sql.Time.valueOf(a.getAppointmentTime()));
            ps.setString(5, a.getStatus());
            ps.setString(6, a.getReason() != null ? a.getReason() : "");
            // ps.setString(7, a.getPriority() != null ? a.getPriority() : "normal"); // Temporarily disabled
            return ps.executeUpdate() == 1;
        }
    }

    public boolean createAppointment(Appointment a) throws SQLException {
        return save(a);
    }

    public boolean updateAppointment(Appointment a) throws SQLException {
        String sql = "UPDATE appointments SET patient_id=?, doctor_id=?, appointment_date=?, appointment_time=?, status=?, reason=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getPatientId());
            ps.setInt(2, a.getDoctorId());
            ps.setDate(3, java.sql.Date.valueOf(a.getAppointmentDate()));
            ps.setTime(4, java.sql.Time.valueOf(a.getAppointmentTime()));
            ps.setString(5, a.getStatus());
            ps.setString(6, a.getReason() != null ? a.getReason() : "");
            // ps.setString(7, a.getPriority() != null ? a.getPriority() : "normal"); // Temporarily disabled
            ps.setInt(7, a.getId());
            return ps.executeUpdate() == 1;
        }
    }

    public boolean updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE appointments SET status=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() == 1;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM appointments WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() == 1;
        }
    }

    public boolean cancelAppointment(int id) throws SQLException {
        return updateStatus(id, "cancelled");
    }

    public boolean isDoctorAvailable(int doctorId, LocalDate appointmentDate, LocalTime appointmentTime) throws SQLException {
        return isDoctorAvailable(doctorId, appointmentDate, appointmentTime, -1);
    }

    public boolean isDoctorAvailable(int doctorId, LocalDate appointmentDate, LocalTime appointmentTime, int excludeAppointmentId) throws SQLException {
        // Check if there are any conflicting appointments
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND status IN ('pending', 'confirmed')";
        if (excludeAppointmentId > 0) {
            sql += " AND id != ?";
        }
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, java.sql.Date.valueOf(appointmentDate));
            if (excludeAppointmentId > 0) {
                ps.setInt(3, excludeAppointmentId);
            }
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int count = rs.getInt(1);
                    // For now, assume doctor can handle multiple appointments per day
                    // In a real system, you'd check specific time slots
                    return count < 10; // Allow up to 10 appointments per day per doctor
                }
            }
        }
        return true;
    }

    private Appointment map(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        
        Date date = rs.getDate("appointment_date");
        if (date != null) a.setAppointmentDate(date.toLocalDate()); 
        else a.setAppointmentDate(LocalDate.now());
        
        Time time = rs.getTime("appointment_time");
        if (time != null) a.setAppointmentTime(time.toLocalTime()); 
        else a.setAppointmentTime(LocalTime.of(9, 0)); // Default to 9:00 AM
        
        a.setStatus(rs.getString("status"));
        a.setReason(rs.getString("reason"));
        // a.setPriority(rs.getString("priority") != null ? rs.getString("priority") : "normal"); // Temporarily disabled
        return a;
    }
}
