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
 * DeleteNoteServlet deletes a note record from the database 
 * and deletes its corresponding file from the filesystem.
 * Both the note owner (student) and administrators are authorized to delete.
 */
@WebServlet("/DeleteNoteServlet")
public class DeleteNoteServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp?error=Please login to continue.");
            return;
        }

        int sessionUserId = (Integer) session.getAttribute("userId");
        String sessionRole = (String) session.getAttribute("role"); // "student" or "admin"
        
        String noteIdStr = request.getParameter("id");
        if (noteIdStr == null || noteIdStr.trim().isEmpty()) {
            redirectWithError(response, sessionRole, "Invalid note ID.");
            return;
        }

        int noteId;
        try {
            noteId = Integer.parseInt(noteIdStr.trim());
        } catch (NumberFormatException e) {
            redirectWithError(response, sessionRole, "Note ID must be numeric.");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                redirectWithError(response, sessionRole, "Database connection failed.");
                return;
            }

            // Fetch the note details to find the owner and the filename
            String selectSql = "SELECT uploaded_by, file_name FROM notes WHERE id = ?";
            int uploadedBy = -1;
            String fileName = null;

            try (PreparedStatement selectPs = con.prepareStatement(selectSql)) {
                selectPs.setInt(1, noteId);
                try (ResultSet rs = selectPs.executeQuery()) {
                    if (rs.next()) {
                        uploadedBy = rs.getInt("uploaded_by");
                        fileName = rs.getString("file_name");
                    } else {
                        redirectWithError(response, sessionRole, "Note not found.");
                        return;
                    }
                }
            }

            // Authorization check: Only owner or admin can delete
            if (!"admin".equals(sessionRole) && sessionUserId != uploadedBy) {
                redirectWithError(response, sessionRole, "Unauthorized access! You can only delete your own notes.");
                return;
            }

            // 1. Delete the file from filesystem
            String uploadPath = getServletContext().getRealPath("/uploads");
            if (fileName != null && !fileName.trim().isEmpty()) {
                File file = new File(uploadPath + File.separator + fileName);
                if (file.exists()) {
                    if (!file.delete()) {
                        System.err.println("Warning: Failed to delete physical file: " + file.getAbsolutePath());
                    }
                }
            }

            // 2. Delete the record from database
            String deleteSql = "DELETE FROM notes WHERE id = ?";
            try (PreparedStatement deletePs = con.prepareStatement(deleteSql)) {
                deletePs.setInt(1, noteId);
                int rows = deletePs.executeUpdate();

                if (rows > 0) {
                    if ("admin".equals(sessionRole)) {
                        response.sendRedirect("adminDashboard.jsp?success=Note deleted successfully by Admin.");
                    } else {
                        response.sendRedirect("dashboard.jsp?success=Note deleted successfully.");
                    }
                } else {
                    redirectWithError(response, sessionRole, "Failed to delete note record from database.");
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            redirectWithError(response, sessionRole, "Database error: " + e.getMessage());
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    private void redirectWithError(HttpServletResponse response, String role, String errorMessage) throws IOException {
        if ("admin".equals(role)) {
            response.sendRedirect("adminDashboard.jsp?error=" + errorMessage);
        } else {
            response.sendRedirect("dashboard.jsp?error=" + errorMessage);
        }
    }
}
