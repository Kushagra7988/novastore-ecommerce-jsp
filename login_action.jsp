<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ include file="includes/db.jsp" %>
<%
    String action = request.getParameter("action");
    if (action == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;

    try {
        conn = getConnection();

        if ("register".equals(action)) {
            String fullName = request.getParameter("full_name");
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String password = request.getParameter("password");

            if (fullName == null || username == null || email == null || password == null ||
                fullName.trim().isEmpty() || username.trim().isEmpty() || email.trim().isEmpty() || password.trim().isEmpty()) {
                response.sendRedirect("login.jsp?tab=register&error=All+fields+are+required");
                return;
            }

            fullName = fullName.trim();
            username = username.trim().toLowerCase();
            email = email.trim().toLowerCase();

            // Check if username or email already taken
            String checkSql = "SELECT id FROM users WHERE username = ? OR email = ?";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setString(1, username);
            pstmt.setString(2, email);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                // User already exists
                response.sendRedirect("login.jsp?tab=register&error=user_exists");
                return;
            }
            rs.close();
            pstmt.close();

            // Insert new user
            String insertSql = "INSERT INTO users (full_name, username, email, password) VALUES (?, ?, ?, ?)";
            pstmt = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, fullName);
            pstmt.setString(2, username);
            pstmt.setString(3, email);
            pstmt.setString(4, password);

            int affected = pstmt.executeUpdate();
            if (affected > 0) {
                int newUserId = 0;
                ResultSet generatedKeys = pstmt.getGeneratedKeys();
                if (generatedKeys.next()) {
                    newUserId = generatedKeys.getInt(1);
                }
                generatedKeys.close();

                // Create session
                session.setAttribute("userId", newUserId);
                session.setAttribute("username", username);
                session.setAttribute("fullName", fullName);
                session.setAttribute("userEmail", email);

                response.sendRedirect("products.jsp?msg=registered");
                return;
            } else {
                response.sendRedirect("login.jsp?tab=register&error=Registration+failed.+Please+try+again.");
                return;
            }

        } else if ("login".equals(action)) {
            String userInput = request.getParameter("username");
            String password = request.getParameter("password");

            if (userInput == null || password == null || userInput.trim().isEmpty() || password.trim().isEmpty()) {
                response.sendRedirect("login.jsp?error=invalid_credentials");
                return;
            }

            userInput = userInput.trim().toLowerCase();

            String query = "SELECT id, full_name, username, email FROM users WHERE (LOWER(username) = ? OR LOWER(email) = ?) AND password = ?";
            pstmt = conn.prepareStatement(query);
            pstmt.setString(1, userInput);
            pstmt.setString(2, userInput);
            pstmt.setString(3, password);

            rs = pstmt.executeQuery();

            if (rs.next()) {
                // Successful login
                int userId = rs.getInt("id");
                String fullName = rs.getString("full_name");
                String username = rs.getString("username");
                String email = rs.getString("email");

                session.setAttribute("userId", userId);
                session.setAttribute("username", username);
                session.setAttribute("fullName", fullName);
                session.setAttribute("userEmail", email);

                response.sendRedirect("products.jsp?msg=welcome");
                return;
            } else {
                // Invalid credentials
                response.sendRedirect("login.jsp?error=invalid_credentials");
                return;
            }
        } else {
            response.sendRedirect("login.jsp");
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        String errorMsg = ex.getMessage();
        if (errorMsg == null || errorMsg.trim().isEmpty()) {
            errorMsg = ex.getClass().getName();
        }
        session.setAttribute("db_error_detail", errorMsg);
        response.sendRedirect("login.jsp?error=db_error");
    } finally {
        closeQuietly(rs);
        closeQuietly(pstmt);
        closeQuietly(conn);
    }
%>
