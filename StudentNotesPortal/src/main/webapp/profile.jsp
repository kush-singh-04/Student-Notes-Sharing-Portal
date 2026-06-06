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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile | NotesPortal</title>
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
                    <li class="nav-item"><a class="nav-link" href="dashboard.jsp"><i class="fa-solid fa-gauge me-1"></i> Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link" href="notes.jsp"><i class="fa-solid fa-book-open me-1"></i> Browse Notes</a></li>
                    <li class="nav-item"><a class="nav-link" href="upload.jsp"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Upload Notes</a></li>
                </ul>
                <ul class="navbar-nav ms-auto align-items-center">
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle fw-semibold active" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="fa-solid fa-circle-user me-1 text-primary"></i> <%= userName %>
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

    <!-- Query user details and upload counts directly from DB -->
    <%
        String email = "";
        String joinedDateStr = "";
        int userUploadCount = 0;
        
        try (Connection con = DBConnection.getConnection()) {
            if (con != null) {
                // Fetch details
                String detailsSql = "SELECT email, created_at FROM users WHERE id = ?";
                try (PreparedStatement ps = con.prepareStatement(detailsSql)) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            email = rs.getString("email");
                            java.sql.Timestamp created = rs.getTimestamp("created_at");
                            joinedDateStr = new java.text.SimpleDateFormat("dd MMMM yyyy").format(created);
                        }
                    }
                }
                
                // Fetch personal notes count
                String countSql = "SELECT COUNT(*) FROM notes WHERE uploaded_by = ?";
                try (PreparedStatement ps = con.prepareStatement(countSql)) {
                    ps.setInt(1, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            userUploadCount = rs.getInt(1);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    %>

    <!-- Main Container -->
    <div class="container my-5">
        <div class="row">
            <div class="col-lg-6 mx-auto">
                
                <!-- Back Link -->
                <div class="mb-4">
                    <a href="dashboard.jsp" class="text-decoration-none text-muted"><i class="fa-solid fa-arrow-left-long me-2"></i>Back to Dashboard</a>
                </div>

                <!-- Profile Card -->
                <div class="card border border-light-subtle shadow-sm rounded-3 overflow-hidden bg-white">
                    <div class="auth-header py-4 text-center">
                        <div class="mb-3 d-inline-block p-1 border border-2 border-white rounded-circle bg-white" style="width: 100px; height: 100px; overflow:hidden;">
                            <!-- Placeholder avatar using initials or icon -->
                            <div class="w-100 h-100 bg-primary d-flex align-items-center justify-content-center text-white rounded-circle" style="font-size: 2.5rem; font-weight: 700;">
                                <%= userName.substring(0, Math.min(2, userName.length())).toUpperCase() %>
                            </div>
                        </div>
                        <h4 class="fw-bold mb-1 text-white"><%= userName %></h4>
                        <p class="mb-0 small opacity-75">Registered Student Member</p>
                    </div>

                    <div class="card-body p-4">
                        <h5 class="fw-bold text-dark mb-3 border-bottom pb-2">Profile Details</h5>
                        
                        <!-- Details List -->
                        <div class="row g-3">
                            <div class="col-sm-4 text-muted fw-semibold">Full Name:</div>
                            <div class="col-sm-8 text-dark"><%= userName %></div>
                            
                            <div class="col-sm-4 text-muted fw-semibold">Email:</div>
                            <div class="col-sm-8 text-dark"><%= email %></div>
                            
                            <div class="col-sm-4 text-muted fw-semibold">Account Role:</div>
                            <div class="col-sm-8 text-dark"><span class="badge bg-primary">Student</span></div>

                            <div class="col-sm-4 text-muted fw-semibold">Joined Portal:</div>
                            <div class="col-sm-8 text-dark"><%= joinedDateStr %></div>
                            
                            <div class="col-sm-4 text-muted fw-semibold">Notes Shared:</div>
                            <div class="col-sm-8 text-dark fw-bold"><%= userUploadCount %> notes</div>
                        </div>
                        
                        <div class="mt-4 pt-3 border-top d-flex justify-content-between">
                            <a href="dashboard.jsp" class="btn btn-primary-custom flex-grow-1"><i class="fa-solid fa-gauge me-1"></i> My Dashboard</a>
                        </div>
                    </div>
                </div>

            </div>
        </div>
    </div>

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
