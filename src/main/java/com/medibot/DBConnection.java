package com.medibot;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Database credentials - Update these as per your local setup
    private static final String URL = "jdbc:mysql://localhost:3306/medibot_db?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "Benny@2112"; // Updated with user password

    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Load MySQL JDBC Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found. properly add the jar to WEB-INF/lib.");
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Connection failed. Check your database URL, user, and password.");
            e.printStackTrace();
        }
        return conn;
    }
}
