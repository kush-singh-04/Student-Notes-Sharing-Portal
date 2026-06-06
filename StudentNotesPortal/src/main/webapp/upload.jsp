<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Session Guard
    HttpSession sessionObj = request.getSession(false);
    if (sessionObj == null || sessionObj.getAttribute("userId") == null || !"student".equals(sessionObj.getAttribute("role"))) {
        response.sendRedirect("login.jsp?error=Access denied. Please login first.");
        return;
    }
    String userName = (String) sessionObj.getAttribute("userName");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Upload Study Notes | NotesPortal</title>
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
                    <li class="nav-item"><a class="nav-link active" href="upload.jsp"><i class="fa-solid fa-cloud-arrow-up me-1"></i> Upload Notes</a></li>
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

    <!-- Main Container -->
    <div class="container my-5">
        <div class="row">
            <div class="col-lg-8 mx-auto">
                
                <!-- Back Link -->
                <div class="mb-4">
                    <a href="dashboard.jsp" class="text-decoration-none text-muted"><i class="fa-solid fa-arrow-left-long me-2"></i>Back to Dashboard</a>
                </div>

                <!-- Alert Messages -->
                <%
                    String error = request.getParameter("error");
                    if (error != null) {
                %>
                        <div class="alert alert-danger alert-dismissible fade show" role="alert">
                            <i class="fa-solid fa-circle-exclamation me-2"></i><%= error %>
                            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                        </div>
                <%
                    }
                %>

                <!-- Form Card -->
                <div class="card border border-light-subtle shadow-sm rounded-3 overflow-hidden">
                    <div class="auth-header py-4 text-start px-4">
                        <h4 class="fw-bold mb-0 text-white"><i class="fa-solid fa-cloud-arrow-up me-2"></i>Share Your Study Notes</h4>
                        <p class="mb-0 small opacity-75">Upload lecture notes, summaries, or slides (PDF, DOC, DOCX, PPT, PPTX up to 10MB)</p>
                    </div>
                    
                    <div class="card-body p-4">
                        <form action="UploadServlet" method="post" enctype="multipart/form-data" id="uploadForm" novalidate>
                            
                            <!-- Note Title -->
                            <div class="mb-3">
                                <label for="title" class="form-label fw-semibold">Note Title</label>
                                <input type="text" class="form-control" id="title" name="title" placeholder="e.g. Data Structures & Algorithms Revision Guide" required>
                            </div>

                            <!-- Subject Selector -->
                            <div class="mb-3">
                                <label for="subject" class="form-label fw-semibold">Subject / Category</label>
                                <select class="form-select" id="subject" name="subject" required>
                                    <option value="" selected disabled>Select subject...</option>
                                    <option value="Computer Science">Computer Science</option>
                                    <option value="Mathematics">Mathematics</option>
                                    <option value="Physics">Physics</option>
                                    <option value="Chemistry">Chemistry</option>
                                    <option value="Business & Finance">Business & Finance</option>
                                    <option value="Literature & Arts">Literature & Arts</option>
                                    <option value="Engineering">Engineering</option>
                                    <option value="Medical Sciences">Medical Sciences</option>
                                    <option value="Other">Other</option>
                                </select>
                            </div>

                            <!-- Description -->
                            <div class="mb-3">
                                <label for="description" class="form-label fw-semibold">Description (Optional)</label>
                                <textarea class="form-control" id="description" name="description" rows="4" placeholder="Briefly describe what this note covers..."></textarea>
                            </div>

                            <!-- File Chooser -->
                            <div class="mb-4">
                                <label for="fileInput" class="form-label fw-semibold">Select Note File</label>
                                <input class="form-control" type="file" id="fileInput" name="file" accept=".pdf,.docx,.doc,.ppt,.pptx" required>
                                <div class="form-text text-muted mt-1">Allowed formats: PDF, DOC, DOCX, PPT, PPTX. Size limit: 10MB.</div>
                            </div>

                            <!-- Submit button -->
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary-custom py-2.5">
                                    <i class="fa-solid fa-cloud-arrow-up me-2"></i>Publish Notes
                                </button>
                                <a href="dashboard.jsp" class="btn btn-secondary-custom">Cancel</a>
                            </div>

                        </form>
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
    <!-- Validation JS -->
    <script src="js/validation.js"></script>
</body>
</html>
