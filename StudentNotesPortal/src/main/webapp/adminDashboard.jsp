<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="db.DBConnection" %>
<%
    // Session Guard: Only administrators allowed
    HttpSession sessionObj = request.getSession(false);
    if (sessionObj == null || sessionObj.getAttribute("userId") == null || !"admin".equals(sessionObj.getAttribute("role"))) {
        response.sendRedirect("adminLogin.jsp?error=Access denied. Please login as admin first.");
        return;
    }
    
    String adminName = (String) sessionObj.getAttribute("userName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | NotesPortal Control Panel</title>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- FontAwesome Icons -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="css/style.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Navigation Header -->
    <nav class="navbar navbar-expand-lg navbar-custom sticky-top">
        <div class="container">
            <a class="navbar-brand" href="index.jsp">
                <i class="fa-solid fa-graduation-cap me-2 text-dark"></i>NotesPortal <span class="badge bg-dark ms-1 small" style="font-size: 0.6rem;">Admin</span>
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                    <li class="nav-item"><a class="nav-link active" href="adminDashboard.jsp"><i class="fa-solid fa-screwdriver-wrench me-1"></i> Admin Console</a></li>
                </ul>
                <ul class="navbar-nav ms-auto align-items-center">
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle fw-semibold" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fa-solid fa-user-shield me-1 text-dark"></i> Admin: <%= adminName %>
                        </a>
                        <ul class="dropdown-menu dropdown-menu-end shadow-sm border-0 mt-2">
                            <li><a class="dropdown-menu-item dropdown-item text-danger" href="LogoutServlet"><i class="fa-solid fa-right-from-bracket me-2"></i> Logout</a></li>
                        </ul>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Fetch Statistics for Admin View -->
    <%
        int studentCount = 0;
        int notesCount = 0;
        
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                // Students count
                String studentSql = "SELECT COUNT(*) FROM users";
                try (PreparedStatement ps = con.prepareStatement(studentSql);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        studentCount = rs.getInt(1);
                    }
                }
                
                // Notes count
                String notesSql = "SELECT COUNT(*) FROM notes";
                try (PreparedStatement ps = con.prepareStatement(notesSql);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        notesCount = rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    %>

    <!-- Main Container -->
    <main class="container my-5">
        
        <!-- Welcome banner -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="p-4 rounded-3 border bg-white shadow-sm d-flex flex-column flex-md-row justify-content-between align-items-md-center">
                    <div>
                        <h2 class="fw-bold text-dark mb-1"><i class="fa-solid fa-lock text-secondary me-2"></i>Admin Dashboard</h2>
                        <p class="text-muted mb-0">System Moderation Panel. Monitor registration counts, review notes, and moderate resources.</p>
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
            <!-- Card 1: Total Users -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-primary-soft me-4 mb-0">
                        <i class="fa-solid fa-users-gear"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">Total Registered Students</span>
                        <h3 class="fw-bold text-dark mb-0"><%= studentCount %></h3>
                    </div>
                </div>
            </div>
            
            <!-- Card 2: Total Notes -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-success-soft me-4 mb-0">
                        <i class="fa-solid fa-file-shield"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">Total Notes Shared</span>
                        <h3 class="fw-bold text-dark mb-0"><%= notesCount %></h3>
                    </div>
                </div>
            </div>

            <!-- Card 3: Status Quick View -->
            <div class="col-md-6 col-lg-4">
                <div class="portal-card p-4 h-100 d-flex align-items-center">
                    <div class="card-icon-wrapper bg-danger-soft me-4 mb-0">
                        <i class="fa-solid fa-server"></i>
                    </div>
                    <div>
                        <span class="text-muted small fw-semibold uppercase">Console Security</span>
                        <h6 class="fw-bold text-success mb-0"><i class="fa-solid fa-circle-check me-1"></i>Secure Session Active</h6>
                    </div>
                </div>
            </div>
        </div>

        <!-- Moderation Section Tabs -->
        <div class="card border border-light-subtle shadow-sm rounded-3">
            <div class="card-header bg-white border-bottom py-3">
                <ul class="nav nav-tabs card-header-tabs" id="moderationTabs" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active fw-semibold text-dark" id="notes-tab" data-bs-toggle="tab" data-bs-target="#notes" type="button" role="tab" aria-controls="notes" aria-selected="true">
                            <i class="fa-solid fa-file-pdf me-2 text-primary"></i>Moderate Notes
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link fw-semibold text-dark" id="users-tab" data-bs-toggle="tab" data-bs-target="#users" type="button" role="tab" aria-controls="users" aria-selected="false">
                            <i class="fa-solid fa-users me-2 text-success"></i>Moderate Students
                        </button>
                    </li>
                </ul>
            </div>
            
            <div class="card-body p-0">
                <div class="tab-content" id="moderationTabsContent">
                    
                    <!-- TAB 1: MODERATE NOTES -->
                    <div class="tab-pane fade show active" id="notes" role="tabpanel" aria-labelledby="notes-tab">
                        <div class="table-responsive">
                            <table class="table table-hover table-custom mb-0">
                                <thead>
                                    <tr>
                                        <th scope="col" class="ps-4">Title</th>
                                        <th scope="col">Subject</th>
                                        <th scope="col">Shared By</th>
                                        <th scope="col">Upload Date</th>
                                        <th scope="col" class="pe-4 text-end">Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        boolean hasNotes = false;
                                        try (Connection con = DBConnection.getConnection()) {
                                            if (con != null) {
                                                String sql = "SELECT n.*, u.name AS uploader_name FROM notes n JOIN users u ON n.uploaded_by = u.id ORDER BY n.upload_date DESC";
                                                try (PreparedStatement ps = con.prepareStatement(sql);
                                                     ResultSet rs = ps.executeQuery()) {
                                                    while (rs.next()) {
                                                        hasNotes = true;
                                                        int noteId = rs.getInt("id");
                                                        String title = rs.getString("title");
                                                        String subject = rs.getString("subject");
                                                        String uploader = rs.getString("uploader_name");
                                                        java.sql.Timestamp uploadDate = rs.getTimestamp("upload_date");
                                                        String formattedDate = new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(uploadDate);
                                    %>
                                                        <tr>
                                                            <td class="ps-4 fw-semibold text-dark">
                                                                <i class="fa-regular fa-file-lines text-primary me-2"></i><%= title %>
                                                            </td>
                                                            <td>
                                                                <span class="subject-badge"><%= subject %></span>
                                                            </td>
                                                            <td><%= uploader %></td>
                                                            <td><%= formattedDate %></td>
                                                            <td class="pe-4 text-end">
                                                                <a href="DownloadServlet?id=<%= noteId %>" class="btn btn-sm btn-success me-1" title="Download">
                                                                    <i class="fa-solid fa-cloud-download"></i>
                                                                </a>
                                                                <a href="DeleteNoteServlet?id=<%= noteId %>" class="btn btn-sm btn-danger" title="Delete" 
                                                                   onclick="return confirm('Are you sure you want to delete this note as administrator? This will remove the file from storage.');">
                                                                    <i class="fa-solid fa-trash-can"></i>
                                                                </a>
                                                            </td>
                                                        </tr>
                                    <%
                                                    }
                                                }
                                            }
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                        }
                                        
                                        if (!hasNotes) {
                                    %>
                                            <tr>
                                                <td colspan="5" class="text-center py-5 text-muted">
                                                    <i class="fa-solid fa-ban fs-2 mb-2"></i>
                                                    <p class="mb-0">No notes found in the database repository.</p>
                                                </td>
                                            </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <!-- TAB 2: MODERATE STUDENTS -->
                    <div class="tab-pane fade" id="users" role="tabpanel" aria-labelledby="users-tab">
                        <div class="table-responsive">
                            <table class="table table-hover table-custom mb-0">
                                <thead>
                                    <tr>
                                        <th scope="col" class="ps-4">Student Name</th>
                                        <th scope="col">Email Address</th>
                                        <th scope="col">Registration Date</th>
                                        <th scope="col" class="pe-4 text-end">Action</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        boolean hasStudents = false;
                                        try (Connection con = DBConnection.getConnection()) {
                                            if (con != null) {
                                                String sql = "SELECT * FROM users ORDER BY created_at DESC";
                                                try (PreparedStatement ps = con.prepareStatement(sql);
                                                     ResultSet rs = ps.executeQuery()) {
                                                    while (rs.next()) {
                                                        hasStudents = true;
                                                        int studentId = rs.getInt("id");
                                                        String name = rs.getString("name");
                                                        String email = rs.getString("email");
                                                        java.sql.Timestamp created = rs.getTimestamp("created_at");
                                                        String formattedCreated = new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(created);
                                    %>
                                                        <tr>
                                                            <td class="ps-4 fw-semibold text-dark">
                                                                <i class="fa-regular fa-circle-user text-success me-2"></i><%= name %>
                                                            </td>
                                                            <td><%= email %></td>
                                                            <td><%= formattedCreated %></td>
                                                            <td class="pe-4 text-end">
                                                                <a href="DeleteUserServlet?id=<%= studentId %>" class="btn btn-sm btn-danger" title="Delete Student" 
                                                                   onclick="return confirm('WARNING: Deleting this student account will also delete all notes uploaded by them. Do you want to proceed?');">
                                                                    <i class="fa-solid fa-user-minus"></i> Delete Student
                                                                </a>
                                                            </td>
                                                        </tr>
                                    <%
                                                    }
                                                }
                                            }
                                        } catch (Exception e) {
                                            e.printStackTrace();
                                        }
                                        
                                        if (!hasStudents) {
                                    %>
                                            <tr>
                                                <td colspan="4" class="text-center py-5 text-muted">
                                                    <i class="fa-solid fa-user-slash fs-2 mb-2"></i>
                                                    <p class="mb-0">No students registered on the portal yet.</p>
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
