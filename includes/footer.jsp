<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<footer class="bg-dark text-white pt-5 pb-4 mt-auto">
    <div class="container">
        <!-- Feature Highlights -->
        <div class="row g-4 pb-4 mb-4 border-bottom border-secondary text-center text-md-start">
            <div class="col-md-3">
                <div class="d-flex align-items-center justify-content-center justify-content-md-start">
                    <i class="bi bi-truck fs-1 text-primary me-3"></i>
                    <div>
                        <h6 class="mb-0 fw-bold">Free Fast Shipping</h6>
                        <small class="text-white-50">On all orders over $99</small>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="d-flex align-items-center justify-content-center justify-content-md-start">
                    <i class="bi bi-shield-check fs-1 text-success me-3"></i>
                    <div>
                        <h6 class="mb-0 fw-bold">100% Secure Checkout</h6>
                        <small class="text-white-50">Encrypted payment data</small>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="d-flex align-items-center justify-content-center justify-content-md-start">
                    <i class="bi bi-arrow-counterclockwise fs-1 text-warning me-3"></i>
                    <div>
                        <h6 class="mb-0 fw-bold">30 Days Returns</h6>
                        <small class="text-white-50">Hassle-free money back</small>
                    </div>
                </div>
            </div>
            <div class="col-md-3">
                <div class="d-flex align-items-center justify-content-center justify-content-md-start">
                    <i class="bi bi-headset fs-1 text-info me-3"></i>
                    <div>
                        <h6 class="mb-0 fw-bold">24/7 Dedicated Support</h6>
                        <small class="text-white-50">We are always here to help</small>
                    </div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <!-- Brand Column -->
            <div class="col-lg-4 col-md-6">
                <h5 class="fw-bold mb-3 d-flex align-items-center">
                    <i class="bi bi-bag-check-fill text-primary me-2"></i>NovaStore
                </h5>
                <p class="text-white-50 small mb-3">
                    A modern Java Server Pages (JSP) and Bootstrap e-commerce application. Connected to SQL database with user authentication, 50 demo products, and real-time order history tracking.
                </p>
                <div class="d-flex gap-2">
                    <a href="setup_db.jsp" class="btn btn-sm btn-outline-warning">
                        <i class="bi bi-database-gear me-1"></i>Re-seed 50 Products
                    </a>
                </div>
            </div>

            <!-- Quick Links -->
            <div class="col-lg-2 col-md-6">
                <h6 class="fw-bold text-uppercase mb-3 text-light">Categories</h6>
                <ul class="list-unstyled text-white-50 small mb-0">
                    <li class="mb-2"><a href="products.jsp?category=Electronics" class="text-decoration-none text-white-50">Electronics (10)</a></li>
                    <li class="mb-2"><a href="products.jsp?category=Fashion" class="text-decoration-none text-white-50">Fashion & Wear (10)</a></li>
                    <li class="mb-2"><a href="products.jsp?category=Home" class="text-decoration-none text-white-50">Home & Kitchen (10)</a></li>
                    <li class="mb-2"><a href="products.jsp?category=Sports" class="text-decoration-none text-white-50">Sports & Fitness (8)</a></li>
                    <li class="mb-2"><a href="products.jsp?category=Beauty" class="text-decoration-none text-white-50">Beauty & Care (6)</a></li>
                    <li class="mb-2"><a href="products.jsp?category=Books" class="text-decoration-none text-white-50">Books & Desk (6)</a></li>
                </ul>
            </div>

            <!-- Account Links -->
            <div class="col-lg-2 col-md-6">
                <h6 class="fw-bold text-uppercase mb-3 text-light">Account</h6>
                <ul class="list-unstyled text-white-50 small mb-0">
                    <li class="mb-2"><a href="login.jsp" class="text-decoration-none text-white-50">Sign In</a></li>
                    <li class="mb-2"><a href="login.jsp?tab=register" class="text-decoration-none text-white-50">Create Account</a></li>
                    <li class="mb-2"><a href="orders.jsp" class="text-decoration-none text-white-50">Order History</a></li>
                    <li class="mb-2"><a href="products.jsp" class="text-decoration-none text-white-50">Catalog</a></li>
                </ul>
            </div>

            <!-- Tech Stack -->
            <div class="col-lg-4 col-md-6">
                <h6 class="fw-bold text-uppercase mb-3 text-light">Technology Stack</h6>
                <div class="d-flex flex-wrap gap-2 mb-3">
                    <span class="badge bg-secondary">JavaServer Pages (JSP)</span>
                    <span class="badge bg-secondary">Apache Tomcat</span>
                    <span class="badge bg-secondary">Bootstrap 5</span>
                    <span class="badge bg-secondary">JavaScript (ES6+)</span>
                    <span class="badge bg-secondary">MySQL / SQL Server</span>
                    <span class="badge bg-secondary">JDBC Architecture</span>
                </div>
                <p class="text-white-50 small mb-0">
                    Engineered to run seamlessly on standard Apache Tomcat servlet/JSP containers.
                </p>
            </div>
        </div>

        <div class="text-center text-white-50 small mt-4 pt-3 border-top border-secondary">
            &copy; 2026 NovaStore. All rights reserved.
        </div>
    </div>
</footer>

<!-- Toast Notification Container for Cart Feedback -->
<div class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index: 1100;">
    <div id="cartToast" class="toast align-items-center text-white bg-primary border-0 shadow" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body d-flex align-items-center">
                <i class="bi bi-cart-check-fill fs-4 me-2"></i>
                <span id="toastMessage">Item added to cart!</span>
            </div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
        </div>
    </div>
</div>
