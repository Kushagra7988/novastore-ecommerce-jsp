<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    Integer currentUserId = (Integer) session.getAttribute("userId");
    String currentFullName = (String) session.getAttribute("fullName");
    String currentUsername = (String) session.getAttribute("username");
%>
<nav class="navbar navbar-expand-lg navbar-dark bg-dark sticky-top shadow-sm py-2">
    <div class="container">
        <!-- Brand -->
        <a class="navbar-brand fw-bold text-white d-flex align-items-center me-4" href="products.jsp">
            <i class="bi bi-bag-check-fill text-primary fs-3 me-2"></i>
            <span class="fs-4">Nova<span class="text-primary">Store</span></span>
        </a>

        <!-- Mobile toggler -->
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarContent" aria-controls="navbarContent" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navbarContent">
            <!-- Nav Links -->
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 align-items-lg-center">
                <li class="nav-item">
                    <a class="nav-link text-white" href="products.jsp"><i class="bi bi-shop me-1"></i>All Products (50)</a>
                </li>
                <% if (currentUserId != null) { %>
                <li class="nav-item">
                    <a class="nav-link text-white-50" href="orders.jsp"><i class="bi bi-clock-history me-1"></i>Order History</a>
                </li>
                <% } %>
                <li class="nav-item">
                    <a class="nav-link text-warning" href="setup_db.jsp" title="Database Configuration & Demo Seeder">
                        <i class="bi bi-database-fill-gear me-1"></i>DB Setup
                    </a>
                </li>
            </ul>

            <!-- Search form -->
            <form class="d-flex my-2 my-lg-0 me-lg-3" method="GET" action="products.jsp" id="navSearchForm">
                <div class="input-group">
                    <input class="form-control form-control-sm" type="search" name="search" id="liveSearchInput" placeholder="Search 50 products..." aria-label="Search" value="<%= request.getParameter("search") != null ? request.getParameter("search") : "" %>">
                    <button class="btn btn-primary btn-sm" type="submit"><i class="bi bi-search"></i></button>
                </div>
            </form>

            <!-- Cart & User Actions -->
            <div class="d-flex align-items-center gap-2">
                <!-- Shopping Cart Button with Badge -->
                <button type="button" class="btn btn-outline-light position-relative me-2" data-bs-toggle="modal" data-bs-target="#cartModal" id="cartBtn">
                    <i class="bi bi-cart3 fs-5"></i>
                    <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" id="cartCountBadge">0</span>
                </button>

                <% if (currentUserId != null) { %>
                    <!-- User Dropdown Menu -->
                    <div class="dropdown">
                        <button class="btn btn-primary dropdown-toggle d-flex align-items-center gap-2" type="button" id="userMenuBtn" data-bs-toggle="dropdown" aria-expanded="false">
                            <i class="bi bi-person-circle fs-5"></i>
                            <span class="d-none d-sm-inline fw-semibold"><%= currentFullName != null ? currentFullName : currentUsername %></span>
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end shadow border-0" aria-labelledby="userMenuBtn">
                            <li class="dropdown-header">Signed in as <strong>@<%= currentUsername %></strong></li>
                            <li><a class="dropdown-item" href="orders.jsp"><i class="bi bi-bag-check me-2 text-primary"></i>My Order History</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item text-danger" href="logout.jsp"><i class="bi bi-box-arrow-right me-2"></i>Sign Out</a></li>
                        </ul>
                    </div>
                <% } else { %>
                    <a href="login.jsp" class="btn btn-primary btn-sm px-3 fw-semibold">
                        <i class="bi bi-box-arrow-in-right me-1"></i>Sign In
                    </a>
                <% } %>
            </div>
        </div>
    </div>
</nav>
