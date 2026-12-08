package practice;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

import jakarta.servlet.ServletException;

final class CampusDatabase {
    private CampusDatabase() {
    }

    static Connection openConnection() throws SQLException, ServletException {
        String user = System.getenv("CAMPUS_DB_USER");
        String password = System.getenv("CAMPUS_DB_PASSWORD");
        if (user == null || password == null) {
            throw new ServletException("Set CAMPUS_DB_USER and CAMPUS_DB_PASSWORD in Tomcat.");
        }
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ServletException("The MySQL JDBC driver is missing.", e);
        }
        return DriverManager.getConnection("jdbc:mysql://127.0.0.1:3306/campus_sports", user, password);
    }
}
