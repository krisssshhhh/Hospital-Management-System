package com.hms.dao;

import com.hms.model.Doctor;
import com.hms.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Doctor entities
 * Handles all database operations related to doctors
 */
public class DoctorDAO {
    
    /**
     * Saves a new doctor to the database
     */
    public boolean save(Doctor d) throws SQLException {
        String sql = "INSERT INTO doctors(name, specialization, contact) VALUES(?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, d.getName());
            ps.setString(2, d.getSpecialization());
            ps.setString(3, d.getContact());
            
            int affectedRows = ps.executeUpdate();
            if (affectedRows == 1) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        d.setId(rs.getInt(1));
                    }
                }
                return true;
            }
            return false;
        }
    }
    
    /**
     * Updates an existing doctor in the database
     */
    public boolean update(Doctor d) throws SQLException {
        String sql = "UPDATE doctors SET name=?, specialization=?, contact=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, d.getName());
            ps.setString(2, d.getSpecialization());
            ps.setString(3, d.getContact());
            ps.setInt(4, d.getId());
            
            int affectedRows = ps.executeUpdate();
            return affectedRows == 1;
        }
    }
    
    /**
     * Deletes a doctor from the database
     */
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM doctors WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            int affectedRows = ps.executeUpdate();
            return affectedRows == 1;
        }
    }
    
    /**
     * Finds a doctor by ID
     */
    public Doctor findById(int id) throws SQLException {
        String sql = "SELECT * FROM doctors WHERE id=?";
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
    
    /**
     * Retrieves all doctors with appointment counts
     */
    public List<Doctor> findAll() throws SQLException {
        List<Doctor> list = new ArrayList<>();
        String sql = "SELECT d.*, COUNT(CASE WHEN a.status IN ('pending', 'confirmed') THEN a.id END) as appointment_count " +
                     "FROM doctors d " +
                     "LEFT JOIN appointments a ON d.id = a.doctor_id " +
                     "GROUP BY d.id " +
                     "ORDER BY d.id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Doctor d = map(rs);
                d.setAppointmentCount(rs.getInt("appointment_count"));
                list.add(d);
            }
        }
        return list;
    }
    
    /**
     * Retrieves all doctors with credentials and appointment counts (admin only)
     */
    public List<Doctor> findAllWithCredentials() throws SQLException {
        List<Doctor> list = new ArrayList<>();
        String sql = "SELECT d.*, u.username, u.password, COUNT(CASE WHEN a.status IN ('pending', 'confirmed') THEN a.id END) as appointment_count " +
                     "FROM doctors d " +
                     "LEFT JOIN users u ON d.user_id = u.id " +
                     "LEFT JOIN appointments a ON d.id = a.doctor_id " +
                     "GROUP BY d.id, d.name, d.specialization, d.contact, u.username, u.password " +
                     "ORDER BY d.id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Doctor d = map(rs);
                String username = rs.getString("username");
                String password = rs.getString("password");
                if (username != null) {
                    d.setUsername(username);
                    d.setPassword(password);
                }
                d.setAppointmentCount(rs.getInt("appointment_count"));
                list.add(d);
            }
        }
        return list;
    }
    
    /**
     * Checks if a doctor has active appointments
     */
    public boolean hasAppointments(int doctorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND status IN ('pending', 'confirmed')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }
    
    /**
     * Gets the count of active appointments for a doctor
     */
    public int getAppointmentCount(int doctorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ? AND status IN ('pending', 'confirmed')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }
    
    /**
     * Maps database result set to Doctor object
     */
    private Doctor map(ResultSet rs) throws SQLException {
        Doctor d = new Doctor();
        d.setId(rs.getInt("id"));
        d.setName(rs.getString("name"));
        d.setSpecialization(rs.getString("specialization"));
        d.setContact(rs.getString("contact"));
        
        // Handle userId field (may be null for existing records)
        try {
            int userId = rs.getInt("user_id");
            d.setUserId(userId);
        } catch (SQLException e) {
            // user_id column might not exist in older records
            d.setUserId(null);
        }
        
        return d;
    }
}
