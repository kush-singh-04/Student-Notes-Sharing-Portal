package servlet;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import db.DBConnection;

/**
 * UploadServlet handles multipart file uploads for notes.
 * It enforces file format restrictions, creates directories if missing,
 * stores the file in webapp/uploads, and logs notes details in the database.
 */
@WebServlet("/UploadServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2 MB
    maxFileSize = 1024 * 1024 * 10,       // 10 MB limit for single files
    maxRequestSize = 1024 * 1024 * 20     // 20 MB limit for entire request
)
public class UploadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Allowed extensions
    private static final String[] ALLOWED_EXTENSIONS = {"pdf", "docx", "doc", "ppt", "pptx"};

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Session Verification
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null || !"student".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp?error=Access denied. Please login as a student.");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String title = request.getParameter("title");
        String subject = request.getParameter("subject");
        String description = request.getParameter("description");

        // Form fields validation
        if (title == null || title.trim().isEmpty() ||
            subject == null || subject.trim().isEmpty()) {
            response.sendRedirect("upload.jsp?error=Title and Subject are required fields.");
            return;
        }

        title = title.trim();
        subject = subject.trim();
        if (description != null) {
            description = description.trim();
        }

        // Handle File Part
        Part filePart = request.getPart("file");
        if (filePart == null || filePart.getSize() == 0) {
            response.sendRedirect("upload.jsp?error=Please select a valid note file to upload.");
            return;
        }

        // Extract and validate file name & extension
        String submittedFileName = filePart.getSubmittedFileName();
        if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
            response.sendRedirect("upload.jsp?error=Invalid file name.");
            return;
        }

        String fileExt = getFileExtension(submittedFileName);
        if (!isAllowedExtension(fileExt)) {
            response.sendRedirect("upload.jsp?error=Invalid file format. Only PDF, DOCX, DOC, PPT, and PPTX files are allowed.");
            return;
        }

        // Define upload path inside the web application directory
        String uploadPath = getServletContext().getRealPath("/uploads");
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs(); // Create directories if they do not exist
        }

        // Generate a unique filename using timestamp to avoid overwrites
        String uniqueFileName = System.currentTimeMillis() + "_" + sanitizeFileName(submittedFileName);
        String filePath = uploadPath + File.separator + uniqueFileName;

        try {
            // Write the file to disk
            filePart.write(filePath);

            // Save notes metadata to the database
            try (Connection con = DBConnection.getConnection()) {
                String sql = "INSERT INTO notes (title, subject, description, file_name, uploaded_by) VALUES (?, ?, ?, ?, ?)";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, title);
                    ps.setString(2, subject);
                    ps.setString(3, description);
                    ps.setString(4, uniqueFileName);
                    ps.setInt(5, userId);

                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        response.sendRedirect("dashboard.jsp?success=Notes uploaded and shared successfully!");
                    } else {
                        // Cleanup uploaded file from disk if DB insert fails
                        deleteFile(filePath);
                        response.sendRedirect("upload.jsp?error=Failed to register notes details in the database.");
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            deleteFile(filePath); // Cleanup file
            response.sendRedirect("upload.jsp?error=Database error: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            deleteFile(filePath); // Cleanup file
            response.sendRedirect("upload.jsp?error=An unexpected error occurred during upload: " + e.getMessage());
        }
    }

    private String getFileExtension(String fileName) {
        int index = fileName.lastIndexOf('.');
        if (index > 0) {
            return fileName.substring(index + 1).toLowerCase();
        }
        return "";
    }

    private boolean isAllowedExtension(String ext) {
        for (String allowed : ALLOWED_EXTENSIONS) {
            if (allowed.equalsIgnoreCase(ext)) {
                return true;
            }
        }
        return false;
    }

    private String sanitizeFileName(String fileName) {
        // Strip out path traversal sequences and replace weird characters
        File f = new File(fileName);
        String clean = f.getName();
        return clean.replaceAll("[^a-zA-Z0-9\\.\\-_]", "_");
    }

    private void deleteFile(String path) {
        try {
            File f = new File(path);
            if (f.exists()) {
                f.delete();
            }
        } catch (Exception e) {
            System.err.println("Could not delete temporary file: " + e.getMessage());
        }
    }
}
