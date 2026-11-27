<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("userId") != null) {
        response.sendRedirect("products.jsp");
    } else {
        response.sendRedirect("login.jsp");
    }
%>
