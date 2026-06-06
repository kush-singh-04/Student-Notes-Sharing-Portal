package servlet;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletOutputStream;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import db.DBConnection;

/**
 * DownloadServlet retrieves a note file by its database ID 
 * and streams it directly to the response output stream.
 * It prevents exposure of internal server paths.
 */
@WebServlet("/DownloadServlet")
public class DownloadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Session Verification: Only authenticated students or admins can download notes
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp?error=Please login to download files.");
            return;
        }

        String noteIdStr = request.getParameter("id");
        if (noteIdStr == null || noteIdStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing note ID parameter.");
            return;
        }

        int noteId;
        try {
            noteId = Integer.parseInt(noteIdStr.trim());
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid note ID format.");
            return;
        }

        String fileName = null;
        String noteTitle = null;

        // Fetch notes details from database
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database connection failure.");
                return;
            }

            String sql = "SELECT file_name, title FROM notes WHERE id = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, noteId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        fileName = rs.getString("file_name");
                        noteTitle = rs.getString("title");
                    } else {
                        response.sendError(HttpServletResponse.SC_NOT_FOUND, "Note record not found.");
                        return;
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Database query error.");
            return;
        }

        if (fileName == null || fileName.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File path is empty in database.");
            return;
        }

        // Locate file in webapp/uploads
        String uploadPath = getServletContext().getRealPath("/uploads");
        File file = new File(uploadPath + File.separator + fileName);

        if (!file.exists() || !file.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Physical file not found on the server.");
            return;
        }

        // Set response headers
        String mimeType = getServletContext().getMimeType(file.getAbsolutePath());
        if (mimeType == null) {
            mimeType = "application/octet-stream";
        }
        response.setContentType(mimeType);
        response.setContentLength((int) file.length());

        // Extract friendly name for the downloader (strip the timestamp prefix)
        String downloadName = fileName;
        int underscoreIndex = fileName.indexOf('_');
        if (underscoreIndex > 0 && underscoreIndex < fileName.length() - 1) {
            downloadName = fileName.substring(underscoreIndex + 1);
        }

        // Content-Disposition: attachment forces download. Use inline for inline viewing if preferred.
        response.setHeader("Content-Disposition", "attachment; filename=\"" + downloadName + "\"");

        // Stream file content to client
        try (
            BufferedInputStream bin = new BufferedInputStream(new FileInputStream(file));
            ServletOutputStream sout = response.getOutputStream()
        ) {
            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = bin.read(buffer)) != -1) {
                sout.write(buffer, 0, bytesRead);
            }
            sout.flush();
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
