<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session != null) {
        session.removeAttribute("userId");
        session.removeAttribute("username");
        session.removeAttribute("fullName");
        session.removeAttribute("userEmail");
        session.invalidate();
    }
    response.sendRedirect("login.jsp?msg=logged_out");
%>
