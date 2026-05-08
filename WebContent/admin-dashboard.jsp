<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ page import="com.hotel.model.User" %>
<%
    User adminUser = (User) session.getAttribute("user");
    if (adminUser == null || !"admin".equals(adminUser.getRole())) {
        response.sendRedirect("login.jsp?error=Admin Access Required");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <style>
        .admin-nav { display: flex; gap: 1rem; margin-bottom: 2rem; }
        .admin-nav a { padding: 0.8rem 1.5rem; background: var(--bg-card); color: var(--text-secondary); border-radius: 8px; border: 1px solid rgba(255,255,255,0.05); font-weight:500; }
        .admin-nav a.active { background: rgba(212,175,55,0.1); color: var(--primary-color); border-color: var(--primary-color); }
        .admin-nav a:hover { transform: translateY(-2px); }
        .admin-banner { background: linear-gradient(135deg, rgba(212,175,55,0.12), rgba(17, 34, 64, 0.75)); border: 1px solid rgba(212,175,55,0.18); border-radius: 16px; padding: 1.25rem 1.5rem; margin-bottom: 2rem; display:flex; justify-content:space-between; align-items:center; gap:1rem; }
        .admin-banner small { color: var(--text-secondary); }
        .status-group { display:flex; gap:0.5rem; flex-wrap:wrap; }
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
        <h2 class="section-title">Management <span>Dashboard</span></h2>
        <div class="admin-banner">
            <div>
                <strong style="font-size:1.1rem;">Control Center</strong><br>
                <small>Manage bookings, monitor customer activity, and keep the catalog current from one place.</small>
            </div>
            <div class="status-group">
                <span class="badge badge-success">Admin Only</span>
                <span class="badge" style="background:rgba(212,175,55,0.1); color:var(--primary-color);">Secure Session</span>
            </div>
        </div>

        <c:if test="${not empty param.msg}">
            <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${param.msg}" /></div>
        </c:if>
        
        <div class="dashboard-metrics">
            <div class="metric-card">
                <i class="fa-solid fa-book-open metric-icon"></i>
                <div>
                    <h3 style="margin-bottom:0.2rem;">Total Bookings: ${fn:length(listReservations)}</h3>
                    <div style="color:var(--text-secondary); font-size:0.9rem;">Cross-Platform</div>
                </div>
            </div>
            <div class="metric-card" style="border-left-color: #2ecc71;">
                <i class="fa-solid fa-bed metric-icon" style="color: #2ecc71;"></i>
                <div>
                    <h3 style="margin-bottom:0.2rem;">Rooms Available</h3>
                    <div style="color:var(--text-secondary); font-size:0.9rem;">Network Partners</div>
                </div>
            </div>
        </div>

        <div class="admin-nav">
            <a href="AdminServlet?action=dashboard" class="active"><i class="fa-solid fa-list-check"></i> Manage Bookings</a>
            <a href="AdminServlet?action=hotels"><i class="fa-solid fa-door-open"></i> Manage Hotels</a>
        </div>
        
        <div class="table-container">
            <table>
                <thead>
                    <tr>
                        <th>Ref</th>
                        <th>User Details</th>
                        <th>Hotel</th>
                        <th>Booking Type</th>
                        <th>Dates</th>
                        <th>Status</th>
                        <th>Total</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="res" items="${listReservations}">
                        <tr>
                            <td style="color:var(--primary-color); font-weight:600;">#<c:out value="${res.id}" /></td>
                            <td>
                                <strong><c:out value="${res.guestName}" /></strong><br>
                                <small style="color:var(--text-secondary);"><c:out value="${res.guestEmail}" /></small><br>
                                <small style="color:var(--text-secondary);"><c:out value="${res.guestPhone}" /></small>
                            </td>
                            <td style="font-weight:600;"><c:out value="${res.hotelName}" /></td>
                            <td>
                                <c:out value="${res.roomType}" /><br>
                                <small style="color:var(--text-secondary);"><c:out value="${res.numRooms}" /> Rooms &bull; <c:out value="${res.guests}" /> Guests</small>
                            </td>
                            <td><c:out value="${res.checkIn}" /> <br> <c:out value="${res.checkOut}" /></td>
                            <td>
                                <c:if test="${res.status == 'Confirmed'}"><span class="badge badge-success">Confirmed</span></c:if>
                                <c:if test="${res.status == 'Cancelled'}"><span class="badge badge-danger">Cancelled</span></c:if>
                            </td>
                            <td style="font-weight:700; color:var(--primary-color);">₹<c:out value="${res.totalPrice}" /></td>
                            <td>
                                <div style="display:flex; gap:0.5rem; flex-wrap:wrap;">
                                    <c:if test="${res.status == 'Confirmed'}">
                                        <form action="AdminServlet" method="post" style="margin:0;">
                                            <input type="hidden" name="action" value="cancelBooking">
                                            <input type="hidden" name="id" value="${res.id}">
                                            <button type="submit" class="action-btn" style="background:#e74c3c;" onclick="return confirm('Cancel this booking?');">Cancel</button>
                                        </form>
                                    </c:if>
                                    <c:if test="${res.status == 'Cancelled'}">
                                        <form action="AdminServlet" method="post" style="margin:0;">
                                            <input type="hidden" name="action" value="restoreBooking">
                                            <input type="hidden" name="id" value="${res.id}">
                                            <button type="submit" class="action-btn" style="background:#2ecc71;" onclick="return confirm('Restore this booking?');">Restore</button>
                                        </form>
                                    </c:if>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty listReservations}">
                        <tr><td colspan="8" style="text-align:center; padding:2rem;"><i class="fa-solid fa-folder-open"></i> No booking records.</td></tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </section>
    
    <script src="js/script.js"></script>
</body>
</html>
