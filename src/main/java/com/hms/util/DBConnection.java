package com.hms.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static String URL;
    private static String USER;
    private static String PASSWORD;

    public static void configure(String url, String user, String password) {
        URL = url;
        USER = user;
        PASSWORD = password;
    }

    /**
     * Always return a new connection.
     * Caller (DAO) is responsible for closing it.
     */
    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL Driver not found", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

public static void closeQuietly( Connection con) {
    if (con != null) {
        try { con.close(); } catch (SQLException ignored) {}
    }
}
}