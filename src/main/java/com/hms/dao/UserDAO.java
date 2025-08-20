package com.hms.dao;

import com.hms.model.User;
import com.hms.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * Data Access Object for User entities
 * Handles authentication and user account management
 */
public class UserDAO {
    
    /**
     * Authenticates a user with username and password
     */
    public User authenticate(String username, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE username = ? AND password = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, username);
            ps.setString(2, password);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
            }
        }
        return null;
    }
    
    /**
     * Checks if a username already exists
     */
    public boolean isUsernameExists(String username) throws SQLException {
        String sql = "SELECT COUNT(*) FROM users WHERE username = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }
    
    /**
     * Creates a new user account
     */
    public boolean createUser(String username, String password, String role) throws SQLException {
        // Security check: Prevent admin role creation
        if ("admin".equals(role)) {
            throw new SQLException("Admin accounts cannot be created through this method. Admin creation is restricted.");
        }
        
        // First check if username already exists
        if (isUsernameExists(username)) {
            throw new SQLException("Username '" + username + "' already exists. Please choose another username.");
        }
        
        String sql = "INSERT INTO users(username, password, role) VALUES(?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, role);
            
            int affectedRows = ps.executeUpdate();
            if (affectedRows == 1) {
                // Note: Patient profiles are now created separately by PatientServlet
                // No need to create duplicate patient profiles here
                return true;
            }
            return false;
        } catch (SQLException e) {
            throw e;
        }
    }
    
    /**
     * Retrieves all users
     */
    public List<User> findAll() throws SQLException {
        List<User> list = new ArrayList<>();
        String sql = "SELECT id, username, role FROM users ORDER BY id DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                User user = new User(
                    rs.getInt("id"),
                    rs.getString("username"),
                    rs.getString("role")
                );
                list.add(user);
            }
        }
        return list;
    }
    
    /**
     * Deletes user accounts that match a username pattern (for cleanup when doctors/patients are deleted)
     */
    public boolean deleteUsersByPattern(String usernamePattern) throws SQLException {
        String sql = "DELETE FROM users WHERE username LIKE ? AND role != 'admin'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, usernamePattern + "%");
            int affectedRows = ps.executeUpdate();
            return affectedRows > 0;
        }
    }
    
    /**
     * Deletes a specific user by username
     */
    public boolean deleteUserByUsername(String username) throws SQLException {
        String sql = "DELETE FROM users WHERE username = ? AND role != 'admin'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            
            ps.setString(1, username);
            int affectedRows = ps.executeUpdate();
            return affectedRows > 0;
        }
    }
    
    /**
     * Maps database result set to User object
     */
    private User map(ResultSet rs) throws SQLException {
        return new User(
            rs.getInt("id"),
            rs.getString("username"),
            rs.getString("role")
        );
    }
}