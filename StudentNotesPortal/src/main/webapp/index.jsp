<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="db.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Notes Sharing Portal | Study Together</title>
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

    <!-- Dynamic Stats Recovery -->
    <%
        int studentCount = 0;
        int notesCount = 0;
        
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                // Fetch student count
                String studentSql = "SELECT COUNT(*) FROM users";
                try (PreparedStatement ps = con.prepareStatement(studentSql);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        studentCount = rs.getInt(1);
                    }
                }
                
                // Fetch notes count
                String notesSql = "SELECT COUNT(*) FROM notes";
                try (PreparedStatement ps = con.prepareStatement(notesSql);
                     ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        notesCount = rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            // Log warning, fallback to default values
            System.err.println("Note count fetching failed: " + e.getMessage());
        }
    %>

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
                <ul class="navbar-nav ms-auto align-items-center">
                    <%
                        HttpSession s = request.getSession(false);
                        if (s != null && s.getAttribute("userId") != null) {
                            String role = (String) s.getAttribute("role");
                            if ("admin".equals(role)) {
                    %>
                                <li class="nav-item"><a class="nav-link" href="adminDashboard.jsp"><i class="fa-solid fa-gauge me-1"></i> Admin Dashboard</a></li>
                                <li class="nav-item ms-2"><a class="btn btn-outline-danger btn-sm" href="LogoutServlet"><i class="fa-solid fa-right-from-bracket me-1"></i> Logout</a></li>
                    <%
                            } else {
                    %>
                                <li class="nav-item"><a class="nav-link" href="dashboard.jsp"><i class="fa-solid fa-gauge me-1"></i> Dashboard</a></li>
                                <li class="nav-item"><a class="nav-link" href="notes.jsp"><i class="fa-solid fa-book-open me-1"></i> Browse Notes</a></li>
                                <li class="nav-item ms-2"><a class="btn btn-primary-custom btn-sm" href="upload.jsp"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Upload</a></li>
                                <li class="nav-item ms-2"><a class="btn btn-outline-danger btn-sm" href="LogoutServlet"><i class="fa-solid fa-right-from-bracket me-1"></i> Logout</a></li>
                    <%
                            }
                        } else {
                    %>
                            <li class="nav-item"><a class="nav-link" href="login.jsp"><i class="fa-solid fa-right-to-bracket me-1"></i> Login</a></li>
                            <li class="nav-item"><a class="nav-link" href="register.jsp"><i class="fa-solid fa-user-plus me-1"></i> Register</a></li>
                            <li class="nav-item ms-3"><a class="btn btn-outline-secondary btn-sm" href="adminLogin.jsp"><i class="fa-solid fa-lock me-1"></i> Admin Area</a></li>
                    <%
                        }
                    %>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Main Hero Section -->
    <header class="hero-section text-center text-lg-start">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 mb-5 mb-lg-0">
                    <h1 class="hero-title mb-4">Share Knowledge, <br><span style="color: var(--primary-color);">Elevate Grades</span></h1>
                    <p class="hero-subtitle">Access peer-reviewed study guides, lecture notes, presentations, and course materials shared by fellow students. Completely free, organized, and available 24/7.</p>
                    <div class="d-flex flex-column flex-sm-row gap-3">
                        <a href="register.jsp" class="btn btn-primary-custom btn-lg"><i class="fa-solid fa-rocket me-2"></i>Get Started Free</a>
                        <a href="login.jsp" class="btn btn-secondary-custom btn-lg"><i class="fa-solid fa-arrow-right-to-bracket me-2"></i>Sign In</a>
                    </div>
                </div>
                <div class="col-lg-6 text-center">
                    <div class="position-relative d-inline-block">
                        <!-- Custom vector icon decoration -->
                        <div style="font-size: 15rem; color: rgba(59, 130, 246, 0.15);" class="animate-pulse">
                            <i class="fa-solid fa-folder-open"></i>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </header>

    <!-- Portal Benefits Section -->
    <section class="py-5 bg-white">
        <div class="container">
            <div class="row text-center mb-5">
                <div class="col-md-8 mx-auto">
                    <h2 class="fw-bold text-dark">Why Use NotesPortal?</h2>
                    <p class="text-muted">A modern platform built specifically for students to collaborate and share academic resources.</p>
                </div>
            </div>
            
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="portal-card p-4 text-center h-100">
                        <div class="card-icon-wrapper bg-primary-soft mx-auto">
                            <i class="fa-solid fa-file-pdf"></i>
                        </div>
                        <h4 class="fw-bold">Multiple Formats</h4>
                        <p class="text-muted mb-0">Upload study files in PDF, Word (DOCX), or PowerPoint (PPTX) formats securely.</p>
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="portal-card p-4 text-center h-100">
                        <div class="card-icon-wrapper bg-success-soft mx-auto">
                            <i class="fa-solid fa-magnifying-glass"></i>
                        </div>
                        <h4 class="fw-bold">Smart Search</h4>
                        <p class="text-muted mb-0">Find exact notes instantly by filtering by subject or searching keywords in titles.</p>
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="portal-card p-4 text-center h-100">
                        <div class="card-icon-wrapper bg-warning-soft mx-auto">
                            <i class="fa-solid fa-shield-halved"></i>
                        </div>
                        <h4 class="fw-bold">Admin Moderation</h4>
                        <p class="text-muted mb-0">All files are strictly moderated to prevent spam and maintain high academic standards.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Live Counter Stat Section -->
    <section class="py-5" style="background: #f1f5f9;">
        <div class="container">
            <div class="row text-center g-4">
                <div class="col-md-6 col-lg-3 mx-auto">
                    <div class="stat-card">
                        <div class="fs-1 mb-2"><i class="fa-solid fa-users"></i></div>
                        <h3 class="fw-bold mb-1"><%= studentCount %></h3>
                        <p class="mb-0">Active Students</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3 mx-auto">
                    <div class="stat-card" style="background: linear-gradient(135deg, var(--secondary-color), var(--secondary-hover));">
                        <div class="fs-1 mb-2"><i class="fa-solid fa-file-lines"></i></div>
                        <h3 class="fw-bold mb-1"><%= notesCount %></h3>
                        <p class="mb-0">Shared Documents</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Portal Footer -->
    <footer class="mt-auto py-4">
        <div class="container text-center">
            <p class="mb-2">&copy; 2026 Student Notes Sharing Portal. All rights reserved.</p>
            <p class="mb-0 small">Designed with <i class="fa-solid fa-heart text-danger"></i> for Students.</p>
        </div>
    </footer>

    <!-- Bootstrap Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
