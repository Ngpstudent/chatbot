<%@ page import="java.sql.*" %>
    <%@ page contentType="text/html" %>
        <html>

        <body>
            <h1>Database Connection Test</h1>
            <% try { Class.forName("com.mysql.cj.jdbc.Driver"); Connection
                c=DriverManager.getConnection("jdbc:mysql://localhost:3306/medibot_db?useSSL=false&serverTimezone=UTC", "root"
                , "Benny@2112" ); out.println("<h2 style='color:green'>SUCCESS! Connected.</h2>");
                c.close();
                } catch (Exception e) {
                out.println("<h2 style='color:red'>ERROR</h2>");
                out.println(e.getMessage());
                e.printStackTrace(new java.io.PrintWriter(out));
                }
                %>
        </body>

        </html>