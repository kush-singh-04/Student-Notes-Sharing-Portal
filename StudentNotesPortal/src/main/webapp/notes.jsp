<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="db.DBConnection" %>
<%
    // Session Guard
    HttpSession sessionObj = request.getSession(false);
    if (sessionObj == null || sessionObj.getAttribute("userId") == null || !"student".equals(sessionObj.getAttribute("role"))) {
        response.sendRedirect("login.jsp?error=Access denied. Please login first.");
        return;
    }
    
    int currentUserId = (Integer) sessionObj.getAttribute("userId");
    String userName = (String) sessionObj.getAttribute("userName");
    
    // Retrieve search/filter criteria
    String searchQuery = request.getParameter("query");
    String subjectFilter = request.getParameter("subject");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Study Notes | NotesPortal</title>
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
                    <li class="nav-item"><a class="nav-link active" href="notes.jsp"><i class="fa-solid fa-book-open me-1"></i> Browse Notes</a></li>
                    <li class="nav-item"><a class="nav-link" href="upload.jsp"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Upload Notes</a></li>
                </ul>
                <ul class="navbar-nav ms-auto align-items-center">
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle fw-semibold" href="#" role="button" data-bs-toggle="dropdown" aria-expanded="false">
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

    <!-- Main Content -->
    <main class="container my-5">
        
        <!-- Page Header -->
        <div class="row mb-5">
            <div class="col-md-8">
                <h2 class="fw-bold text-dark"><i class="fa-solid fa-book-open text-primary me-2"></i>Study Notes Repository</h2>
                <p class="text-muted">Search, filter, and download course materials shared by the student community.</p>
            </div>
        </div>

        <!-- Search & Filter Card -->
        <div class="row mb-5">
            <div class="col-12">
                <div class="card border border-light-subtle shadow-sm p-4 rounded-3 bg-white">
                    <form action="notes.jsp" method="get" class="row g-3">
                        
                        <!-- Search Query Input -->
                        <div class="col-md-6">
                            <label for="query" class="form-label fw-semibold">Search Keywords</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="fa-solid fa-magnifying-glass text-muted"></i></span>
                                <input type="text" class="form-control border-start-0" id="query" name="query" 
                                       placeholder="Search by title or description..." 
                                       value="<%= searchQuery != null ? searchQuery : "" %>">
                            </div>
                        </div>

                        <!-- Subject Filter -->
                        <div class="col-md-4">
                            <label for="subject" class="form-label fw-semibold">Filter by Subject</label>
                            <select class="form-select" id="subject" name="subject">
                                <option value="">All Subjects</option>
                                <option value="Computer Science" <%= "Computer Science".equals(subjectFilter) ? "selected" : "" %>>Computer Science</option>
                                <option value="Mathematics" <%= "Mathematics".equals(subjectFilter) ? "selected" : "" %>>Mathematics</option>
                                <option value="Physics" <%= "Physics".equals(subjectFilter) ? "selected" : "" %>>Physics</option>
                                <option value="Chemistry" <%= "Chemistry".equals(subjectFilter) ? "selected" : "" %>>Chemistry</option>
                                <option value="Business & Finance" <%= "Business & Finance".equals(subjectFilter) ? "selected" : "" %>>Business & Finance</option>
                                <option value="Literature & Arts" <%= "Literature & Arts".equals(subjectFilter) ? "selected" : "" %>>Literature & Arts</option>
                                <option value="Engineering" <%= "Engineering".equals(subjectFilter) ? "selected" : "" %>>Engineering</option>
                                <option value="Medical Sciences" <%= "Medical Sciences".equals(subjectFilter) ? "selected" : "" %>>Medical Sciences</option>
                                <option value="Other" <%= "Other".equals(subjectFilter) ? "selected" : "" %>>Other</option>
                            </select>
                        </div>

                        <!-- Action Buttons -->
                        <div class="col-md-2 d-flex align-items-end">
                            <div class="d-grid w-100 gap-2">
                                <button type="submit" class="btn btn-primary-custom"><i class="fa-solid fa-filter me-1"></i> Apply</button>
                                <%
                                    if ((searchQuery != null && !searchQuery.isEmpty()) || (subjectFilter != null && !subjectFilter.isEmpty())) {
                                %>
                                        <a href="notes.jsp" class="btn btn-outline-secondary"><i class="fa-solid fa-rotate-left me-1"></i> Clear</a>
                                <%
                                    }
                                %>
                            </div>
                        </div>

                    </form>
                </div>
            </div>
        </div>

        <!-- Notes Grid Output -->
        <div class="row g-4">
            <%
                boolean hasResults = false;
                
                // Build dynamic prepared SQL query
                StringBuilder sql = new StringBuilder("SELECT n.*, u.name AS uploader_name FROM notes n JOIN users u ON n.uploaded_by = u.id WHERE 1=1");
                List<Object> params = new ArrayList<>();
                
                if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                    sql.append(" AND (n.title LIKE ? OR n.description LIKE ?)");
                    params.add("%" + searchQuery.trim() + "%");
                    params.add("%" + searchQuery.trim() + "%");
                }
                
                if (subjectFilter != null && !subjectFilter.trim().isEmpty()) {
                    sql.append(" AND n.subject = ?");
                    params.add(subjectFilter.trim());
                }
                
                sql.append(" ORDER BY n.upload_date DESC");
                
                try (Connection con = DBConnection.getConnection()) {
                    if (con != null) {
                        try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                            for (int i = 0; i < params.size(); i++) {
                                ps.setObject(i + 1, params.get(i));
                            }
                            
                            try (ResultSet rs = ps.executeQuery()) {
                                while (rs.next()) {
                                    hasResults = true;
                                    int noteId = rs.getInt("id");
                                    String title = rs.getString("title");
                                    String subjectName = rs.getString("subject");
                                    String description = rs.getString("description");
                                    int uploaderId = rs.getInt("uploaded_by");
                                    String uploaderName = rs.getString("uploader_name");
                                    java.sql.Timestamp uploadDate = rs.getTimestamp("upload_date");
                                    String formattedDate = new java.text.SimpleDateFormat("dd MMM yyyy").format(uploadDate);
            %>
                                    <div class="col-md-6 col-lg-4">
                                        <div class="portal-card h-100 p-4 d-flex flex-column">
                                            
                                            <!-- Subject badge -->
                                            <div class="mb-3">
                                                <span class="subject-badge px-3 py-1.5"><%= subjectName %></span>
                                            </div>
                                            
                                            <!-- Title -->
                                            <h4 class="fw-bold text-dark mb-2 text-truncate" title="<%= title %>"><%= title %></h4>
                                            
                                            <!-- Description -->
                                            <p class="text-muted small flex-grow-1">
                                                <%= (description != null && !description.trim().isEmpty()) ? description : "No description provided." %>
                                            </p>
                                            
                                            <hr class="text-muted my-3">
                                            
                                            <!-- Footer / Stats metadata -->
                                            <div class="d-flex justify-content-between align-items-center mb-3">
                                                <div class="small">
                                                    <div class="text-dark fw-semibold"><i class="fa-regular fa-user text-primary me-1"></i> <%= uploaderName %></div>
                                                    <div class="text-muted"><i class="fa-regular fa-calendar-days me-1"></i> <%= formattedDate %></div>
                                                </div>
                                            </div>

                                            <!-- Actions -->
                                            <div class="d-flex gap-2">
                                                <a href="DownloadServlet?id=<%= noteId %>" class="btn btn-success btn-sm flex-grow-1">
                                                    <i class="fa-solid fa-cloud-download me-1"></i> Download
                                                </a>
                                                <%
                                                    // Owner validation: Display delete button only for self-uploads
                                                    if (currentUserId == uploaderId) {
                                                %>
                                                        <a href="DeleteNoteServlet?id=<%= noteId %>" class="btn btn-outline-danger btn-sm" 
                                                           onclick="return confirm('Are you sure you want to delete your note?');" title="Delete">
                                                            <i class="fa-solid fa-trash-can"></i>
                                                        </a>
                                                <%
                                                    }
                                                %>
                                            </div>

                                        </div>
                                    </div>
            <%
                                }
                            }
                        }
                    }
                } catch (Exception e) {
                    e.printStackTrace();
            %>
                    <div class="col-12">
                        <div class="alert alert-danger" role="alert">
                            An error occurred while loading notes database: <%= e.getMessage() %>
                        </div>
                    </div>
            <%
                }

                if (!hasResults) {
            %>
                    <div class="col-12">
                        <div class="text-center py-5 text-muted bg-white rounded-3 border">
                            <div class="mb-3" style="font-size: 4rem;"><i class="fa-solid fa-ban text-light-emphasis"></i></div>
                            <h4 class="fw-bold">No notes found!</h4>
                            <p class="mb-0">Try searching for different keywords or subjects.</p>
                            <a href="notes.jsp" class="btn btn-sm btn-primary-custom mt-3">Reset Filters</a>
                        </div>
                    </div>
            <%
                }
            %>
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
