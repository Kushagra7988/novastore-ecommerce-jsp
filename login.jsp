<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="includes/db.jsp" %>
<%
    // If user is already logged in, redirect directly to products store
    if (session.getAttribute("userId") != null) {
        response.sendRedirect("products.jsp");
        return;
    }

    String error = request.getParameter("error");
    String msg = request.getParameter("msg");
    String activeTab = request.getParameter("tab");
    if (activeTab == null || activeTab.isEmpty()) {
        activeTab = "login";
    }

    // Quick Live Database Diagnostic check on page load
    boolean isDbConnected = false;
    String dbDiagMessage = "";
    Connection testConn = null;
    try {
        testConn = getConnection();
        // Check if users table exists
        DatabaseMetaData meta = testConn.getMetaData();
        ResultSet tables = meta.getTables(null, null, "users", null);
        if (tables.next()) {
            isDbConnected = true;
            dbDiagMessage = "Connected (" + DB_HOST + ":" + DB_PORT + " / " + DB_NAME + ")";
        } else {
            dbDiagMessage = "Connected to MySQL, but 'users' table is missing. Run DB Setup below.";
        }
        tables.close();
    } catch (Exception ex) {
        isDbConnected = false;
        String m = ex.getMessage();
        if (m == null) m = ex.toString();
        if (m.contains("Communications link failure") || m.contains("Connection refused")) {
            dbDiagMessage = "MySQL Server is not running on port " + DB_PORT + ". (Start MySQL service via Windows Services).";
        } else if (m.contains("Access denied")) {
            dbDiagMessage = "MySQL password incorrect for user '" + DB_USER + "'. Update password in DB Setup.";
        } else if (m.contains("Unknown database")) {
            dbDiagMessage = "Database '" + DB_NAME + "' does not exist. Click 'DB Setup' to create it.";
        } else if (m.contains("ClassNotFoundException")) {
            dbDiagMessage = "MySQL Connector JAR missing in Tomcat 'lib' directory.";
        } else {
            dbDiagMessage = m;
        }
    } finally {
        closeQuietly(testConn);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign In / Register - NovaStore</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/styles.css" rel="stylesheet">
</head>
<body class="bg-light">

    <!-- Top Navigation Bar -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark py-2">
        <div class="container">
            <a class="navbar-brand fw-bold text-white d-flex align-items-center" href="products.jsp">
                <i class="bi bi-bag-check-fill text-primary me-2 fs-4"></i>NovaStore
            </a>
            <div class="ms-auto d-flex align-items-center gap-2">
                <a href="setup_db.jsp" class="btn btn-sm btn-outline-warning">
                    <i class="bi bi-database-fill-gear me-1"></i>DB Setup
                </a>
                <a href="products.jsp" class="btn btn-sm btn-outline-light">
                    <i class="bi bi-shop me-1"></i>Browse Store
                </a>
            </div>
        </div>
    </nav>

    <div class="container">
        <div class="auth-container">

            <!-- Live Database Status Banner -->
            <div class="mb-3">
                <% if (isDbConnected) { %>
                    <div class="alert alert-success py-2 px-3 d-flex align-items-center justify-content-between small border-0 shadow-sm mb-2">
                        <span><i class="bi bi-check-circle-fill text-success me-2"></i><strong>Database:</strong> <%= dbDiagMessage %></span>
                        <span class="badge bg-success">Online</span>
                    </div>
                <% } else { %>
                    <div class="alert alert-danger py-2 px-3 small border-0 shadow-sm mb-2">
                        <div class="d-flex align-items-center justify-content-between mb-1">
                            <span><i class="bi bi-exclamation-triangle-fill text-danger me-2"></i><strong>Database Offline:</strong></span>
                            <span class="badge bg-danger">Action Required</span>
                        </div>
                        <div class="text-secondary mb-2" style="font-size: 0.82rem;"><%= dbDiagMessage %></div>
                        <a href="setup_db.jsp" class="btn btn-danger btn-sm py-1 px-3 fw-semibold">
                            <i class="bi bi-wrench-adjustable me-1"></i>Open Database Setup &amp; Diagnostics
                        </a>
                    </div>
                <% } %>
            </div>

            <!-- System Feedback Alerts -->
            <% if (error != null) { %>
                <div class="alert alert-danger alert-dismissible fade show border-0 shadow-sm" role="alert">
                    <i class="bi bi-exclamation-octagon-fill me-2"></i>
                    <% 
                        if ("invalid_credentials".equals(error)) {
                            out.print("Invalid username/email or password. Please try again.");
                        } else if ("user_exists".equals(error)) {
                            out.print("A user with this username or email already exists. Please sign in or use another username.");
                        } else if ("db_error".equals(error)) {
                            String errDetail = (String) session.getAttribute("db_error_detail");
                            session.removeAttribute("db_error_detail");
                            out.print("<strong>Database Connection Failed:</strong><br>");
                            if (errDetail != null && !errDetail.isEmpty()) {
                                out.print("<div class='mt-1 small bg-dark bg-opacity-10 p-2 rounded'><code>" + errDetail + "</code></div>");
                            }
                            out.print("<div class='mt-2 small'>Please open <a href='setup_db.jsp' class='alert-link fw-bold'>DB Setup</a> to check your MySQL connection &amp; password.</div>");
                        } else if ("unauthorized".equals(error)) {
                            out.print("Please sign in first to access your order history or checkout.");
                        } else {
                            out.print(error);
                        }
                    %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <% if (msg != null) { %>
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm" role="alert">
                    <i class="bi bi-check-circle-fill me-2"></i>
                    <% 
                        if ("registered".equals(msg)) {
                            out.print("Registration successful! You are now logged in.");
                        } else if ("logged_out".equals(msg)) {
                            out.print("You have been logged out securely.");
                        } else {
                            out.print(msg);
                        }
                    %>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Authentication Card -->
            <div class="card auth-card shadow-sm">
                <div class="card-body p-4 p-md-5">

                    <div class="text-center mb-4">
                        <div class="d-inline-flex align-items-center justify-content-center bg-primary-subtle text-primary rounded-circle mb-3" style="width: 60px; height: 60px;">
                            <i class="bi bi-person-fill-lock fs-3"></i>
                        </div>
                        <h3 class="fw-bold text-dark mb-1">Welcome to NovaStore</h3>
                        <p class="text-muted small">Sign in to your account or create a new profile</p>
                    </div>

                    <!-- Dual Feature Tabs: Login & Register -->
                    <ul class="nav nav-pills nav-fill mb-4 p-1 bg-light rounded-3" id="authTabs" role="tablist">
                        <li class="nav-item" role="presentation">
                            <button class="nav-link <%= !"register".equals(activeTab) ? "active" : "" %>" id="pills-login-tab" data-bs-toggle="pill" data-bs-target="#pills-login" type="button" role="tab" aria-controls="pills-login" aria-selected="<%= !"register".equals(activeTab) %>">
                                <i class="bi bi-box-arrow-in-right me-1"></i>Sign In
                            </button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link <%= "register".equals(activeTab) ? "active" : "" %>" id="pills-register-tab" data-bs-toggle="pill" data-bs-target="#pills-register" type="button" role="tab" aria-controls="pills-register" aria-selected="<%= "register".equals(activeTab) %>">
                                <i class="bi bi-person-plus-fill me-1"></i>Register
                            </button>
                        </li>
                    </ul>

                    <div class="tab-content" id="authTabsContent">
                        
                        <!-- TAB 1: LOGIN FEATURE -->
                        <div class="tab-pane fade <%= !"register".equals(activeTab) ? "show active" : "" %>" id="pills-login" role="tabpanel" aria-labelledby="pills-login-tab">
                            <form id="loginForm" method="POST" action="login_action.jsp" novalidate>
                                <input type="hidden" name="action" value="login">

                                <div class="mb-3">
                                    <label for="loginUsername" class="form-label fw-semibold">Username or Email</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-person"></i></span>
                                        <input type="text" class="form-control" id="loginUsername" name="username" placeholder="Enter username or email" required>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <div class="d-flex justify-content-between align-items-center mb-1">
                                        <label for="loginPassword" class="form-label fw-semibold mb-0">Password</label>
                                    </div>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                        <input type="password" class="form-control" id="loginPassword" name="password" placeholder="Enter password" required>
                                        <button class="btn btn-outline-secondary toggle-password" type="button"><i class="bi bi-eye"></i></button>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mb-4">
                                    <div class="form-check">
                                        <input class="form-check-input" type="checkbox" id="rememberMe" checked>
                                        <label class="form-check-label small text-muted" for="rememberMe">Remember me</label>
                                    </div>
                                    <a href="javascript:void(0)" class="small text-decoration-none" onclick="fillDemoCredentials()">Use Demo Account</a>
                                </div>

                                <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm mb-3">
                                    <i class="bi bi-box-arrow-in-right me-2"></i>Sign In
                                </button>
                            </form>

                            <!-- Demo Quick Login Helper -->
                            <div class="p-3 bg-light rounded-3 text-center border">
                                <small class="text-muted d-block mb-1">Quick Testing Credentials:</small>
                                <code class="fw-bold">demo</code> / <code class="fw-bold">demo123</code>
                                <div class="mt-2">
                                    <button type="button" class="btn btn-sm btn-outline-secondary" onclick="fillDemoCredentials()">
                                        <i class="bi bi-lightning-charge me-1"></i>Auto-Fill Demo
                                    </button>
                                </div>
                            </div>
                        </div>

                        <!-- TAB 2: REGISTER FEATURE -->
                        <div class="tab-pane fade <%= "register".equals(activeTab) ? "show active" : "" %>" id="pills-register" role="tabpanel" aria-labelledby="pills-register-tab">
                            <form id="registerForm" method="POST" action="login_action.jsp" novalidate>
                                <input type="hidden" name="action" value="register">

                                <div class="mb-3">
                                    <label for="regFullname" class="form-label fw-semibold">Full Name</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-card-text"></i></span>
                                        <input type="text" class="form-control" id="regFullname" name="full_name" placeholder="John Doe" required>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label for="regUsername" class="form-label fw-semibold">Username</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-at"></i></span>
                                        <input type="text" class="form-control" id="regUsername" name="username" placeholder="johndoe" required>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                    <small class="text-muted">3-20 characters, letters, numbers, and underscores only.</small>
                                </div>

                                <div class="mb-3">
                                    <label for="regEmail" class="form-label fw-semibold">Email Address</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                                        <input type="email" class="form-control" id="regEmail" name="email" placeholder="john@example.com" required>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label for="regPassword" class="form-label fw-semibold">Password</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                                        <input type="password" class="form-control" id="regPassword" name="password" placeholder="At least 6 characters" required>
                                        <button class="btn btn-outline-secondary toggle-password" type="button"><i class="bi bi-eye"></i></button>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label for="regConfirmPassword" class="form-label fw-semibold">Confirm Password</label>
                                    <div class="input-group">
                                        <span class="input-group-text"><i class="bi bi-lock-fill"></i></span>
                                        <input type="password" class="form-control" id="regConfirmPassword" name="confirm_password" placeholder="Repeat password" required>
                                        <div class="invalid-feedback"></div>
                                    </div>
                                </div>

                                <div class="mb-3 form-check">
                                    <input type="checkbox" class="form-check-input" id="regAgree" required>
                                    <label class="form-check-label small text-muted" for="regAgree">
                                        I agree to the <a href="javascript:void(0)" class="text-decoration-none">Terms of Service</a> & Privacy Policy
                                    </label>
                                    <div class="invalid-feedback"></div>
                                </div>

                                <button type="submit" class="btn btn-success w-100 py-2 fw-semibold shadow-sm">
                                    <i class="bi bi-person-check-fill me-2"></i>Create Account
                                </button>
                            </form>
                        </div>

                    </div>

                </div>
            </div>

            <!-- Footer note -->
            <div class="text-center mt-4 text-muted small">
                &copy; NovaStore E-Commerce Platform &bull; Built with JSP, JavaScript, Bootstrap & MySQL
            </div>

        </div>
    </div>

    <!-- Bootstrap 5 JS Bundle -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Custom Authentication JS -->
    <script src="js/auth.js"></script>
    <script>
        function fillDemoCredentials() {
            document.getElementById('loginUsername').value = 'demo';
            document.getElementById('loginPassword').value = 'demo123';
        }
    </script>
</body>
</html>
