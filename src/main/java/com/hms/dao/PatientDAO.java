package com.hms.dao;

import com.hms.model.Patient;
import com.hms.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for Patient entities
 * Handles all database operations related to patients
 */
public class PatientDAO {
    
    /**
     * Saves a new patient to the database
     */
    public boolean save(Patient p) throws SQLException {
        String sql = "INSERT INTO patients(name, age, gender, contact, address, user_id) VALUES(?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, p.getName());
            ps.setInt(2, p.getAge());
            ps.setString(3, p.getGender());
            ps.setString(4, p.getContact());
            ps.setString(5, p.getAddress());
            ps.setObject(6, p.getUserId()); // user_id can be null
            
            int affectedRows = ps.executeUpdate();
            if (affectedRows == 1) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        p.setId(rs.getInt(1));
                    }
                }
                return true;
            }
            return false;
        }
    }
    
    /**
     * Updates an existing patient in the database
     */
    public boolean update(Patient p) throws SQLException {
        String sql = "UPDATE patients SET name=?, age=?, gender=?, contact=?, address=?, user_id=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, p.getName());
            ps.setInt(2, p.getAge());
            ps.setString(3, p.getGender());
            ps.setString(4, p.getContact());
            ps.setString(5, p.getAddress());
            ps.setObject(6, p.getUserId()); // user_id can be null
            ps.setInt(7, p.getId());
            
            int affectedRows = ps.executeUpdate();
            return affectedRows == 1;
        }
    }
    
    /**
     * Deletes a patient from the database
     */
    public boolean deletePatient(int id) throws SQLException {
        String sql = "DELETE FROM patients WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, id);
            int affectedRows = ps.executeUpdate();
            return affectedRows == 1;
        }
    }
    
    /**
     * Finds a patient by ID
     */
    public Patient findById(int id) throws SQLException {
        String sql = "SELECT * FROM patients WHERE id=?";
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
     * Retrieves all patients
     */
    public List<Patient> findAll() throws SQLException {
        List<Patient> list = new ArrayList<>();
        String sql = "SELECT * FROM patients ORDER BY id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                list.add(map(rs));
            }
        }
        return list;
    }
    
    /**
     * Retrieves all patients with credentials (admin only)
     */
    public List<Patient> findAllWithCredentials() throws SQLException {
        List<Patient> list = new ArrayList<>();
        String sql = "SELECT p.*, u.username, u.password " +
                     "FROM patients p " +
                     "LEFT JOIN users u ON p.user_id = u.id " +
                     "ORDER BY p.id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Patient p = map(rs);
                String username = rs.getString("username");
                String password = rs.getString("password");
                if (username != null) {
                    p.setUsername(username);
                    p.setPassword(password);
                }
                list.add(p);
            }
        }
        return list;
    }
    
    /**
     * Checks if a patient has active appointments
     */
    public boolean hasAppointments(int patientId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE patient_id = ? AND status IN ('pending', 'confirmed')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }
    
    /**
     * Gets the count of active appointments for a patient
     */
    public int getAppointmentCount(int patientId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE patient_id = ? AND status IN ('pending', 'confirmed')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }
    
    /**
     * Maps database result set to Patient object
     */
    private Patient map(ResultSet rs) throws SQLException {
        Patient p = new Patient();
        p.setId(rs.getInt("id"));
        p.setName(rs.getString("name"));
        p.setAge(rs.getInt("age"));
        p.setGender(rs.getString("gender"));
        p.setContact(rs.getString("contact"));
        p.setAddress(rs.getString("address"));
        
        // Handle userId field (may be null for existing records)
        try {
            int userId = rs.getInt("user_id");
            p.setUserId(userId);
        } catch (SQLException e) {
            // user_id column might not exist in older records
            p.setUserId(null);
        }
        
        return p;
    }
}
