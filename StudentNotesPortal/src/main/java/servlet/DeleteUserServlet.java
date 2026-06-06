package servlet;

import java.io.File;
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
 * DeleteUserServlet deletes a student user from the database.
 * Before deletion, it locates and deletes all physical notes files
 * uploaded by this student from the filesystem.
 * Access is restricted to Administrators only.
 */
@WebServlet("/DeleteUserServlet")
public class DeleteUserServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Session validation: Only administrators are allowed to delete users
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("adminLogin.jsp?error=Access denied. Administrator privileges required.");
            return;
        }

        String userIdStr = request.getParameter("id");
        if (userIdStr == null || userIdStr.trim().isEmpty()) {
            response.sendRedirect("adminDashboard.jsp?error=Missing user ID parameter.");
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(userIdStr.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect("adminDashboard.jsp?error=Invalid user ID format.");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                response.sendRedirect("adminDashboard.jsp?error=Database connection failure.");
                return;
            }

            // 1. Fetch all notes uploaded by this student to delete files from filesystem
            String fetchNotesSql = "SELECT file_name FROM notes WHERE uploaded_by = ?";
            String uploadPath = getServletContext().getRealPath("/uploads");
            
            try (PreparedStatement fetchPs = con.prepareStatement(fetchNotesSql)) {
                fetchPs.setInt(1, userId);
                try (ResultSet rs = fetchPs.executeQuery()) {
                    while (rs.next()) {
                        String fileName = rs.getString("file_name");
                        if (fileName != null && !fileName.trim().isEmpty()) {
                            File file = new File(uploadPath + File.separator + fileName);
                            if (file.exists()) {
                                file.delete(); // Delete file
                            }
                        }
                    }
                }
            }

            // 2. Delete student record from the users table
            // Note: Since notes table has a Foreign Key: FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE CASCADE,
            // the database will automatically delete note records.
            String deleteUserSql = "DELETE FROM users WHERE id = ?";
            try (PreparedStatement deletePs = con.prepareStatement(deleteUserSql)) {
                deletePs.setInt(1, userId);
                int rows = deletePs.executeUpdate();

                if (rows > 0) {
                    response.sendRedirect("adminDashboard.jsp?success=Student account and all associated notes deleted successfully.");
                } else {
                    response.sendRedirect("adminDashboard.jsp?error=Student record not found.");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("adminDashboard.jsp?error=Database error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
