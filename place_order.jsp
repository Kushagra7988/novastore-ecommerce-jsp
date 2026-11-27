<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.util.regex.*" %>
<%@ include file="includes/db.jsp" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    
    // If not logged in, prompt user to login
    if (userId == null) {
        response.sendRedirect("login.jsp?error=unauthorized");
        return;
    }

    String shippingName = request.getParameter("shipping_name");
    String shippingAddress = request.getParameter("shipping_address");
    String paymentMethod = request.getParameter("payment_method");
    String totalAmountStr = request.getParameter("total_amount");
    String cartData = request.getParameter("cart_data");

    if (shippingName == null || shippingAddress == null || totalAmountStr == null || cartData == null || cartData.trim().isEmpty() || "[]".equals(cartData.trim())) {
        response.sendRedirect("products.jsp?msg=empty_cart");
        return;
    }

    double totalAmount = 0.0;
    try {
        totalAmount = Double.parseDouble(totalAmountStr);
    } catch (Exception e) {
        totalAmount = 0.0;
    }

    // Generate unique human-readable order number
    String orderNumber = "ORD-" + System.currentTimeMillis() % 1000000 + "-" + (int)(Math.random() * 900 + 100);

    Connection conn = null;
    PreparedStatement pstmtOrder = null;
    PreparedStatement pstmtItem = null;
    PreparedStatement pstmtStock = null;
    ResultSet rsOrder = null;

    try {
        conn = getConnection();
        conn.setAutoCommit(false); // Transaction

        // 1. Insert into orders table
        String insertOrderSql = "INSERT INTO orders (order_number, user_id, total_amount, shipping_name, shipping_address, payment_method, status) VALUES (?, ?, ?, ?, ?, ?, 'Confirmed')";
        pstmtOrder = conn.prepareStatement(insertOrderSql, Statement.RETURN_GENERATED_KEYS);
        pstmtOrder.setString(1, orderNumber);
        pstmtOrder.setInt(2, userId);
        pstmtOrder.setDouble(3, totalAmount);
        pstmtOrder.setString(4, shippingName.trim());
        pstmtOrder.setString(5, shippingAddress.trim());
        pstmtOrder.setString(6, paymentMethod != null ? paymentMethod : "Credit Card");

        pstmtOrder.executeUpdate();
        rsOrder = pstmtOrder.getGeneratedKeys();

        int orderId = 0;
        if (rsOrder.next()) {
            orderId = rsOrder.getInt(1);
        } else {
            throw new SQLException("Failed to retrieve generated order ID.");
        }

        // 2. Parse Cart Data JSON without requiring external libraries
        // Example cart item: {"id":1,"name":"Apple MacBook Air M2","category":"Electronics","price":1099.99,"image_url":"...","quantity":1}
        Pattern itemPattern = Pattern.compile("\\{([^\\}]+)\\}");
        Matcher matcher = itemPattern.matcher(cartData);

        String insertItemSql = "INSERT INTO order_items (order_id, product_id, product_name, price, quantity, subtotal) VALUES (?, ?, ?, ?, ?, ?)";
        pstmtItem = conn.prepareStatement(insertItemSql);

        String updateStockSql = "UPDATE products SET stock = GREATEST(0, stock - ?) WHERE id = ?";
        pstmtStock = conn.prepareStatement(updateStockSql);

        while (matcher.find()) {
            String itemBlock = matcher.group(1);

            int pId = 0;
            String pName = "Product";
            double pPrice = 0.0;
            int pQty = 1;

            // Extract id
            Matcher mId = Pattern.compile("\"id\"\\s*:\\s*(\\d+)").matcher(itemBlock);
            if (mId.find()) pId = Integer.parseInt(mId.group(1));

            // Extract name
            Matcher mName = Pattern.compile("\"name\"\\s*:\\s*\"([^\"]+)\"").matcher(itemBlock);
            if (mName.find()) pName = mName.group(1);

            // Extract price
            Matcher mPrice = Pattern.compile("\"price\"\\s*:\\s*([0-9.]+)").matcher(itemBlock);
            if (mPrice.find()) pPrice = Double.parseDouble(mPrice.group(1));

            // Extract quantity
            Matcher mQty = Pattern.compile("\"quantity\"\\s*:\\s*(\\d+)").matcher(itemBlock);
            if (mQty.find()) pQty = Integer.parseInt(mQty.group(1));

            double subtotal = pPrice * pQty;

            // Add order item batch
            pstmtItem.setInt(1, orderId);
            pstmtItem.setInt(2, pId);
            pstmtItem.setString(3, pName);
            pstmtItem.setDouble(4, pPrice);
            pstmtItem.setInt(5, pQty);
            pstmtItem.setDouble(6, subtotal);
            pstmtItem.addBatch();

            // Update product stock
            if (pId > 0) {
                pstmtStock.setInt(1, pQty);
                pstmtStock.setInt(2, pId);
                pstmtStock.addBatch();
            }
        }

        pstmtItem.executeBatch();
        pstmtStock.executeBatch();

        conn.commit(); // Commit transaction

        // Successful order placement -> redirect to orders.jsp with clear_cart signal
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Processing Order...</title>
</head>
<body>
    <script>
        // Clear cart in browser storage after successful checkout
        localStorage.removeItem("novastore_cart");
        window.location.href = "orders.jsp?order_success=<%= orderNumber %>";
    </script>
</body>
</html>
<%
        return;

    } catch (Exception ex) {
        if (conn != null) {
            try { conn.rollback(); } catch (Exception ignored) {}
        }
        ex.printStackTrace();
        response.sendRedirect("products.jsp?error=" + java.net.URLEncoder.encode("Order processing failed: " + ex.getMessage(), "UTF-8"));
    } finally {
        closeQuietly(rsOrder);
        closeQuietly(pstmtOrder);
        closeQuietly(pstmtItem);
        closeQuietly(pstmtStock);
        closeQuietly(conn);
    }
%>
