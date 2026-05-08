<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.hotel.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp?error=Please sign in to view bookings");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Bookings | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>

    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
        <ul class="nav-links">
            <li><a href="home"><i class="fa-solid fa-house"></i> Home</a></li>
            <li><a href="ReservationServlet?action=list" class="active"><i class="fa-solid fa-suitcase"></i> My Bookings</a></li>
            <li><a href="AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
        </ul>
    </nav>

    <section class="section-padding fade-in">
        <div style="display:grid; grid-template-columns: 1fr 3fr; gap: 2rem;">
            <!-- User Profile Section -->
            <div class="card" style="height: fit-content; text-align:center;">
                <div class="card-body" style="padding: 2rem;">
                    <div style="width: 100px; height: 100px; border-radius: 50%; background: rgba(212,175,55,0.1); color: var(--primary-color); display:flex; align-items:center; justify-content:center; font-size:3rem; margin: 0 auto 1.5rem;">
                        <i class="fa-solid fa-user-tie"></i>
                    </div>
                    <h3 style="margin-bottom: 0.5rem; color:var(--text-primary);"><%= user.getFullName() %></h3>
                    <p style="color:var(--text-secondary); font-size:0.9rem; margin-bottom: 0.5rem;"><i class="fa-solid fa-envelope"></i> <%= user.getEmail() %></p>
                    <p style="color:var(--text-secondary); font-size:0.9rem; margin-bottom: 1.5rem;"><i class="fa-solid fa-phone"></i> <%= user.getPhone() %></p>
                    <span class="badge badge-success" style="font-size:0.9rem; padding: 5px 15px;">Active <%= user.getRole().toUpperCase() %></span>
                </div>
            </div>

            <!-- Bookings List Section -->
            <div class="card" style="border:none;">
                <div class="card-body">
                    <h3 class="card-title" style="margin-bottom:1.5rem; justify-content:flex-start; gap:10px;">
                        <i class="fa-solid fa-calendar-check"></i> My Reservations
                    </h3>
                    
                    <c:if test="${not empty sessionScope.error}">
                        <div class="alert alert-error"><i class="fa-solid fa-circle-exclamation"></i> ${sessionScope.error}</div>
                        <c:remove var="error" scope="session" />
                    </c:if>
                    <c:if test="${not empty sessionScope.message}">
                        <div class="alert alert-success"><i class="fa-solid fa-circle-check"></i> ${sessionScope.message}</div>
                        <c:remove var="message" scope="session" />
                    </c:if>

                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th>Ref ID</th>
                                    <th>Hotel</th>
                                    <th>Details</th>
                                    <th>Duration</th>
                                    <th>Price</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="res" items="${listReservations}">
                                    <tr>
                                        <td style="font-weight:600; color:var(--primary-color);">#<c:out value="${res.id}" /></td>
                                        <td>
                                            <strong><c:out value="${res.hotelName}" /></strong>
                                        </td>
                                        <td>
                                            <c:out value="${res.roomType}" /><br>
                                            <span style="font-size:0.85rem; color:var(--text-secondary);"><c:out value="${res.numRooms}" /> Rooms &bull; <c:out value="${res.guests}" /> Guests</span>
                                        </td>
                                        <td><c:out value="${res.checkIn}" /> <br>to<br> <c:out value="${res.checkOut}" /></td>
                                        <td style="font-weight:700; color:var(--primary-color);">₹<c:out value="${res.totalPrice}" /></td>
                                        <td>
                                            <c:if test="${res.status == 'Confirmed'}"><span class="badge badge-success"><i class="fa-solid fa-check"></i> Confirmed</span></c:if>
                                            <c:if test="${res.status == 'Cancelled'}"><span class="badge badge-danger"><i class="fa-solid fa-xmark"></i> Cancelled</span></c:if>
                                        </td>
                                        <td>
                                            <c:if test="${res.status == 'Confirmed'}">
                                                <a href="ReservationServlet?action=cancel&id=<c:out value='${res.id}' />" class="action-btn" onclick="return confirm('Cancel this reservation?');"><i class="fa-solid fa-trash"></i></a>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listReservations}">
                                    <tr>
                                        <td colspan="7" style="text-align:center; padding: 2rem; color: var(--text-secondary);">
                                            <i class="fa-solid fa-calendar-xmark" style="font-size: 2rem; margin-bottom: 1rem; display:block;"></i>
                                            No reservations found. <a href="home">Book one now.</a>
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </section>
    
    <script src="js/script.js"></script>
</body>
</html>
