<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>

    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
        <ul class="nav-links">
            <li><a href="index.jsp"><i class="fa-solid fa-house"></i> Home</a></li>
            <li><a href="admin-login.jsp"><i class="fa-solid fa-shield-halved"></i> Admin</a></li>
            <li><a href="register.jsp"><i class="fa-solid fa-user-plus"></i> Register</a></li>
        </ul>
    </nav>

    <section class="section-padding" style="display:flex; align-items:center; min-height: 100vh;">
        <div class="form-container fade-in">
            <h2 style="text-align:center; color:var(--primary-color); margin-bottom:2rem;"><i class="fa-solid fa-right-to-bracket"></i> Welcome Back</h2>
            
            <% String error = request.getParameter("error"); if(error != null) out.print("<div class='alert alert-error'><i class='fa-solid fa-circle-exclamation'></i> " + error + "</div>"); %>
            <% String msg = request.getParameter("msg"); if(msg != null) out.print("<div class='alert alert-success'><i class='fa-solid fa-circle-check'></i> " + msg + "</div>"); %>
            
            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="login">
                <div class="input-group">
                    <label>Email or Mobile Number (OTP)</label>
                    <input type="text" name="identifier" required placeholder="example@email.com or 1234567890">
                    <i class="fa-solid fa-envelope icon"></i>
                </div>
                <div class="input-group">
                    <label>Password / OTP Code</label>
                    <input type="password" name="password" required placeholder="••••••••">
                    <i class="fa-solid fa-lock icon"></i>
                </div>
                <button type="submit" class="btn-primary" style="width:100%; justify-content:center;">Sign In</button>
            </form>
            <div style="text-align:center; margin-top:1.5rem; color:var(--text-secondary); font-size:0.9rem;">
                <a href="#" onclick="alert('Please check your registered email or phone for a password reset link.'); return false;" style="display:block; margin-bottom:0.5rem; color: var(--text-secondary); text-decoration: underline;">Forgot Password?</a>
                New to StayNova? <a href="register.jsp">Create an account</a>
            </div>
        </div>
    </section>
    
    <script src="js/script.js"></script>
</body>
</html>
