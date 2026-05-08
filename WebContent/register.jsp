<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>

    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
        <ul class="nav-links">
            <li><a href="index.jsp"><i class="fa-solid fa-house"></i> Home</a></li>
            <li><a href="admin-login.jsp"><i class="fa-solid fa-shield-halved"></i> Admin</a></li>
            <li><a href="login.jsp"><i class="fa-solid fa-right-to-bracket"></i> Login</a></li>
        </ul>
    </nav>

    <section class="section-padding" style="display:flex; align-items:center; min-height: 100vh;">
        <div class="form-container fade-in">
            <h2 style="text-align:center; color:var(--primary-color); margin-bottom:2rem;"><i class="fa-solid fa-user-plus"></i> Create Account</h2>
            
            <% String error = request.getParameter("error"); if(error != null) out.print("<div class='alert alert-error'><i class='fa-solid fa-circle-exclamation'></i> " + error + "</div>"); %>
            
            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="register">
                <div class="input-group">
                    <label>Full Name</label>
                    <input type="text" name="fullName" required placeholder="John Doe">
                    <i class="fa-solid fa-user icon"></i>
                </div>
                <div class="input-group">
                    <label>Email Address</label>
                    <input type="email" name="email" required placeholder="john@example.com">
                    <i class="fa-solid fa-envelope icon"></i>
                </div>
                <div class="input-group">
                    <label>Mobile Number (For OTP Login)</label>
                    <input type="text" name="phone" required placeholder="1234567890">
                    <i class="fa-solid fa-phone icon"></i>
                </div>
                <div class="input-group">
                    <label>Password (or Default OTP Pin)</label>
                    <input type="password" name="password" required placeholder="••••••••">
                    <i class="fa-solid fa-lock icon"></i>
                </div>
                <button type="submit" class="btn-primary" style="width:100%; justify-content:center;">Register Now</button>
            </form>
            <div style="text-align:center; margin-top:1.5rem; color:var(--text-secondary); font-size:0.9rem;">
                Already have an account? <a href="login.jsp">Login here</a>
            </div>
        </div>
    </section>
    
    <script src="js/script.js"></script>
</body>
</html>
