<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="db.DBConnection" %>
<%
    // Session Guard
    HttpSession sessionObj = request.getSession(false);
    if (sessionObj == null || sessionObj.getAttribute("userId") == null || !"student".equals(sessionObj.getAttribute("role"))) {
        response.sendRedirect("login.jsp?error=Access denied. Please login first.");
        return;
    }
    
    int userId = (Integer) sessionObj.getAttribute("userId");
    String userName = (String) sessionObj.getAttribute("userName");
    String userEmail = (String) sessionObj.getAttribute("userEmail");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard | NotesPortal</title>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- FontAwesome Icons -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="css/style.css" rel="stylesheet">
</head>
<body>

    <!-- Navigation Header -->
    <nav class="navbar navbar-expand-lg navbar-custom sticky-top">
        <div class="container">
            <a class="navbar-brand" href="index.jsp">
                <i class="fa-solid fa-graduation-cap me-2"></i>NotesPortal
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                    <li class="nav-item"><a class="nav-link active" href="dashboard.jsp"><i class="fa-solid fa-gauge me-1"></i> Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link" href="notes.jsp"><i class="fa-solid fa-book-open me-1"></i> Browse Notes</a></li>
                    <li class="nav-item"><a class="nav-link" href="upload.jsp"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Upload Notes</a></li>
                </ul>
                <ul class="navbar-nav ms-auto align-items-center">
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle fw-semibold" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fa-solid fa-circle-user me-1 text-primary"></i> Hello, <%= userName %>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 mt-2">
                            <li><a class="dropdown-menu-item dropdown-item" href="profile.jsp"><i class="fa-solid fa-user me-2"></i> My Profile</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-menu-item dropdown-item text-danger" href="LogoutServlet"><i class="fa-solid fa-right-from-bracket me-2"></i> Logout</a></li>
                        </ul>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Query statistics for the student -->
    <%
        int totalPortalNotes = 0;
        int totalMyNotes = 0;
        
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                // Total Portal Notes count
                String sqlPortal = "SELECT COUNT(*) FROM notes";
                try (PreparedStatement ps = con.prepareStatement(sqlPortal);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        totalPortalNotes = rs.getInt(1);
                    }
                }
                
                // Total My Notes count
                String sqlMy = "SELECT COUNT(*) FROM notes WHERE uploaded_by = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlMy)) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            totalMyNotes = rs.getInt(1);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    %>

    <!-- Dashboard Content -->
    <main class="container my-5">
        
        <!-- Welcome Hero -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="p-4 bg-white rounded-3 border shadow-sm d-flex flex-column flex-md-row justify-content-between align-items-md-center">
                    <div>
                        <h2 class="fw-bold text-dark mb-1">Welcome back, <%= userName %>!</h2>
                        <p class="text-muted mb-0">Manage your study uploads, browse shared notes, and upload course materials.</p>
                    </div>
                    <div class="mt-3 mt-md-0">
                        <a href="upload.jsp" class="btn btn-primary-custom"><i class="fa-solid fa-plus me-1"></i> Upload New Note</a>
                    </div>
                </div>
            </div>
        </div>

        <!-- Alert messages -->
        <%
            String success = request.getParameter("success");
            String error = request.getParameter("error");
            if (success != null) {
        %>
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    <i class="fa-solid fa-circle-check me-2"></i><%= success %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
        <%
            }
            if (error != null) {
        %>
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    <i class="fa-solid fa-circle-exclamation me-2"></i><%= error %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
        <%
            }
        %>

        <!-- Stat Row -->
        <div class="row g-4 mb-5">
            <!-- Card 1: My Uploads -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-primary-soft me-4 mb-0">
                        <i class="fa-solid fa-file-arrow-up"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">My Uploaded Notes</span>
                        <h3 class="fw-bold text-dark mb-0"><%= totalMyNotes %></h3>
                    </div>
                </div>
            </div>
            
            <!-- Card 2: Total Repository -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-success-soft me-4 mb-0">
                        <i class="fa-solid fa-database"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">Total Notes Shared</span>
                        <h3 class="fw-bold text-dark mb-0"><%= totalPortalNotes %></h3>
                    </div>
                </div>
            </div>

            <!-- Card 3: User Details Quick View -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-warning-soft me-4 mb-0">
                        <i class="fa-solid fa-id-card"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">Account Status</span>
                        <h6 class="fw-bold text-dark mb-0 text-truncate" style="max-width: 180px;"><%= userEmail %></h6>
                    </div>
                </div>
            </div>
        </div>

        <!-- Recent Uploads Table -->
        <div class="row">
            <div class="col-12">
                <div class="card border border-light-subtle shadow-sm rounded-3">
                    <div class="card-header bg-white border-bottom py-3 d-flex justify-content-between align-items-center">
                        <h5 class="fw-bold text-dark mb-0"><i class="fa-solid fa-clock-rotate-left me-2 text-primary"></i>My Recent Uploads</h5>
                        <a href="notes.jsp" class="btn btn-sm btn-outline-primary"><i class="fa-solid fa-magnifying-glass me-1"></i> Browse All Repository</a>
                    </div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover table-custom mb-0">
                                <thead>
                                    <tr>
                                        <th scope="col" class="ps-4">Title</th>
                                        <th scope="col">Subject</th>
                                        <th scope="col">Description</th>
                                        <th scope="col">Upload Date</th>
                                        <th scope="col" class="pe-4 text-end">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        boolean hasRecords = false;
                                        try (Connection con = DBConnection.getConnection()) {
                                            if (con != null) {
                                                String sql = "SELECT * FROM notes WHERE uploaded_by = ? ORDER BY upload_date DESC";
                                                try (PreparedStatement ps = con.prepareStatement(sql)) {
                                                    ps.setInt(1, userId);
                                                    try (ResultSet rs = ps.executeQuery()) {
                                                        while (rs.next()) {
                                                            hasRecords = true;
                                                            int noteId = rs.getInt("id");
                                                            String title = rs.getString("title");
                                                            String subject = rs.getString("subject");
                                                            String desc = rs.getString("description");
                                                            if (desc != null && desc.length() > 50) {
                                                                desc = desc.substring(0, 47) + "...";
                                                            } else if (desc == null) {
                                                                desc = "-";
                                                            }
                                                            java.sql.Timestamp date = rs.getTimestamp("upload_date");
                                                            String formattedDate = new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(date);
                                    %>
                                                            <tr>
                                                                <td class="ps-4 fw-semibold text-dark">
                                                                    <i class="fa-regular fa-file-lines text-primary me-2"></i><%= title %>
                                                                </td>
                                                                <td>
                                                                    <span class="subject-badge"><%= subject %></span>
                                                                </td>
                                                                <td class="text-muted"><%= desc %></td>
                                                                <td><%= formattedDate %></td>
                                                                <td class="pe-4 text-end">
                                                                    <a href="DownloadServlet?id=<%= noteId %>" class="btn btn-sm btn-success me-1" title="Download">
                                                                        <i class="fa-solid fa-cloud-download"></i>
                                                                    </a>
                                                                    <a href="DeleteNoteServlet?id=<%= noteId %>" class="btn btn-sm btn-danger" title="Delete" 
                                                                       onclick="return confirm('Are you sure you want to delete this note? This action cannot be undone.');">
                                                                        <i class="fa-solid fa-trash-can"></i>
                                                                    </a>
                                                                </td>
                                                            </tr>
                                    <%
                                                        }
                                                    }
                                                }
                                            }
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                        }
                                        
                                        if (!hasRecords) {
                                    %>
                                            <tr>
                                                <td colspan="5" class="text-center py-5 text-muted">
                                                    <div class="mb-3" style="font-size: 3rem;"><i class="fa-solid fa-folder-open text-light-emphasis"></i></div>
                                                    <p class="mb-0">You have not uploaded any notes yet.</p>
                                                    <a href="upload.jsp" class="btn btn-sm btn-primary-custom mt-3">Upload your first note</a>
                                                </td>
                                            </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>

    <!-- Footer -->
    <footer class="mt-auto py-4">
        <div class="container text-center">
            <p class="mb-0 small">&copy; 2026 Student Notes Sharing Portal. All rights reserved.</p>
        </div>
    </footer>

    <!-- Bootstrap Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>