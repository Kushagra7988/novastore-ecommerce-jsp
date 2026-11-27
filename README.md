# NovaStore - E-Commerce Web Platform

A comprehensive, responsive e-commerce web platform developed using **JavaServer Pages (JSP)**, **JavaScript**, **Bootstrap 5**, and connected to a **MySQL** database. Designed for online shoppers to browse products, manage shopping carts, complete checkouts, and review detailed order history, while providing administrators and developers with automated one-click database initialization.

---

## 👥 Project Team

* **Project Members:**
  * Kushagra Upadhyay
  * Adarsh Gupta
  * Abhinav Verma
  * Kaushal Kumar
* **Project Supervisor:**
  * Tejbahadur Sir

---

## 🚀 Key Features

* **Dual-Feature Authentication (Sign In & Register):**
  * Unified, modern Bootstrap 5 tabbed interface for both existing user login and new customer registration.
  * Real-time client-side JavaScript validation (email formatting, password matching, length checks, and interactive `is-valid`/`is-invalid` visual cues).
  * Backend session management and parameterized SQL queries (`PreparedStatement`) to prevent SQL injection.
  * Preloaded demo credentials (`demo` / `demo123`) with a one-click auto-fill testing feature.

* **50 Demo Products Catalog:**
  * Curated catalog of 50 realistic demo products spanning 6 categories: *Electronics*, *Fashion & Wear*, *Home & Kitchen*, *Sports & Fitness*, *Beauty & Personal Care*, and *Books & Workspace*.
  * Real-time client-side live search filtering that updates instantaneously as the user types.
  * Category pill filter navigation with item counts and multi-criteria sorting (Price: Low to High, Price: High to Low, Top Rated, Featured).
  * High-resolution responsive product cards with rating stars, category badges, stock trackers, and image zoom effects.

* **Active Shopping Cart & Instant Checkout:**
  * Persistent shopping cart stored via browser `localStorage` with a dynamic navbar badge counter.
  * Interactive modal cart allowing quantity adjustment (+ / -), automatic subtotal recalculation, free shipping qualification (orders over $99), and estimated tax computations.
  * Express "Buy Now" flow for immediate single-item checkout.
  * Checkout modal with shipping address capture and multiple payment modes (Credit/Debit Card, UPI, Cash on Delivery).

* **Complete Order History Tracking:**
  * Dedicated customer portal displaying historical orders linked to the authenticated user account.
  * Generates unique order reference numbers (e.g., `ORD-849201-123`), date/time stamps, delivery status badges, and shipping address records.
  * Itemized breakdown tables for every order, displaying purchased product titles, unit prices, quantities, and line-item totals.

* **Automated 1-Click Database Setup (`setup_db.jsp`):**
  * Self-contained web utility that automatically creates the database, schema, all 4 relational tables (`users`, `products`, `orders`, `order_items`), and seeds all 50 demo products.
  * Automatically detects and persists database connection settings into `WEB-INF/db.properties`.
  * Includes a live diagnostic probe to verify MySQL status before running queries.

---

## 💻 Tech Stack

* **Frontend:**
  * HTML5 & CSS3
  * JavaScript (ES6+)
  * Bootstrap 5.3.2 (Responsive Grid, Modals, Badges, Tabs)
  * Bootstrap Icons (v1.11.1)
* **Backend:**
  * Java (JDK 17+ / 21+)
  * JavaServer Pages (JSP 2.3+ / Jakarta EE)
  * Java Servlet API
* **Database:**
  * MySQL Server 8.0+ (Relational schema, Foreign Keys, InnoDB engine)
  * MySQL Connector/J JDBC Driver (`mysql-connector-j-*.jar`)
* **Server / Web Container:**
  * Apache Tomcat 9.0+ / 10.x+

---

## 📋 Prerequisites

Before running the project, ensure you have the following installed and configured:

1. **Java Development Kit (JDK):** Version 17 or higher (tested with JDK 17, 21, and latest).
2. **Web Server:** Apache Tomcat 9.0.x or 10.x.
3. **Database Server:** MySQL Server 8.0 or higher (or XAMPP / WampServer with MySQL enabled).
4. **JDBC Driver:** `mysql-connector-j-*.jar` (placed in Tomcat's `lib/` directory or project's `WEB-INF/lib/`).
5. **Modern Web Browser:** Google Chrome, Mozilla Firefox, Microsoft Edge, or Safari.

---

## ⚙️ Installation & Setup

### 1. Deploy the Project to Apache Tomcat
Copy or clone the repository folder into your Apache Tomcat `webapps` directory:
```bash
# Example directory target:
# C:\apache-tomcat\webapps\ecommerce
```
*(Alternatively, copy the contents directly into `webapps/ROOT` to serve from the root URL).*

### 2. Add the MySQL JDBC Driver
Ensure that the MySQL Connector JAR (e.g., `mysql-connector-j-8.x.x.jar`) is placed in your Tomcat libraries folder:
```
apache-tomcat/lib/
```
*(Or inside `webapps/ecommerce/WEB-INF/lib/`)*.

### 3. Start MySQL and Apache Tomcat
* **Start MySQL Server:**
  * Via Windows Services: Press `Win + R`, type `services.msc`, locate **MySQL80** (or **MySQL**), and click **Start**.
  * Or via Administrator Command Prompt:
    ```cmd
    net start MySQL80
    ```
  * Or click **Start** next to MySQL in the XAMPP Control Panel.
* **Start Apache Tomcat:**
  * Run `startup.bat` (Windows) or `./startup.sh` (Linux/macOS) located in the `apache-tomcat/bin/` folder.

### 4. Run the 1-Click Database Setup
Open your web browser and navigate to the automated setup utility:
```
http://localhost:8080/ecommerce/setup_db.jsp
```
1. Verify your MySQL connection settings (Host: `localhost`, Port: `3306`, User: `root`, and your MySQL password).
2. Click **"Run Database Setup & Save Credentials"**.
3. The page will automatically initialize the database `ecommerce_db`, generate all tables, populate all 50 demo products, and store your credentials in `WEB-INF/db.properties`.

---

## 🖥️ Usage

1. **Accessing the Store:**
   * Open `http://localhost:8080/ecommerce/` in your browser.
2. **User Authentication:**
   * Navigate to `login.jsp`.
   * **Login:** Sign in with the demo account (`demo` / `demo123`) using the quick "Auto-Fill Demo" button, or enter your credentials.
   * **Register:** Switch to the "Register" tab to create a brand new customer account with full name, username, email, and password.
3. **Browsing & Searching Products:**
   * On `products.jsp`, use the category navigation pills to filter between Electronics, Fashion, Home, Sports, Beauty, and Books.
   * Use the live search bar at the top to filter items instantly in real time without page reload.
   * Sort products by price or ratings using the sort dropdown menu.
4. **Shopping Cart & Checkout:**
   * Click **"Add to Cart"** on any product to update the cart badge and launch notifications.
   * Open the Cart modal by clicking the shopping cart icon in the navigation bar to increase/decrease item quantities or review tax and shipping.
   * Click **"Proceed to Checkout"**, select your preferred payment mode (Card, UPI, or Cash on Delivery), and submit the order.
5. **Viewing Order History:**
   * Click **"Order History"** in the navigation bar or dropdown to review confirmed orders, itemized receipts, and shipment status.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.
