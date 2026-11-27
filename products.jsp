<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.DecimalFormat" %>
<%@ include file="includes/db.jsp" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userFullName = (String) session.getAttribute("fullName");

    String categoryFilter = request.getParameter("category");
    String searchQuery = request.getParameter("search");
    String sortOrder = request.getParameter("sort");

    List<Map<String, Object>> productList = new ArrayList<Map<String, Object>>();
    String dbError = null;
    int totalCount = 0;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        conn = getConnection();

        StringBuilder query = new StringBuilder("SELECT id, name, category, price, stock, rating, image_url, description FROM products WHERE 1=1");
        List<Object> params = new ArrayList<Object>();

        if (categoryFilter != null && !categoryFilter.trim().isEmpty() && !"All".equalsIgnoreCase(categoryFilter)) {
            query.append(" AND category = ?");
            params.add(categoryFilter.trim());
        }

        if (searchQuery != null && !searchQuery.trim().isEmpty()) {
            query.append(" AND (LOWER(name) LIKE ? OR LOWER(description) LIKE ? OR LOWER(category) LIKE ?)");
            String term = "%" + searchQuery.trim().toLowerCase() + "%";
            params.add(term);
            params.add(term);
            params.add(term);
        }

        if ("price_asc".equals(sortOrder)) {
            query.append(" ORDER BY price ASC");
        } else if ("price_desc".equals(sortOrder)) {
            query.append(" ORDER BY price DESC");
        } else if ("rating".equals(sortOrder)) {
            query.append(" ORDER BY rating DESC");
        } else {
            query.append(" ORDER BY id ASC");
        }

        pstmt = conn.prepareStatement(query.toString());
        for (int i = 0; i < params.size(); i++) {
            pstmt.setObject(i + 1, params.get(i));
        }

        rs = pstmt.executeQuery();
        while (rs.next()) {
            Map<String, Object> prod = new HashMap<String, Object>();
            prod.put("id", rs.getInt("id"));
            prod.put("name", rs.getString("name"));
            prod.put("category", rs.getString("category"));
            prod.put("price", rs.getDouble("price"));
            prod.put("stock", rs.getInt("stock"));
            prod.put("rating", rs.getDouble("rating"));
            prod.put("image_url", rs.getString("image_url"));
            prod.put("description", rs.getString("description"));
            productList.add(prod);
        }
        totalCount = productList.size();

    } catch (Exception ex) {
        dbError = ex.getMessage();
    } finally {
        closeQuietly(rs);
        closeQuietly(pstmt);
        closeQuietly(conn);
    }

    DecimalFormat df = new DecimalFormat("#,##0.00");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NovaStore - 50 Demo Products Catalog</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css" rel="stylesheet">
    <link href="css/styles.css" rel="stylesheet">
</head>
<body>

    <!-- Header Navigation Bar -->
    <%@ include file="includes/navbar.jsp" %>

    <main class="py-4">
        <div class="container">

            <!-- System Welcome / Alerts -->
            <% if ("welcome".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm mb-4" role="alert">
                    <i class="bi bi-emoji-smile-fill me-2 fs-5"></i>
                    <strong>Welcome back, <%= userFullName != null ? userFullName : "Shopper" %>!</strong> Happy shopping!
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } else if ("registered".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm mb-4" role="alert">
                    <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                    <strong>Registration successful!</strong> Your account has been created.
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
            <% } %>

            <!-- Database connection alert if table not ready -->
            <% if (dbError != null) { %>
                <div class="alert alert-danger border-0 shadow-sm p-4 mb-4">
                    <div class="d-flex align-items-center">
                        <i class="bi bi-database-exclamation fs-1 text-danger me-3"></i>
                        <div>
                            <h5 class="fw-bold mb-1">Database Not Connected or Tables Missing</h5>
                            <p class="mb-2 text-secondary"><%= dbError %></p>
                            <a href="setup_db.jsp" class="btn btn-danger btn-sm">
                                <i class="bi bi-wrench-adjustable me-1"></i>Run 1-Click Database Setup &amp; Seed 50 Products
                            </a>
                        </div>
                    </div>
                </div>
            <% } else if (totalCount == 0 && (categoryFilter == null || "All".equalsIgnoreCase(categoryFilter)) && (searchQuery == null || searchQuery.isEmpty())) { %>
                <div class="alert alert-warning border-0 shadow-sm p-4 mb-4 text-center">
                    <i class="bi bi-box-seam fs-1 text-warning d-block mb-2"></i>
                    <h5 class="fw-bold">No Products Found in Database</h5>
                    <p class="text-muted mb-3">Your database table is created but does not contain products yet.</p>
                    <a href="setup_db.jsp" class="btn btn-warning px-4 fw-semibold">
                        <i class="bi bi-database-fill-add me-1"></i>Seed 50 Demo Products Now
                    </a>
                </div>
            <% } %>

            <!-- Hero Banner -->
            <div class="hero-banner p-4 p-md-5 mb-4 text-white">
                <div class="row align-items-center">
                    <div class="col-lg-8">
                        <span class="badge bg-primary text-uppercase px-3 py-2 mb-2 fw-semibold tracking-wider">
                            <i class="bi bi-stars me-1"></i>JSP + Bootstrap Demo Store
                        </span>
                        <h1 class="display-6 fw-bold mb-2">Explore 50 Curated Demi Products</h1>
                        <p class="lead opacity-75 mb-4" style="max-width: 650px;">
                            Handpicked across Electronics, Fashion, Home & Kitchen, Fitness, Beauty, and Books. Backed by SQL database persistence with active cart and order history.
                        </p>
                        <div class="d-flex flex-wrap gap-2">
                            <a href="#productGrid" class="btn btn-primary px-4 py-2 fw-semibold">
                                <i class="bi bi-arrow-down-circle me-1"></i>Browse Catalog
                            </a>
                            <% if (userId == null) { %>
                                <a href="login.jsp" class="btn btn-outline-light px-4 py-2">
                                    <i class="bi bi-person-fill-lock me-1"></i>Login / Register
                                </a>
                            <% } else { %>
                                <a href="orders.jsp" class="btn btn-outline-light px-4 py-2">
                                    <i class="bi bi-receipt me-1"></i>My Order History
                                </a>
                            <% } %>
                        </div>
                    </div>
                    <div class="col-lg-4 d-none d-lg-block text-center">
                        <div class="p-3 bg-white bg-opacity-10 rounded-4 border border-white border-opacity-25 backdrop-blur">
                            <h3 class="fw-bold mb-0 text-warning">50</h3>
                            <p class="small text-white-50 mb-2">Demo Products in SQL Database</p>
                            <hr class="border-white border-opacity-25 my-2">
                            <div class="d-flex justify-content-around text-center small">
                                <div><span class="fw-bold">6</span><br><span class="opacity-75">Categories</span></div>
                                <div><span class="fw-bold">100%</span><br><span class="opacity-75">Responsive</span></div>
                                <div><span class="fw-bold">JSP</span><br><span class="opacity-75">Tomcat Ready</span></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Category Filter Pills Bar -->
            <div class="d-flex flex-wrap gap-2 align-items-center mb-4">
                <span class="fw-semibold text-secondary me-2"><i class="bi bi-funnel me-1"></i>Filter:</span>
                <a href="products.jsp" class="category-pill <%= (categoryFilter == null || "All".equalsIgnoreCase(categoryFilter)) ? "active" : "" %>">
                    All Products <span class="badge bg-secondary ms-1">50</span>
                </a>
                <a href="products.jsp?category=Electronics" class="category-pill <%= "Electronics".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-laptop me-1"></i>Electronics (10)
                </a>
                <a href="products.jsp?category=Fashion" class="category-pill <%= "Fashion".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-handbag me-1"></i>Fashion (10)
                </a>
                <a href="products.jsp?category=Home" class="category-pill <%= "Home".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-house me-1"></i>Home &amp; Kitchen (10)
                </a>
                <a href="products.jsp?category=Sports" class="category-pill <%= "Sports".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-activity me-1"></i>Sports &amp; Fitness (8)
                </a>
                <a href="products.jsp?category=Beauty" class="category-pill <%= "Beauty".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-flower1 me-1"></i>Beauty &amp; Care (6)
                </a>
                <a href="products.jsp?category=Books" class="category-pill <%= "Books".equalsIgnoreCase(categoryFilter) ? "active" : "" %>">
                    <i class="bi bi-book me-1"></i>Books &amp; Workspace (6)
                </a>
            </div>

            <!-- Sorting & Result Statistics Bar -->
            <div class="d-flex justify-content-between align-items-center bg-white p-3 rounded-3 shadow-sm border mb-4">
                <div class="text-muted small">
                    Showing <strong id="visibleProductCount" class="text-dark"><%= totalCount %></strong> products
                    <% if (categoryFilter != null && !"All".equalsIgnoreCase(categoryFilter)) { %>
                        in <span class="badge bg-primary-subtle text-primary"><%= categoryFilter %></span>
                    <% } %>
                    <% if (searchQuery != null && !searchQuery.isEmpty()) { %>
                        matching "<em><%= searchQuery %></em>"
                    <% } %>
                </div>

                <!-- Sort select form -->
                <form method="GET" action="products.jsp" class="d-flex align-items-center gap-2">
                    <% if (categoryFilter != null) { %><input type="hidden" name="category" value="<%= categoryFilter %>"><% } %>
                    <% if (searchQuery != null) { %><input type="hidden" name="search" value="<%= searchQuery %>"><% } %>
                    <label class="small text-muted text-nowrap d-none d-sm-inline" for="sortSelect">Sort By:</label>
                    <select class="form-select form-select-sm" id="sortSelect" name="sort" onchange="this.form.submit()">
                        <option value="default" <%= (sortOrder == null || "default".equals(sortOrder)) ? "selected" : "" %>>Featured (Default)</option>
                        <option value="price_asc" <%= "price_asc".equals(sortOrder) ? "selected" : "" %>>Price: Low to High</option>
                        <option value="price_desc" <%= "price_desc".equals(sortOrder) ? "selected" : "" %>>Price: High to Low</option>
                        <option value="rating" <%= "rating".equals(sortOrder) ? "selected" : "" %>>Top Rated</option>
                    </select>
                </form>
            </div>

            <!-- Product Cards Grid (50 Products) -->
            <div class="row row-cols-1 row-cols-sm-2 row-cols-md-3 row-cols-lg-4 g-4" id="productGrid">
                <%
                    for (Map<String, Object> prod : productList) {
                        int id = (Integer) prod.get("id");
                        String name = (String) prod.get("name");
                        String category = (String) prod.get("category");
                        double price = (Double) prod.get("price");
                        int stock = (Integer) prod.get("stock");
                        double rating = (Double) prod.get("rating");
                        String imageUrl = (String) prod.get("image_url");
                        String desc = (String) prod.get("description");

                        // Escaped JSON string for Javascript Cart
                        String safeName = name.replace("'", "\\'").replace("\"", "&quot;");
                        String safeDesc = desc != null ? desc.replace("'", "\\'").replace("\"", "&quot;") : "";
                %>
                <div class="col product-col" data-name="<%= name.toLowerCase() %>" data-category="<%= category.toLowerCase() %>" data-desc="<%= safeDesc.toLowerCase() %>">
                    <div class="card product-card">
                        <div class="product-img-wrapper">
                            <span class="badge bg-dark bg-opacity-75 product-badge-category"><%= category %></span>
                            <span class="badge bg-success product-badge-stock"><i class="bi bi-check-circle me-1"></i>Stock: <%= stock %></span>
                            <img src="<%= imageUrl %>" class="product-img" alt="<%= name %>" loading="lazy">
                        </div>
                        <div class="card-body p-3 d-flex flex-column">
                            <!-- Ratings -->
                            <div class="d-flex align-items-center justify-content-between mb-1">
                                <div class="product-rating">
                                    <i class="bi bi-star-fill text-warning"></i>
                                    <span class="fw-semibold text-dark small ms-1"><%= rating %></span>
                                    <span class="text-muted small">/ 5.0</span>
                                </div>
                                <small class="text-muted">ID: #<%= id %></small>
                            </div>

                            <!-- Title -->
                            <h6 class="card-title fw-bold text-dark mb-1 text-truncate" title="<%= name %>">
                                <%= name %>
                            </h6>

                            <!-- Description -->
                            <p class="card-text text-muted small mb-3 flex-grow-1" style="display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden; height: 38px;">
                                <%= desc %>
                            </p>

                            <!-- Price and Actions -->
                            <div class="pt-2 border-top mt-auto">
                                <div class="d-flex align-items-baseline justify-content-between mb-2">
                                    <div class="product-price">$<%= df.format(price) %></div>
                                    <small class="text-success fw-semibold"><i class="bi bi-shield-check me-1"></i>Free Shipping</small>
                                </div>

                                <div class="d-grid gap-2">
                                    <button class="btn btn-outline-primary btn-sm fw-semibold" 
                                            onclick="Cart.addItem({id: <%= id %>, name: '<%= safeName %>', category: '<%= category %>', price: <%= price %>, image_url: '<%= imageUrl %>'})">
                                        <i class="bi bi-cart-plus me-1"></i>Add to Cart
                                    </button>
                                    <button class="btn btn-primary btn-sm fw-semibold" 
                                            onclick="Cart.buyNow({id: <%= id %>, name: '<%= safeName %>', category: '<%= category %>', price: <%= price %>, image_url: '<%= imageUrl %>'})">
                                        <i class="bi bi-lightning-fill me-1"></i>Buy Now
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>

            <% if (productList.isEmpty() && dbError == null) { %>
                <div class="text-center py-5">
                    <i class="bi bi-search fs-1 text-muted d-block mb-3"></i>
                    <h5 class="fw-bold text-secondary">No products match your search or filter.</h5>
                    <p class="text-muted">Try clearing your filters or search keywords.</p>
                    <a href="products.jsp" class="btn btn-outline-primary"><i class="bi bi-arrow-counterclockwise me-1"></i>Reset Filters</a>
                </div>
            <% } %>

        </div>
    </main>

    <!-- SHOPPING CART MODAL -->
    <div class="modal fade" id="cartModal" tabindex="-1" aria-labelledby="cartModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content border-0 shadow">
                <div class="modal-header bg-dark text-white">
                    <h5 class="modal-title fw-bold" id="cartModalLabel">
                        <i class="bi bi-cart3 me-2 text-primary"></i>Your Shopping Cart
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <!-- Empty State -->
                    <div id="cartEmptyAlert" class="text-center py-5 d-none">
                        <i class="bi bi-cart-x fs-1 text-muted d-block mb-3"></i>
                        <h5 class="fw-bold text-dark">Your Cart is Currently Empty</h5>
                        <p class="text-muted">Explore the catalog and add items you'd like to purchase.</p>
                        <button type="button" class="btn btn-primary" data-bs-dismiss="modal">
                            <i class="bi bi-shop me-1"></i>Continue Shopping
                        </button>
                    </div>

                    <!-- Items container rendered by JS -->
                    <div id="cartItemsContainer"></div>

                    <!-- Pricing Summary -->
                    <div class="card bg-light border-0 mt-3 p-3">
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-muted">Subtotal:</span>
                            <span class="fw-semibold text-dark" id="cartSubtotalDisplay">$0.00</span>
                        </div>
                        <div class="d-flex justify-content-between mb-1">
                            <span class="text-muted">Shipping (Orders > $99 get Free):</span>
                            <span class="fw-semibold text-success" id="cartShippingDisplay">FREE</span>
                        </div>
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-muted">Estimated Tax (5%):</span>
                            <span class="fw-semibold text-dark" id="cartTaxDisplay">$0.00</span>
                        </div>
                        <hr class="my-2">
                        <div class="d-flex justify-content-between align-items-center">
                            <span class="fs-5 fw-bold text-dark">Total Amount:</span>
                            <span class="fs-4 fw-bold text-primary" id="cartTotalDisplay">$0.00</span>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-danger btn-sm" onclick="Cart.clearCart()">
                        <i class="bi bi-trash me-1"></i>Clear Cart
                    </button>
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Continue Shopping</button>
                    <button type="button" class="btn btn-success fw-bold px-4" id="proceedToCheckoutBtn">
                        <i class="bi bi-credit-card-2-front-fill me-2"></i>Proceed to Checkout
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- CHECKOUT MODAL -->
    <div class="modal fade" id="checkoutModal" tabindex="-1" aria-labelledby="checkoutModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-md">
            <div class="modal-content border-0 shadow">
                <form method="POST" action="place_order.jsp" id="checkoutForm">
                    <input type="hidden" name="cart_data" id="checkoutCartData">
                    <input type="hidden" name="total_amount" id="checkoutTotalAmount">

                    <div class="modal-header bg-primary text-white">
                        <h5 class="modal-title fw-bold" id="checkoutModalLabel">
                            <i class="bi bi-shield-lock-fill me-2"></i>Checkout &amp; Shipping
                        </h5>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>

                    <div class="modal-body p-4">
                        <% if (userId == null) { %>
                            <div class="alert alert-warning border-0 small mb-3">
                                <i class="bi bi-info-circle-fill me-1"></i>
                                You are checking out as guest or please <a href="login.jsp" class="alert-link fw-bold">Sign In</a> so your order is saved under your profile history.
                            </div>
                        <% } %>

                        <h6 class="fw-bold mb-3 text-dark"><i class="bi bi-geo-alt-fill text-danger me-1"></i>Shipping Details</h6>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Recipient Full Name</label>
                            <input type="text" name="shipping_name" class="form-control" value="<%= userFullName != null ? userFullName : "" %>" placeholder="e.g. John Doe" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label small fw-semibold">Delivery Address</label>
                            <textarea name="shipping_address" class="form-control" rows="2" placeholder="Street Address, City, Postal Code" required>123 Innovation Way, Suite 400, Tech City, CA 94016</textarea>
                        </div>

                        <h6 class="fw-bold mb-3 text-dark pt-2 border-top"><i class="bi bi-credit-card me-1 text-primary"></i>Payment Method</h6>
                        <div class="form-check mb-2">
                            <input class="form-check-input" type="radio" name="payment_method" id="payCard" value="Credit/Debit Card" checked>
                            <label class="form-check-label" for="payCard">
                                <i class="bi bi-credit-card-2-back text-primary me-1"></i>Credit / Debit Card (Demo)
                            </label>
                        </div>
                        <div class="form-check mb-2">
                            <input class="form-check-input" type="radio" name="payment_method" id="payUPI" value="UPI / Instant Pay">
                            <label class="form-check-label" for="payUPI">
                                <i class="bi bi-qr-code-scan text-success me-1"></i>UPI / Instant Digital Payment
                            </label>
                        </div>
                        <div class="form-check mb-3">
                            <input class="form-check-input" type="radio" name="payment_method" id="payCOD" value="Cash on Delivery">
                            <label class="form-check-label" for="payCOD">
                                <i class="bi bi-cash-stack text-warning me-1"></i>Cash on Delivery (COD)
                            </label>
                        </div>
                    </div>

                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-success fw-bold px-4">
                            <i class="bi bi-bag-check-fill me-1"></i>Confirm &amp; Place Order
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Reusable Footer -->
    <%@ include file="includes/footer.jsp" %>

    <!-- Bootstrap 5 Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <!-- Shopping Cart & Live Filtering JS -->
    <script src="js/cart.js"></script>
</body>
</html>
