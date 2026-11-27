<%@ page import="java.sql.*, java.io.*, java.util.*" %>
<%!
    // =========================================================================
    // DYNAMIC DATABASE CONFIGURATION & CONNECTION MANAGER
    // Loads from WEB-INF/db.properties or Application Context automatically.
    // =========================================================================
    public static String DB_DRIVER = "com.mysql.cj.jdbc.Driver";
    public static String DB_HOST = "localhost";
    public static String DB_PORT = "3306";
    public static String DB_NAME = "ecommerce_db";
    public static String DB_USER = "root";
    public static String DB_PASS = "";

    public static synchronized void loadConfig(String propPath) {
        if (propPath == null) return;
        File file = new File(propPath);
        if (file.exists()) {
            InputStream in = null;
            try {
                in = new FileInputStream(file);
                Properties props = new Properties();
                props.load(in);
                if (props.getProperty("db.host") != null) DB_HOST = props.getProperty("db.host").trim();
                if (props.getProperty("db.port") != null) DB_PORT = props.getProperty("db.port").trim();
                if (props.getProperty("db.name") != null) DB_NAME = props.getProperty("db.name").trim();
                if (props.getProperty("db.user") != null) DB_USER = props.getProperty("db.user").trim();
                if (props.getProperty("db.pass") != null) DB_PASS = props.getProperty("db.pass").trim();
            } catch (Exception ignored) {
            } finally {
                if (in != null) try { in.close(); } catch (Exception ignored) {}
            }
        }
    }

    public static synchronized void saveConfig(String propPath, String host, String port, String name, String user, String pass) {
        DB_HOST = host;
        DB_PORT = port;
        DB_NAME = name;
        DB_USER = user;
        DB_PASS = pass;

        if (propPath == null) return;
        OutputStream out = null;
        try {
            File file = new File(propPath);
            File parent = file.getParentFile();
            if (parent != null && !parent.exists()) {
                parent.mkdirs();
            }
            Properties props = new Properties();
            props.setProperty("db.host", host);
            props.setProperty("db.port", port);
            props.setProperty("db.name", name);
            props.setProperty("db.user", user);
            props.setProperty("db.pass", pass != null ? pass : "");
            out = new FileOutputStream(file);
            props.store(out, "NovaStore Database Configuration (Updated Automatically)");
        } catch (Exception ignored) {
        } finally {
            if (out != null) try { out.close(); } catch (Exception ignored) {}
        }
    }

    public static String getJdbcUrl() {
        return "jdbc:mysql://" + DB_HOST + ":" + DB_PORT + "/" + DB_NAME + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    }

    public static Connection getConnection() throws SQLException, ClassNotFoundException {
        try {
            Class.forName(DB_DRIVER);
        } catch (ClassNotFoundException e) {
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch (ClassNotFoundException ex) {
                throw new ClassNotFoundException("MySQL JDBC Driver not found! Ensure 'mysql-connector-j-*.jar' is placed in Tomcat's 'lib' or 'WEB-INF/lib' folder.", ex);
            }
        }
        return DriverManager.getConnection(getJdbcUrl(), DB_USER, DB_PASS);
    }

    public static void closeQuietly(AutoCloseable res) {
        if (res != null) {
            try { res.close(); } catch (Exception ignored) {}
        }
    }
%>
<%
    // Automatically load configuration on every JSP request
    try {
        String propFilePath = application.getRealPath("/WEB-INF/db.properties");
        loadConfig(propFilePath);

        // Check if runtime context attributes exist (from setup_db.jsp)
        if (application.getAttribute("DB_PASS") != null) DB_PASS = (String) application.getAttribute("DB_PASS");
        if (application.getAttribute("DB_USER") != null) DB_USER = (String) application.getAttribute("DB_USER");
        if (application.getAttribute("DB_HOST") != null) DB_HOST = (String) application.getAttribute("DB_HOST");
        if (application.getAttribute("DB_PORT") != null) DB_PORT = (String) application.getAttribute("DB_PORT");
        if (application.getAttribute("DB_NAME") != null) DB_NAME = (String) application.getAttribute("DB_NAME");
    } catch (Exception ignored) {}
%>
