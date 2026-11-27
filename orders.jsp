<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.DecimalFormat, java.text.SimpleDateFormat" %>
<%@ include file="includes/db.jsp" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String orderSuccessParam = request.getParameter("order_success");

    List<Map<String, Object>> ordersList = new ArrayList<Map<String, Object>>();
    String dbError = null;

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        conn = getConnection();
        
        // Fetch user orders
        String ordersSql = "SELECT id, order_number, total_amount, shipping_name, shipping_address, payment_method, status, order_date "
                         + "FROM orders WHERE user_id = ? ORDER BY order_date DESC";
        pstmt = conn.prepareStatement(ordersSql);
        pstmt.setInt(1, userId);
        rs = pstmt.executeQuery();

        while (rs.next()) {
            Map<String, Object> order = new HashMap<String, Object>();
            int orderId = rs.getInt("id");
            order.put("id", orderId);
            order.put("order_number", rs.getString("order_number"));
            order.put("total_amount", rs.getDouble("total_amount"));
            order.put("shipping_name", rs.getString("shipping_name"));
            order.put("shipping_address", rs.getString("shipping_address"));
            order.put("payment_method", rs.getString("payment_method"));
            order.put("status", rs.getString("status"));
            order.put("order_date", rs.getTimestamp("order_date"));

            // Fetch items for this order
            PreparedStatement pstmtItems = conn.prepareStatement("SELECT product_id, product_name, price, quantity, subtotal FROM order_items WHERE order_id = ?");
            pstmtItems.setInt(1, orderId);
            ResultSet rsItems = pstmtItems.executeQuery();
            List<Map<String, Object>> items = new ArrayList<Map<String, Object>>();
            while (rsItems.next()) {
                Map<String, Object> item = new HashMap<String, Object>();
                item.put("product_id", rsItems.getInt("product_id"));
                item.put("product_name", rsItems.getString("product_name"));
                item.put("price", rsItems.getDouble("price"));
                item.put("quantity", rsItems.getInt("quantity"));
                item.put("subtotal", rsItems.getDouble("subtotal"));
                items.add(item);
            }
            rsItems.close();
            pstmtItems.close();

            order.put("items", items);
            ordersList.add(order);
        }

    } catch (Exception ex) {
        dbError = ex.getMessage();
    } finally {
        closeQuietly(rs);
        closeQuietly(pstmt);
        closeQuietly(conn);
    }

    DecimalFormat df = new DecimalFormat("#,##0.00");
    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy 'at' hh:mm a");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Order History - NovaStore</title>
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

            <!-- Order Placed Success Banner -->
            <% if (orderSuccessParam != null && !orderSuccessParam.isEmpty()) { %>
                <div class="alert alert-success border-0 shadow-sm p-4 mb-4" role="alert">
                    <div class="d-flex align-items-center">
                        <i class="bi bi-patch-check-fill text-success fs-1 me-3"></i>
                        <div>
                            <h4 class="alert-heading fw-bold mb-1">Order Placed Successfully!</h4>
                            <p class="mb-0">
                                Thank you for your order! Your confirmation tracking number is 
                                <span class="badge bg-success fs-6"><%= orderSuccessParam %></span>.
                                A receipt has been registered to your profile.
                            </p>
                        </div>
                    </div>
                </div>
            <% } %>

            <!-- Page Title -->
            <div class="d-flex flex-wrap justify-content-between align-items-center mb-4 pb-2 border-bottom">
                <div>
                    <h2 class="fw-bold mb-1"><i class="bi bi-clock-history me-2 text-primary"></i>My Order History</h2>
                    <p class="text-muted mb-0">Review past orders, purchased products, and real-time delivery status.</p>
                </div>
                <div class="mt-2 mt-sm-0">
                    <a href="products.jsp" class="btn btn-outline-primary">
                        <i class="bi bi-arrow-left me-1"></i>Continue Shopping
                    </a>
                </div>
            </div>

            <!-- Error check -->
            <% if (dbError != null) { %>
                <div class="alert alert-danger border-0 shadow-sm p-4 mb-4">
                    <h5 class="fw-bold"><i class="bi bi-exclamation-triangle-fill me-2"></i>Database Error</h5>
                    <p class="mb-0"><%= dbError %></p>
                </div>
            <% } %>

            <!-- Empty Orders State -->
            <% if (ordersList.isEmpty() && dbError == null) { %>
                <div class="card border-0 shadow-sm py-5 text-center my-4">
                    <div class="card-body">
                        <div class="d-inline-flex align-items-center justify-content-center bg-light rounded-circle mb-3" style="width: 80px; height: 80px;">
                            <i class="bi bi-bag-x text-muted fs-1"></i>
                        </div>
                        <h4 class="fw-bold text-dark">No Orders Placed Yet</h4>
                        <p class="text-muted mb-4" style="max-width: 450px; margin: 0 auto;">
                            You haven't ordered anything yet. Browse our selection of 50 products and start your first purchase!
                        </p>
                        <a href="products.jsp" class="btn btn-primary px-4 py-2 fw-semibold shadow-sm">
                            <i class="bi bi-shop me-2"></i>Explore 50 Products
                        </a>
                    </div>
                </div>
            <% } else { %>

                <!-- List of Orders -->
                <div class="row g-4">
                    <% for (Map<String, Object> order : ordersList) { 
                        String orderNum = (String) order.get("order_number");
                        double total = (Double) order.get("total_amount");
                        String shipName = (String) order.get("shipping_name");
                        String shipAddr = (String) order.get("shipping_address");
                        String payment = (String) order.get("payment_method");
                        String status = (String) order.get("status");
                        Timestamp orderDate = (Timestamp) order.get("order_date");
                        List<Map<String, Object>> items = (List<Map<String, Object>>) order.get("items");
                    %>
                    <div class="col-12">
                        <div class="card order-card shadow-sm border-0">
                            <!-- Order Header -->
                            <div class="card-header bg-white py-3 border-bottom">
                                <div class="row align-items-center g-2">
                                    <div class="col-md-3">
                                        <small class="text-muted d-block text-uppercase fw-semibold" style="font-size: 0.75rem;">Order Number</small>
                                        <span class="fw-bold text-dark"><i class="bi bi-receipt me-1 text-primary"></i><%= orderNum %></span>
                                    </div>
                                    <div class="col-md-3">
                                        <small class="text-muted d-block text-uppercase fw-semibold" style="font-size: 0.75rem;">Date Placed</small>
                                        <span class="text-secondary small"><%= orderDate != null ? sdf.format(orderDate) : "Recent" %></span>
                                    </div>
                                    <div class="col-md-2">
                                        <small class="text-muted d-block text-uppercase fw-semibold" style="font-size: 0.75rem;">Total Amount</small>
                                        <span class="fw-bold text-primary fs-5">$<%= df.format(total) %></span>
                                    </div>
                                    <div class="col-md-2">
                                        <small class="text-muted d-block text-uppercase fw-semibold" style="font-size: 0.75rem;">Payment</small>
                                        <span class="badge bg-light text-dark border"><%= payment %></span>
                                    </div>
                                    <div class="col-md-2 text-md-end">
                                        <span class="badge bg-success-subtle text-success px-3 py-2 rounded-pill fw-semibold">
                                            <i class="bi bi-check-circle-fill me-1"></i><%= status %>
                                        </span>
                                    </div>
                                </div>
                            </div>

                            <!-- Order Body -->
                            <div class="card-body p-4">
                                <div class="row g-4">
                                    <!-- Items Breakdown -->
                                    <div class="col-lg-8">
                                        <h6 class="fw-bold text-secondary text-uppercase mb-3" style="font-size: 0.8rem;">
                                            <i class="bi bi-boxes me-1"></i>Items Ordered (<%= items.size() %>)
                                        </h6>
                                        <div class="table-responsive">
                                            <table class="table table-sm align-middle mb-0">
                                                <thead class="table-light">
                                                    <tr>
                                                        <th>Product</th>
                                                        <th class="text-center">Price</th>
                                                        <th class="text-center">Qty</th>
                                                        <th class="text-end">Subtotal</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    <% for (Map<String, Object> item : items) { 
                                                        String pName = (String) item.get("product_name");
                                                        double pPrice = (Double) item.get("price");
                                                        int pQty = (Integer) item.get("quantity");
                                                        double pSubtotal = (Double) item.get("subtotal");
                                                    %>
                                                    <tr>
                                                        <td>
                                                            <div class="fw-semibold text-dark"><%= pName %></div>
                                                        </td>
                                                        <td class="text-center text-muted">$<%= df.format(pPrice) %></td>
                                                        <td class="text-center"><span class="badge bg-secondary"><%= pQty %></span></td>
                                                        <td class="text-end fw-bold text-dark">$<%= df.format(pSubtotal) %></td>
                                                    </tr>
                                                    <% } %>
                                                </tbody>
                                            </table>
                                        </div>
                                    </div>

                                    <!-- Shipping Details -->
                                    <div class="col-lg-4">
                                        <div class="bg-light p-3 rounded-3 border h-100">
                                            <h6 class="fw-bold text-secondary text-uppercase mb-2" style="font-size: 0.8rem;">
                                                <i class="bi bi-truck me-1"></i>Delivery Details
                                            </h6>
                                            <p class="mb-1 fw-bold text-dark"><%= shipName %></p>
                                            <p class="small text-muted mb-3"><%= shipAddr %></p>
                                            <hr class="my-2">
                                            <div class="d-flex align-items-center text-success small">
                                                <i class="bi bi-shield-check fs-5 me-2"></i>
                                                <span>Estimated delivery in 2-4 business days.</span>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>

                        </div>
                    </div>
                    <% } %>
                </div>

            <% } %>

        </div>
    </main>

    <!-- SHOPPING CART MODAL (For navbar cart access) -->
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
                    <div id="cartEmptyAlert" class="text-center py-5 d-none">
                        <i class="bi bi-cart-x fs-1 text-muted d-block mb-3"></i>
                        <h5 class="fw-bold text-dark">Your Cart is Currently Empty</h5>
                        <p class="text-muted">Explore the catalog and add items you'd like to purchase.</p>
                        <a href="products.jsp" class="btn btn-primary">
                            <i class="bi bi-shop me-1"></i>Browse Products
                        </a>
                    </div>
                    <div id="cartItemsContainer"></div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Close</button>
                    <a href="products.jsp" class="btn btn-primary btn-sm">Go to Store</a>
                </div>
            </div>
        </div>
    </div>

    <!-- Reusable Footer -->
    <%@ include file="includes/footer.jsp" %>

    <!-- Bootstrap 5 Bundle JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/cart.js"></script>
</body>
</html>
