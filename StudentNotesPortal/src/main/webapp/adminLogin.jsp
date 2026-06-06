<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login | NotesPortal</title>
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
    <nav class="navbar navbar-expand-lg navbar-custom">
        <div class="container">
            <a class="navbar-brand" href="index.jsp">
                <i class="fa-solid fa-graduation-cap me-2"></i>NotesPortal
            </a>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><a class="nav-link" href="index.jsp"><i class="fa-solid fa-house me-1"></i> Home</a></li>
                    <li class="nav-item"><a class="nav-link" href="login.jsp"><i class="fa-solid fa-user me-1"></i> Student Login</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <!-- Admin Login Container -->
    <div class="container">
        <div class="auth-container">
            
            <!-- Alert message display (Errors) -->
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

            <!-- Auth Card -->
            <div class="auth-card border border-dark-subtle shadow-lg">
                <!-- Administrative themed header -->
                <div class="auth-header" style="background: linear-gradient(135deg, #1e293b, #475569);">
                    <h3 class="fw-bold mb-0"><i class="fa-solid fa-user-shield me-2 text-warning"></i>Admin Portal</h3>
                    <p class="mb-0 small opacity-75">Sign in to moderate users and notes</p>
                </div>
                
                <div class="card-body p-4 bg-white">
                    <form action="LoginServlet" method="post">
                        
                        <!-- Role (Admin) -->
                        <input type="hidden" name="role" value="admin">

                        <!-- Username -->
                        <div class="mb-3">
                            <label for="email" class="form-label fw-semibold text-secondary">Admin Username</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="fa-solid fa-user-gear text-muted"></i></span>
                                <input type="text" class="form-control" id="email" name="email" placeholder="e.g. admin" required>
                            </div>
                        </div>

                        <!-- Password -->
                        <div class="mb-4">
                            <label for="password" class="form-label fw-semibold text-secondary">Password</label>
                            <div class="input-group">
                                <span class="input-group-text bg-white"><i class="fa-solid fa-lock text-muted"></i></span>
                                <input type="password" class="form-control" id="password" name="password" placeholder="Admin Password" required>
                                <button class="btn btn-outline-secondary" type="button" id="togglePassBtn" onclick="togglePasswordVisibility('password', 'togglePassBtn')">
                                    <i class="fa-solid fa-eye"></i>
                                </button>
                            </div>
                        </div>

                        <!-- Submit Button -->
                        <button type="submit" class="btn btn-dark w-100 py-2.5 mb-3 fw-bold" style="background-color: #1e293b;">
                            <i class="fa-solid fa-right-to-bracket me-2"></i>Access Console
                        </button>
                        
                        <div class="text-center">
                            <a href="login.jsp" class="text-decoration-none small text-primary fw-semibold">
                                <i class="fa-solid fa-arrow-left me-1"></i>Back to Student Login
                            </a>
                        </div>
                    </form>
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
