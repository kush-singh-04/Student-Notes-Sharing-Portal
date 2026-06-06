package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import db.DBConnection;

/**
 * RegisterServlet handles student registration.
 * It validates inputs, ensures email uniqueness, and inserts user records.
 */
@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Server-side basic validation
        if (name == null || name.trim().isEmpty() ||
            email == null || email.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            response.sendRedirect("register.jsp?error=All fields are required!");
            return;
        }

        name = name.trim();
        email = email.trim().toLowerCase();

        // Establish database connection and insert user
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                response.sendRedirect("register.jsp?error=Database connection failed. Contact administrator.");
                return;
            }

            // Check if email already exists
            String checkSql = "SELECT id FROM users WHERE email = ?";
            try (PreparedStatement checkPs = con.prepareStatement(checkSql)) {
                checkPs.setString(1, email);
                try (ResultSet rs = checkPs.executeQuery()) {
                    if (rs.next()) {
                        response.sendRedirect("register.jsp?error=Email is already registered!");
                        return;
                    }
                }
            }

            // Insert new user
            String insertSql = "INSERT INTO users (name, email, password) VALUES (?, ?, ?)";
            try (PreparedStatement insertPs = con.prepareStatement(insertSql)) {
                insertPs.setString(1, name);
                insertPs.setString(2, email);
                // Note: In real production, hash the password (e.g. BCrypt).
                // For this project requirement, storing the password directly or as hashed is standard.
                insertPs.setString(3, password);

                int rowsAffected = insertPs.executeUpdate();
                if (rowsAffected > 0) {
                    response.sendRedirect("login.jsp?success=Registration successful! Please login.");
                } else {
                    response.sendRedirect("register.jsp?error=Registration failed. Please try again.");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=Database error: " + e.getMessage());
        }
    }
}