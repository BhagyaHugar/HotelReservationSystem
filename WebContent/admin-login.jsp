<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>

    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
        <ul class="nav-links">
            <li><a href="home"><i class="fa-solid fa-house"></i> Home</a></li>
            <li><a href="login.jsp"><i class="fa-solid fa-right-to-bracket"></i> User Login</a></li>
            <li><a href="admin-login.jsp" class="active"><i class="fa-solid fa-shield-halved"></i> Admin</a></li>
        </ul>
    </nav>

    <section class="section-padding" style="display:flex; align-items:center; min-height: 100vh;">
        <div class="form-container fade-in">
            <h2 style="text-align:center; color:var(--primary-color); margin-bottom:0.75rem;"><i class="fa-solid fa-shield-halved"></i> Admin Access</h2>
            <p style="text-align:center; color:var(--text-secondary); margin-bottom:2rem;">Only authorized admin users can continue.</p>

            <% String error = request.getParameter("error"); if(error != null) out.print("<div class='alert alert-error'><i class='fa-solid fa-circle-exclamation'></i> " + error + "</div>"); %>
            <% String msg = request.getParameter("msg"); if(msg != null) out.print("<div class='alert alert-success'><i class='fa-solid fa-circle-check'></i> " + msg + "</div>"); %>

            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="adminLogin">
                <div class="input-group">
                    <label>Username</label>
                    <input type="text" name="username" required placeholder="Bhagya">
                    <i class="fa-solid fa-user-shield icon"></i>
                </div>
                <div class="input-group">
                    <label>Password</label>
                    <input type="password" name="password" required placeholder="••••••••••">
                    <i class="fa-solid fa-lock icon"></i>
                </div>
                <button type="submit" class="btn-primary" style="width:100%; justify-content:center;">Login as Admin</button>
            </form>

            <div style="text-align:center; margin-top:1.5rem; color:var(--text-secondary); font-size:0.9rem;">
                This page is for the site administrator only.
            </div>
        </div>
    </section>

    <script src="js/script.js"></script>
</body>
</html>