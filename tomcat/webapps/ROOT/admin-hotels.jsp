<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.hotel.model.User" %>
<%@ page import="com.hotel.model.Hotel" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !"admin".equals(adminUser.getRole())) {
        response.sendRedirect("login.jsp?error=Admin Access Required");
        return;
    }
    Hotel editHotel = (Hotel) request.getAttribute("editHotel");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Hotels | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <style>
        .admin-nav { display: flex; gap: 1rem; margin-bottom: 2rem; }
        .admin-nav a { padding: 0.8rem 1.5rem; background: var(--bg-card); color: var(--text-secondary); border-radius: 8px; border: 1px solid rgba(255,255,255,0.05); font-weight:500; }
        .admin-nav a.active { background: rgba(212,175,55,0.1); color: var(--primary-color); border-color: var(--primary-color); }
        .admin-nav a:hover { transform: translateY(-2px); }
        .hotel-grid { display:grid; grid-template-columns: 1.1fr 1.4fr; gap:2rem; align-items:start; }
        .page-banner { background: linear-gradient(135deg, rgba(212,175,55,0.12), rgba(17, 34, 64, 0.75)); border: 1px solid rgba(212,175,55,0.18); border-radius: 16px; padding: 1.25rem 1.5rem; margin-bottom: 2rem; display:flex; justify-content:space-between; align-items:center; gap:1rem; }
        .page-banner small { color: var(--text-secondary); }
    </style>
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>

    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova Admin.</div>
        <ul class="nav-links">
            <li><a href="home"><i class="fa-solid fa-arrow-left"></i> Back to Site</a></li>
            <li><a href="AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
        </ul>
    </nav>

    <section class="section-padding fade-in">
        <h2 class="section-title">Hotel <span>Inventory</span></h2>
        <div class="page-banner">
            <div>
                <strong style="font-size:1.1rem;">Hotel catalog management</strong><br>
                <small>Add, update, and remove properties with location and pricing details.</small>
            </div>
            <span class="badge badge-success">Admin Only</span>
        </div>

        <c:if test="${not empty param.msg}">
            <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${param.msg}" /></div>
        </c:if>
        
        <div class="admin-nav">
            <a href="AdminServlet?action=dashboard"><i class="fa-solid fa-list-check"></i> Manage Bookings</a>
            <a href="AdminServlet?action=hotels" class="active"><i class="fa-solid fa-building"></i> Manage Hotels</a>
        </div>

        <div class="hotel-grid">
            <div class="form-container" style="max-width:100%; margin:0;">
                <h3 style="margin-bottom:1rem; color:var(--primary-color);"><c:out value="${editHotel != null ? 'Edit Hotel' : 'Add New Hotel'}" /></h3>
                <form action="AdminServlet" method="POST">
                    <input type="hidden" name="action" value="${editHotel != null ? 'updateHotel' : 'addHotel'}">
                    <c:if test="${editHotel != null}">
                        <input type="hidden" name="id" value="${editHotel.id}">
                    </c:if>
                    <input type="text" name="name" required placeholder="Hotel Name" value="${editHotel != null ? editHotel.name : ''}" style="width:100%; padding:0.8rem; margin-bottom:1rem; border-radius:5px;">
                    <input type="text" name="location" required placeholder="Location" value="${editHotel != null ? editHotel.location : 'Davanagere, Karnataka'}" style="width:100%; padding:0.8rem; margin-bottom:1rem; border-radius:5px;">
                    <input type="text" name="image" required placeholder="Image URL" value="${editHotel != null ? editHotel.image : ''}" style="width:100%; padding:0.8rem; margin-bottom:1rem; border-radius:5px;">
                    <input type="number" step="0.01" name="basePrice" required placeholder="Base Price / Night" value="${editHotel != null ? editHotel.basePrice : ''}" style="width:100%; padding:0.8rem; margin-bottom:1rem; border-radius:5px;">
                    <textarea name="description" required placeholder="Description..." style="width:100%; padding:0.8rem; height:110px; margin-bottom:1rem; border-radius:5px;">${editHotel != null ? editHotel.description : ''}</textarea>
                    <div style="display:flex; gap:0.75rem; flex-wrap:wrap;">
                        <button type="submit" class="btn-primary"><c:out value="${editHotel != null ? 'Update Hotel' : 'Add Hotel'}" /></button>
                        <c:if test="${editHotel != null}">
                            <a href="AdminServlet?action=hotels" class="btn-primary" style="background:var(--bg-card); color:var(--text-primary); border:1px solid rgba(255,255,255,0.08);">Cancel Edit</a>
                        </c:if>
                    </div>
                </form>
            </div>

            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Hotel Name</th>
                            <th>Location</th>
                            <th>Base Rate</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="hotel" items="${hotels}">
                            <tr>
                                <td><c:out value="${hotel.id}" /></td>
                                <td style="font-weight:600; color:var(--text-primary);"><c:out value="${hotel.name}" /></td>
                                <td><c:out value="${hotel.location}" /></td>
                                <td style="color:var(--primary-color); font-weight:600;">₹<c:out value="${hotel.basePrice}" /></td>
                                <td>
                                    <div style="display:flex; gap:0.5rem; flex-wrap:wrap;">
                                        <a href="AdminServlet?action=hotels&editId=${hotel.id}" class="action-btn" style="background:#3498db;">Edit</a>
                                        <form action="AdminServlet" method="post" style="margin:0;">
                                            <input type="hidden" name="action" value="deleteHotel">
                                            <input type="hidden" name="id" value="${hotel.id}">
                                            <button type="submit" class="action-btn" style="background:#e74c3c;" onclick="return confirm('Delete this hotel? This will remove related bookings too.');">Delete</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </section>
    
    <script src="js/script.js"></script>
</body>
</html>
