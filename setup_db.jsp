<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<%@ include file="includes/db.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Database Setup & Diagnostics - NovaStore</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/styles.css" rel="stylesheet">
</head>
<body class="bg-light">

<%
    String reqHost = request.getParameter("db_host");
    String host = (reqHost != null && !reqHost.trim().isEmpty()) ? reqHost : DB_HOST;

    String reqPort = request.getParameter("db_port");
    String port = (reqPort != null && !reqPort.trim().isEmpty()) ? reqPort : DB_PORT;

    String reqName = request.getParameter("db_name");
    String dbName = (reqName != null && !reqName.trim().isEmpty()) ? reqName : DB_NAME;

    String reqUser = request.getParameter("db_user");
    String user = (reqUser != null && !reqUser.trim().isEmpty()) ? reqUser : DB_USER;

    String pass = request.getParameter("db_pass");
    if (pass == null) {
        pass = DB_PASS != null ? DB_PASS : "";
    }

    String action = request.getParameter("action");

    // Quick Live Probe to check if MySQL port is open and server is listening
    boolean canConnectServer = false;
    String serverProbeMessage = "";
    Connection probeConn = null;
    try {
        String testUrl = "jdbc:mysql://" + host + ":" + port + "/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&connectTimeout=2000";
        try { Class.forName("com.mysql.cj.jdbc.Driver"); } catch(Exception e) { Class.forName("com.mysql.jdbc.Driver"); }
        probeConn = DriverManager.getConnection(testUrl, user, pass);
        canConnectServer = true;
        serverProbeMessage = "MySQL Server is active and reachable!";
    } catch (Exception ex) {
        canConnectServer = false;
        String em = ex.getMessage() != null ? ex.getMessage() : ex.toString();
        if (em.contains("Communications link failure") || em.contains("Connection refused") || em.contains("10013") || em.contains("10061")) {
            serverProbeMessage = "MySQL Server is NOT RUNNING on " + host + ":" + port + ". The Windows MySQL service needs to be started.";
        } else if (em.contains("Access denied")) {
            serverProbeMessage = "MySQL Server is running, but the PASSWORD entered for user '" + user + "' was rejected.";
        } else if (em.contains("ClassNotFoundException")) {
            serverProbeMessage = "MySQL Connector JAR is missing in Tomcat 'lib' or WEB-INF/lib.";
        } else {
            serverProbeMessage = em;
        }
    } finally {
        closeQuietly(probeConn);
    }
%>

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-9">

            <!-- Real-time Probe Diagnostic Banner -->
            <% if (!canConnectServer) { %>
                <div class="alert alert-danger border-0 shadow-sm p-4 mb-4">
                    <div class="d-flex align-items-start">
                        <i class="bi bi-exclamation-octagon-fill text-danger fs-2 me-3 mt-1"></i>
                        <div>
                            <h5 class="fw-bold text-danger mb-1">MySQL Connection Issue Detected</h5>
                            <p class="mb-2 text-dark"><%= serverProbeMessage %></p>
                            <hr class="my-2">
                            <div class="small">
                                <strong>Common Solutions:</strong>
                                <ul class="mb-0 mt-1">
                                    <% if (serverProbeMessage.contains("NOT RUNNING")) { %>
                                        <li><strong>Start MySQL Service in Windows:</strong> Open Start Menu &rarr; Type <code>services.msc</code> &rarr; Find <strong>MySQL80</strong> (or <strong>MySQL</strong>) &rarr; Right Click &rarr; <strong>Start</strong>.</li>
                                        <li><strong>Or via Command Prompt (Admin):</strong> Run <code>net start MySQL80</code> (or <code>net start MySQL</code>).</li>
                                        <li>If you use XAMPP, open the XAMPP Control Panel and click <strong>Start</strong> next to MySQL.</li>
                                    <% } else if (serverProbeMessage.contains("PASSWORD")) { %>
                                        <li><strong>Incorrect Password:</strong> Type your actual MySQL root password into the <strong>Password</strong> field below and click <em>Run Database Setup</em>.</li>
                                    <% } else if (serverProbeMessage.contains("JAR")) { %>
                                        <li>Copy <code>mysql-connector-j-*.jar</code> into Tomcat's <code>lib/</code> directory and restart Tomcat.</li>
                                    <% } %>
                                </ul>
                            </div>
                        </div>
                    </div>
                </div>
            <% } else { %>
                <div class="alert alert-success border-0 shadow-sm py-2 px-3 mb-4 d-flex align-items-center justify-content-between">
                    <div>
                        <i class="bi bi-check-circle-fill text-success me-2"></i>
                        <strong>MySQL Connection Active:</strong> Server at <code><%= host %>:<%= port %></code> responded successfully with user <code><%= user %></code>.
                    </div>
                    <span class="badge bg-success">Ready</span>
                </div>
            <% } %>

            <!-- Header Card -->
            <div class="card shadow-sm border-0 mb-4">
                <div class="card-body p-4 text-center bg-primary text-white rounded-top">
                    <h2 class="fw-bold mb-1"><i class="bi bi-database-fill-gear me-2"></i>NovaStore Database Setup &amp; Diagnostics</h2>
                    <p class="mb-0 opacity-75">Automatically creates tables, seeds 50 demo products, and saves your database configuration</p>
                </div>
                <div class="card-body p-4">
                    <p class="text-muted">
                        Configure your database credentials below. When you run this setup, it will create the <code><%= dbName %></code> database, create all required tables (<code>users</code>, <code>products</code>, <code>orders</code>, <code>order_items</code>), seed all 50 demo products, and <strong>automatically save your working password</strong> into <code>WEB-INF/db.properties</code>.
                    </p>

                    <!-- Connection Form -->
                    <form method="POST" action="setup_db.jsp" class="row g-3 mb-4">
                        <input type="hidden" name="action" value="run_setup">

                        <div class="col-md-4">
                            <label class="form-label fw-semibold">DB Host</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-hdd-network"></i></span>
                                <input type="text" name="db_host" class="form-control" value="<%= host %>" required>
                            </div>
                        </div>

                        <div class="col-md-2">
                            <label class="form-label fw-semibold">Port</label>
                            <input type="text" name="db_port" class="form-control" value="<%= port %>" required>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Database Name</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-database"></i></span>
                                <input type="text" name="db_name" class="form-control" value="<%= dbName %>" required>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Username</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-person"></i></span>
                                <input type="text" name="db_user" class="form-control" value="<%= user %>" required>
                            </div>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Password</label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="bi bi-key"></i></span>
                                <input type="password" name="db_pass" class="form-control" value="<%= pass %>" placeholder="Enter MySQL root password">
                            </div>
                            <small class="text-muted">Enter your MySQL root password (leave blank only if root has no password)</small>
                        </div>

                        <div class="col-12 text-center pt-2">
                            <button type="submit" class="btn btn-primary btn-lg px-5 shadow-sm">
                                <i class="bi bi-play-circle-fill me-2"></i>Run Database Setup &amp; Save Credentials
                            </button>
                        </div>
                    </form>

                    <!-- Processing Result Output -->
                    <%
                        if ("run_setup".equals(action)) {
                            List<String> logs = new ArrayList<String>();
                            boolean success = false;
                            int insertedProducts = 0;
                            Connection conn = null;
                            Statement stmt = null;

                            try {
                                // 1. Load Driver
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                } catch (ClassNotFoundException e1) {
                                    Class.forName("com.mysql.jdbc.Driver");
                                }
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> MySQL JDBC Driver loaded successfully.</span>");

                                // 2. Connect to MySQL server (without DB) to create DB
                                String serverUrl = "jdbc:mysql://" + host + ":" + port + "/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                                conn = DriverManager.getConnection(serverUrl, user, pass);
                                stmt = conn.createStatement();
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Connected to MySQL server at " + host + ":" + port + ".</span>");

                                // 3. Create Database
                                stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS " + dbName);
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Database '<strong>" + dbName + "</strong>' verified/created.</span>");
                                stmt.close();
                                conn.close();

                                // 4. Connect to target Database
                                String dbUrl = "jdbc:mysql://" + host + ":" + port + "/" + dbName + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                                conn = DriverManager.getConnection(dbUrl, user, pass);
                                stmt = conn.createStatement();

                                // 5. Create Table 1: Users (for register and login)
                                String sqlUsers = "CREATE TABLE IF NOT EXISTS users ("
                                        + "id INT AUTO_INCREMENT PRIMARY KEY, "
                                        + "username VARCHAR(50) NOT NULL UNIQUE, "
                                        + "email VARCHAR(100) NOT NULL UNIQUE, "
                                        + "password VARCHAR(255) NOT NULL, "
                                        + "full_name VARCHAR(100) NOT NULL, "
                                        + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                                        + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
                                stmt.executeUpdate(sqlUsers);
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Table '<strong>users</strong>' (Register & Login) verified/created.</span>");

                                // 6. Create Table 2: Products
                                String sqlProducts = "CREATE TABLE IF NOT EXISTS products ("
                                        + "id INT AUTO_INCREMENT PRIMARY KEY, "
                                        + "name VARCHAR(150) NOT NULL, "
                                        + "category VARCHAR(60) NOT NULL, "
                                        + "price DECIMAL(10,2) NOT NULL, "
                                        + "stock INT NOT NULL DEFAULT 20, "
                                        + "rating DECIMAL(2,1) DEFAULT 4.5, "
                                        + "image_url VARCHAR(500) NOT NULL, "
                                        + "description TEXT, "
                                        + "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP"
                                        + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
                                stmt.executeUpdate(sqlProducts);
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Table '<strong>products</strong>' verified/created.</span>");

                                // 7. Create Orders & Order Items Tables (for Order History)
                                String sqlOrders = "CREATE TABLE IF NOT EXISTS orders ("
                                        + "id INT AUTO_INCREMENT PRIMARY KEY, "
                                        + "order_number VARCHAR(40) NOT NULL UNIQUE, "
                                        + "user_id INT NOT NULL, "
                                        + "total_amount DECIMAL(10,2) NOT NULL, "
                                        + "shipping_name VARCHAR(100) NOT NULL, "
                                        + "shipping_address TEXT NOT NULL, "
                                        + "payment_method VARCHAR(50) NOT NULL, "
                                        + "status VARCHAR(30) DEFAULT 'Processing', "
                                        + "order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, "
                                        + "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE"
                                        + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
                                stmt.executeUpdate(sqlOrders);

                                String sqlOrderItems = "CREATE TABLE IF NOT EXISTS order_items ("
                                        + "id INT AUTO_INCREMENT PRIMARY KEY, "
                                        + "order_id INT NOT NULL, "
                                        + "product_id INT NOT NULL, "
                                        + "product_name VARCHAR(150) NOT NULL, "
                                        + "price DECIMAL(10,2) NOT NULL, "
                                        + "quantity INT NOT NULL, "
                                        + "subtotal DECIMAL(10,2) NOT NULL, "
                                        + "FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE"
                                        + ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4";
                                stmt.executeUpdate(sqlOrderItems);
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Tables '<strong>orders</strong>' & '<strong>order_items</strong>' (Order History) verified/created.</span>");

                                // 8. Insert Default Demo User if not exists
                                String checkUserSql = "SELECT COUNT(*) FROM users WHERE username = 'demo'";
                                ResultSet rsUser = stmt.executeQuery(checkUserSql);
                                if (rsUser.next() && rsUser.getInt(1) == 0) {
                                    String insertUser = "INSERT INTO users (username, email, password, full_name) VALUES ('demo', 'demo@novastore.com', 'demo123', 'Demo Customer')";
                                    Statement userStmt = conn.createStatement();
                                    userStmt.executeUpdate(insertUser);
                                    userStmt.close();
                                    logs.add("<span class='text-info'><i class='bi bi-person-check'></i> Created default demo account &rarr; Username: <code>demo</code>, Password: <code>demo123</code></span>");
                                }
                                rsUser.close();

                                // 9. Check if products already seeded
                                ResultSet rsProd = stmt.executeQuery("SELECT COUNT(*) FROM products");
                                int currentCount = 0;
                                if (rsProd.next()) {
                                    currentCount = rsProd.getInt(1);
                                }
                                rsProd.close();

                                if (currentCount < 50) {
                                    stmt.executeUpdate("DELETE FROM products");
                                    stmt.executeUpdate("ALTER TABLE products AUTO_INCREMENT = 1");

                                    String insertProdSQL = "INSERT INTO products (name, category, price, stock, rating, image_url, description) VALUES (?, ?, ?, ?, ?, ?, ?)";
                                    PreparedStatement pstmt = conn.prepareStatement(insertProdSQL);

                                    String[][] demoProducts = {
                                        // Electronics (10)
                                        {"Apple MacBook Air M2", "Electronics", "1099.99", "18", "4.9", "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=500&auto=format&fit=crop&q=80", "13.6-inch Liquid Retina display, 8GB unified memory, 256GB SSD storage, backlit keyboard with Touch ID."},
                                        {"Sony WH-1000XM5 Wireless Headphones", "Electronics", "398.00", "25", "4.8", "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&auto=format&fit=crop&q=80", "Industry-leading noise canceling with two processors and 8 microphones, crystal clear hands-free calling."},
                                        {"Samsung Galaxy Watch 6", "Electronics", "279.99", "30", "4.6", "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500&auto=format&fit=crop&q=80", "Advanced sleep coaching, ECG monitoring, sapphire crystal glass display, LTE & Bluetooth connectivity."},
                                        {"Dell UltraSharp 27\" 4K Monitor", "Electronics", "549.99", "12", "4.7", "https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=500&auto=format&fit=crop&q=80", "IPS Black technology with 2000:1 contrast ratio, 98% DCI-P3 color coverage and built-in USB-C hub."},
                                        {"Logitech MX Master 3S Mouse", "Electronics", "99.99", "45", "4.8", "https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=500&auto=format&fit=crop&q=80", "Quiet clicks, 8K DPI track-on-glass sensor, ergonomic shape, and MagSpeed electromagnetic scrolling."},
                                        {"Keychron K2 Mechanical Keyboard", "Electronics", "89.99", "34", "4.7", "https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=500&auto=format&fit=crop&q=80", "Compact 75% wireless mechanical keyboard with RGB backlighting and hot-swappable Gateron G Pro switches."},
                                        {"SanDisk 1TB Extreme Portable SSD", "Electronics", "109.99", "50", "4.6", "https://images.unsplash.com/photo-1597872200969-2b65d56bd16b?w=500&auto=format&fit=crop&q=80", "Up to 1050MB/s read speeds, 2-meter drop protection, IP55 water and dust resistance."},
                                        {"JBL Charge 5 Waterproof Speaker", "Electronics", "149.95", "40", "4.7", "https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=500&auto=format&fit=crop&q=80", "Bold JBL Original Pro Sound, 20 hours of playtime, built-in powerbank to charge external devices."},
                                        {"Anker PowerCore 20000mAh Power Bank", "Electronics", "49.99", "60", "4.8", "https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=500&auto=format&fit=crop&q=80", "Ultra-high capacity battery pack delivering multiple full recharges for iPhones, Galaxies, and tablets."},
                                        {"Sony Alpha 7 IV Full-Frame Camera", "Electronics", "2498.00", "8", "4.9", "https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=500&auto=format&fit=crop&q=80", "33MP Exmor R CMOS sensor, 4K 60p recording, real-time eye AF for humans, animals, and birds."},

                                        // Fashion & Apparel (10)
                                        {"Vintage Leather Biker Jacket", "Fashion", "189.99", "22", "4.6", "https://images.unsplash.com/photo-1551028719-00167b16eac5?w=500&auto=format&fit=crop&q=80", "100% genuine full-grain lambskin leather with heavy-duty YKK asymmetrical zippers."},
                                        {"Levi's 511 Slim Fit Stretch Jeans", "Fashion", "69.50", "55", "4.5", "https://images.unsplash.com/photo-1542272604-780c96856592?w=500&auto=format&fit=crop&q=80", "Classic slim fit jeans with added stretch for all-day comfort and authentic denim wash."},
                                        {"Nike Air Max 270 Lifestyle Shoes", "Fashion", "159.99", "35", "4.8", "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500&auto=format&fit=crop&q=80", "Nike's biggest heel Air unit yet delivers super-soft bouncy stride and lightweight mesh upper."},
                                        {"Organic Cotton Crewneck T-Shirt", "Fashion", "29.99", "80", "4.7", "https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=500&auto=format&fit=crop&q=80", "100% certified organic ring-spun combed cotton. Pre-shrunk for the ideal tailored drape."},
                                        {"Ray-Ban Classic Polarized Aviator", "Fashion", "174.00", "28", "4.7", "https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=500&auto=format&fit=crop&q=80", "Timeless gold metal frame with polarized G-15 green crystal lenses providing 100% UV protection."},
                                        {"Fossil Minimalist Chronograph Watch", "Fashion", "135.00", "20", "4.6", "https://images.unsplash.com/photo-1524805444758-089113d48a6d?w=500&auto=format&fit=crop&q=80", "Smoke-tone stainless steel case with blue satin dial, quartz movement, and matching mesh strap."},
                                        {"Herschel Little America Backpack", "Fashion", "109.99", "32", "4.7", "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500&auto=format&fit=crop&q=80", "Signature striped fabric liner, padded 15-inch fleece-lined laptop sleeve, magnetic strap closures."},
                                        {"Pure Merino Wool Turtleneck Sweater", "Fashion", "89.00", "24", "4.8", "https://images.unsplash.com/photo-1620799140408-edc6dcb6d633?w=500&auto=format&fit=crop&q=80", "Fine-gauge Australian merino wool. Naturally moisture-wicking, odor-resistant, and breathable."},
                                        {"Allbirds Wool Runner Sneakers", "Fashion", "110.00", "30", "4.6", "https://images.unsplash.com/photo-1560769629-975ec94e6a86?w=500&auto=format&fit=crop&q=80", "Eco-friendly sneakers crafted from soft ZQ Merino wool and sugarcane SweetFoam sole."},
                                        {"Water-Resistant Classic Trench Coat", "Fashion", "169.95", "15", "4.5", "https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=500&auto=format&fit=crop&q=80", "Double-breasted timeless silhouette with storm flap, removable waist belt, and plaid interior lining."},

                                        // Home & Kitchen (10)
                                        {"Breville Barista Touch Espresso Machine", "Home", "999.95", "10", "4.9", "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=500&auto=format&fit=crop&q=80", "Touchscreen automation with pre-programmed cafe drinks, auto-milk texturing, and 3-second heat-up."},
                                        {"Ninja Air Fryer XL 5.5 Quart", "Home", "119.99", "45", "4.8", "https://images.unsplash.com/photo-1585515320310-259814833e62?w=500&auto=format&fit=crop&q=80", "Cook with up to 75% less fat than traditional frying methods. Ceramic-coated nonstick basket."},
                                        {"Le Creuset Enamelled Dutch Oven 5.5 Qt", "Home", "420.00", "14", "4.9", "https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=500&auto=format&fit=crop&q=80", "Cast iron signature round oven that offers superior heat retention and colorful durable enamel."},
                                        {"iRobot Roomba j7+ Self-Emptying Robot", "Home", "649.99", "16", "4.7", "https://images.unsplash.com/photo-1518770660439-4636190af475?w=500&auto=format&fit=crop&q=80", "Avoids pet waste and cords with PrecisionVision navigation. Empties into Clean Base for 60 days."},
                                        {"KitchenAid Artisan 5-Qt Stand Mixer", "Home", "449.99", "20", "4.9", "https://images.unsplash.com/photo-1594385208974-2e75f8d7bb48?w=500&auto=format&fit=crop&q=80", "10 speeds for nearly any task or recipe, with flat beater, dough hook, and wire whip included."},
                                        {"Vitamix 5200 Professional-Grade Blender", "Home", "399.95", "25", "4.8", "https://images.unsplash.com/photo-1570222094114-d054a817e56b?w=500&auto=format&fit=crop&q=80", "Self-cleaning 64-ounce container, variable speed control, aircraft-grade hardened stainless steel blades."},
                                        {"Fellow Stagg EKG Electric Pour-Over Kettle", "Home", "165.00", "30", "4.8", "https://images.unsplash.com/photo-1544816155-12df9643f363?w=500&auto=format&fit=crop&q=80", "Precision gooseneck spout, variable temperature dial, LCD screen, and 60-minute temperature hold."},
                                        {"Dyson Purifier Hot+Cool HEPA Fan", "Home", "549.99", "12", "4.6", "https://images.unsplash.com/photo-1585771724684-38269d6639fd?w=500&auto=format&fit=crop&q=80", "Captures 99.97% of particles as small as 0.3 microns. Purifies, heats, and cools intelligently."},
                                        {"Handcrafted Ceramic 16-Piece Dinner Set", "Home", "89.99", "35", "4.6", "https://images.unsplash.com/photo-1610701596007-11502861dcfa?w=500&auto=format&fit=crop&q=80", "Modern matte grey stoneware dining set includes plates, salad bowls, and matching cereal cups."},
                                        {"Philips Hue Smart Color Bulb Starter Kit", "Home", "199.99", "28", "4.7", "https://images.unsplash.com/photo-1550985616-10810253b84d?w=500&auto=format&fit=crop&q=80", "16 million colors and shades of white. Includes 4 smart LED bulbs and the smart Hue Bridge controller."},

                                        // Sports & Fitness (8)
                                        {"Manduka PRO Yoga Mat 6mm", "Sports", "128.00", "40", "4.8", "https://images.unsplash.com/photo-1545205597-3d9d02c29597?w=500&auto=format&fit=crop&q=80", "Ultra-dense cushioning supports joints during yoga and pilates. Guaranteed for life."},
                                        {"Bowflex SelectTech 552 Dumbbells (Pair)", "Sports", "429.00", "15", "4.9", "https://images.unsplash.com/photo-1584735935682-2f2b69dff9d2?w=500&auto=format&fit=crop&q=80", "Replaces 15 pairs of dumbbells. Adjusts in 2.5 lb increments from 5 up to 52.5 lbs each."},
                                        {"Theragun Prime Deep Muscle Massager", "Sports", "299.00", "22", "4.8", "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?w=500&auto=format&fit=crop&q=80", "QuietForce technology percussive therapy device with 5 built-speeds and Bluetooth app integration."},
                                        {"Hydro Flask 32 oz Wide Mouth Bottle", "Sports", "44.95", "70", "4.9", "https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=500&auto=format&fit=crop&q=80", "Keeps drinks cold up to 24 hours or piping hot up to 12 hours with TempShield double-wall vacuum."},
                                        {"Garmin Forerunner 265 Running Watch", "Sports", "449.99", "18", "4.8", "https://images.unsplash.com/photo-1510771463146-e89e6e86560e?w=500&auto=format&fit=crop&q=80", "Vibrant AMOLED touchscreen, training readiness metrics, morning report, and multi-band GPS tracking."},
                                        {"Rogue Fitness Heavy-Duty Jump Rope", "Sports", "27.50", "90", "4.6", "https://images.unsplash.com/photo-1517838277536-f5f99be501cd?w=500&auto=format&fit=crop&q=80", "Aircraft aluminum knurled handles with high-speed 4-bearing system for smooth double-unders."},
                                        {"Under Armour Undeniable 5.0 Duffle", "Sports", "45.00", "50", "4.7", "https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500&auto=format&fit=crop&q=80", "UA Storm technology delivers an element-battling, highly water-repellent finish with vented laundry pocket."},
                                        {"Giro Synthe MIPS Road Cycling Helmet", "Sports", "234.95", "16", "4.7", "https://images.unsplash.com/photo-1558611848-73f7eb4001a1?w=500&auto=format&fit=crop&q=80", "Aero mesh panels, 26 Wind Tunnel vents with internal channeling, and Roc Loc Air MIPS fit system."},

                                        // Beauty & Personal Care (6)
                                        {"Dyson Supersonic Hair Dryer", "Beauty", "429.99", "15", "4.8", "https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=500&auto=format&fit=crop&q=80", "Fast drying with no extreme heat. Engineered for different hair types with 5 styling attachments."},
                                        {"Oral-B iO Series 9 Electric Toothbrush", "Beauty", "249.99", "25", "4.7", "https://images.unsplash.com/photo-1559591937-e102202b2207?w=500&auto=format&fit=crop&q=80", "Revolutionary magnetic iO technology delivers professional micro-vibrations and 3D teeth tracking."},
                                        {"Kiehl's Ultra Facial Cream 125ml", "Beauty", "67.00", "40", "4.9", "https://images.unsplash.com/photo-1608248597359-5633b49ffbc8?w=500&auto=format&fit=crop&q=80", "Number 1 face cream with squalane and glacial glycoprotein for 24-hour ultra-lightweight hydration."},
                                        {"Sunday Riley Good Genes Treatment Serum", "Beauty", "85.00", "30", "4.7", "https://images.unsplash.com/photo-1620916566398-39f1143ab7be?w=500&auto=format&fit=crop&q=80", "All-in-one purified lactic acid AHA serum clarifies, smooths, and boosts natural skin radiance."},
                                        {"Philips Norelco Series 9000 Prestige", "Beauty", "189.99", "20", "4.6", "https://images.unsplash.com/photo-1621607512214-68297480165e?w=500&auto=format&fit=crop&q=80", "NanoTech precision blades with SkinIQ sensor shave through dense 7-day stubble comfortably."},
                                        {"Maison Margiela Replica Jazz Club EDT", "Beauty", "160.00", "22", "4.8", "https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?w=500&auto=format&fit=crop&q=80", "Smooth warm cocktails and smoky tobacco leaf notes evoking a Brooklyn private jazz lounge."},

                                        // Books & Stationery (6)
                                        {"Kindle Paperwhite Signature Edition 32GB", "Books", "189.99", "35", "4.9", "https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=500&auto=format&fit=crop&q=80", "6.8\" glare-free 300 ppi display, auto-adjusting warm front light, waterproof and wireless charging."},
                                        {"Grovemade Solid Walnut Laptop Stand", "Books", "140.00", "20", "4.8", "https://images.unsplash.com/photo-1541807084-5c52b6b3adef?w=500&auto=format&fit=crop&q=80", "Sculpted American walnut hardwood with natural oil finish and precision-cut Merino wool felt lining."},
                                        {"Lamy 2000 Makrolon Fountain Pen", "Books", "219.00", "15", "4.9", "https://images.unsplash.com/photo-1583485088034-697b5bc54ccd?w=500&auto=format&fit=crop&q=80", "Iconic Bauhaus design featuring fiberglass-polycarbonate body and 14K platinum-plated gold nib."},
                                        {"Leuchtturm1917 Medium A5 Hardcover Journal", "Books", "25.50", "60", "4.7", "https://images.unsplash.com/photo-1544716278-e513176f20b5?w=500&auto=format&fit=crop&q=80", "251 numbered pages, 80g/m² acid-free ink-proof paper, blank table of contents, and expandable pocket."},
                                        {"BenQ ScreenBar Halo Monitor Light Bar", "Books", "179.00", "18", "4.8", "https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=500&auto=format&fit=crop&q=80", "Wireless rotary controller, patented asymmetrical optical design zero screen glare with rear bias lighting."},
                                        {"Ergonomic Headrest for Aeron Chair", "Books", "149.00", "25", "4.7", "https://images.unsplash.com/photo-1580481077195-c99026338b14?w=500&auto=format&fit=crop&q=80", "Designed specifically for Herman Miller Aeron. Matches carbon mesh weave with 3-way tilt adjustment."}
                                    };

                                    for (String[] p : demoProducts) {
                                        pstmt.setString(1, p[0]);
                                        pstmt.setString(2, p[1]);
                                        pstmt.setBigDecimal(3, new java.math.BigDecimal(p[2]));
                                        pstmt.setInt(4, Integer.parseInt(p[3]));
                                        pstmt.setBigDecimal(5, new java.math.BigDecimal(p[4]));
                                        pstmt.setString(6, p[5]);
                                        pstmt.setString(7, p[6]);
                                        pstmt.addBatch();
                                    }

                                    int[] results = pstmt.executeBatch();
                                    insertedProducts = results.length;
                                    pstmt.close();
                                    logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Successfully seeded <strong>" + insertedProducts + " demo products</strong> across 6 categories!</span>");
                                } else {
                                    logs.add("<span class='text-primary'><i class='bi bi-info-circle-fill'></i> Database already contains <strong>" + currentCount + " products</strong>.</span>");
                                }

                                // 10. SAVE WORKING CONFIGURATION TO DISK & CONTEXT
                                application.setAttribute("DB_HOST", host);
                                application.setAttribute("DB_PORT", port);
                                application.setAttribute("DB_NAME", dbName);
                                application.setAttribute("DB_USER", user);
                                application.setAttribute("DB_PASS", pass);

                                String propPath = application.getRealPath("/WEB-INF/db.properties");
                                saveConfig(propPath, host, port, dbName, user, pass);
                                logs.add("<span class='text-success'><i class='bi bi-check-circle-fill'></i> Saved database credentials to <code>WEB-INF/db.properties</code>!</span>");

                                success = true;

                            } catch (Exception ex) {
                                success = false;
                                String errText = ex.getMessage() != null ? ex.getMessage() : ex.toString();
                                logs.add("<span class='text-danger'><i class='bi bi-x-circle-fill'></i> <strong>Error:</strong> " + errText + "</span>");
                            } finally {
                                if (stmt != null) try { stmt.close(); } catch (Exception ignored) {}
                                if (conn != null) try { conn.close(); } catch (Exception ignored) {}
                            }
                    %>

                    <!-- Results Card -->
                    <div class="mt-4">
                        <% if (success) { %>
                            <div class="alert alert-success border-0 shadow-sm p-4">
                                <h4 class="alert-heading fw-bold"><i class="bi bi-check2-all me-2"></i>Database Setup Successful!</h4>
                                <p class="mb-3">All tables have been initialized, 50 demo products are seeded, and your configuration has been saved.</p>
                                <hr>
                                <div class="mb-3">
                                    <ul class="list-unstyled mb-0">
                                        <% for (String logItem : logs) { %>
                                            <li class="py-1"><%= logItem %></li>
                                        <% } %>
                                    </ul>
                                </div>
                                <div class="d-flex gap-2 mt-3">
                                    <a href="login.jsp" class="btn btn-primary px-4"><i class="bi bi-box-arrow-in-right me-1"></i>Go to Sign In &amp; Register</a>
                                    <a href="products.jsp" class="btn btn-outline-success px-4"><i class="bi bi-shop me-1"></i>Browse 50 Products</a>
                                </div>
                            </div>
                        <% } else { %>
                            <div class="alert alert-danger border-0 shadow-sm p-4">
                                <h4 class="alert-heading fw-bold"><i class="bi bi-exclamation-triangle-fill me-2"></i>Setup Failed</h4>
                                <p class="mb-2">An issue occurred while configuring the database:</p>
                                <ul>
                                    <% for (String logItem : logs) { %>
                                        <li><%= logItem %></li>
                                    <% } %>
                                </ul>
                                <hr>
                                <div class="small text-muted">
                                    <strong>Troubleshooting Tips:</strong>
                                    <ul class="mb-0 mt-1">
                                        <li><strong>Service not running:</strong> Open Windows <em>services.msc</em>, find <code>MySQL80</code> and click <strong>Start</strong>.</li>
                                        <li><strong>Password mismatch:</strong> Verify the root password entered above matches what you chose when installing MySQL.</li>
                                        <li><strong>Driver:</strong> Ensure <code>mysql-connector-j-*.jar</code> is placed in your Tomcat's <code>lib/</code> directory.</li>
                                    </ul>
                                </div>
                            </div>
                        <% } %>
                    </div>
                    <% } %>

                </div>
            </div>

            <!-- Quick Info Card -->
            <div class="card border-0 shadow-sm">
                <div class="card-body p-4">
                    <h5 class="fw-bold mb-3"><i class="bi bi-info-circle me-2 text-primary"></i>What this script sets up:</h5>
                    <div class="row g-3 text-secondary">
                        <div class="col-md-6">
                            <div class="p-3 bg-white border rounded">
                                <span class="badge bg-primary mb-2">Table 1</span>
                                <h6 class="fw-bold text-dark mb-1">users</h6>
                                <p class="small mb-0">Handles registration, login credentials, sessions, and timestamps.</p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="p-3 bg-white border rounded">
                                <span class="badge bg-success mb-2">Table 2</span>
                                <h6 class="fw-bold text-dark mb-1">products</h6>
                                <p class="small mb-0">Stores 50 demo products with title, category, price, stock, ratings, and image URLs.</p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="p-3 bg-white border rounded">
                                <span class="badge bg-warning text-dark mb-2">Table 3</span>
                                <h6 class="fw-bold text-dark mb-1">orders</h6>
                                <p class="small mb-0">Tracks order numbers, user ID, total amount, shipping details, and status.</p>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="p-3 bg-white border rounded">
                                <span class="badge bg-info text-dark mb-2">Table 4</span>
                                <h6 class="fw-bold text-dark mb-1">order_items</h6>
                                <p class="small mb-0">Stores individual product breakdown, quantities, and prices for order history.</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
