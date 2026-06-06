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
import jakarta.servlet.http.HttpSession;

import db.DBConnection;

/**
 * LoginServlet handles authentication for both Students and Administrators.
 * It checks the "role" parameter to decide whether to query the users or admins table.
 */
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String role = request.getParameter("role"); // "admin" or "student"
        String emailOrUsername = request.getParameter("email"); // Can be email for student, username for admin
        String password = request.getParameter("password");

        // Basic validation
        if (emailOrUsername == null || emailOrUsername.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            if ("admin".equalsIgnoreCase(role)) {
                response.sendRedirect("adminLogin.jsp?error=Username and password are required!");
            } else {
                response.sendRedirect("login.jsp?error=Email and password are required!");
            }
            return;
        }

        emailOrUsername = emailOrUsername.trim();

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                if ("admin".equalsIgnoreCase(role)) {
                    response.sendRedirect("adminLogin.jsp?error=Database connection failed!");
                } else {
                    response.sendRedirect("login.jsp?error=Database connection failed!");
                }
                return;
            }

            if ("admin".equalsIgnoreCase(role)) {
                // Admin Login Logic
                String sql = "SELECT * FROM admins WHERE username = ? AND password = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, emailOrUsername);
                    ps.setString(2, password);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            // Admin authentication success
                            HttpSession session = request.getSession(true);
                            session.setAttribute("userId", rs.getInt("id"));
                            session.setAttribute("userName", rs.getString("username"));
                            session.setAttribute("role", "admin");
                            
                            response.sendRedirect("adminDashboard.jsp");
                        } else {
                            response.sendRedirect("adminLogin.jsp?error=Invalid Admin Username or Password!");
                        }
                    }
                }
            } else {
                // Student Login Logic
                String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, emailOrUsername.toLowerCase());
                    ps.setString(2, password);

                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            // Student authentication success
                            HttpSession session = request.getSession(true);
                            session.setAttribute("userId", rs.getInt("id"));
                            session.setAttribute("userName", rs.getString("name"));
                            session.setAttribute("userEmail", rs.getString("email"));
                            session.setAttribute("role", "student");
                            
                            response.sendRedirect("dashboard.jsp");
                        } else {
                            response.sendRedirect("login.jsp?error=Invalid Email or Password!");
                        }
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            if ("admin".equalsIgnoreCase(role)) {
                response.sendRedirect("adminLogin.jsp?error=Database error: " + e.getMessage());
            } else {
                response.sendRedirect("login.jsp?error=Database error: " + e.getMessage());
            }
        }
    }
}