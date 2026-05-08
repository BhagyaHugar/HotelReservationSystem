<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.hotel.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp?error=Please sign in to book a room");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Book ${hotel.name} | StayNova</title>
    <link rel="stylesheet" href="css/style.css?v=4">
    <script>
        function updatePrice() {
            const basePrice = ${hotel.basePrice};
            const roomType = document.getElementById("roomType").value;
            const numRooms = document.getElementById("numRooms").value;
            const checkIn = new Date(document.getElementById("checkIn").value);
            const checkOut = new Date(document.getElementById("checkOut").value);
            
            let multiplier = 1.0;
            if(roomType === "Double Room") multiplier = 1.5;
            if(roomType === "Deluxe Room") multiplier = 2.0;
            if(roomType === "Family Room") multiplier = 2.5;

            let isDayStay = document.getElementById("bookingTypeToggle").value === "day";
            let customTotalInput = document.getElementById("customTotal");
            
            let total = 0;
            if (isDayStay) {
                let hours = parseInt(document.getElementById("stayDuration").value);
                // e.g. basePrice 100 -> 10/hr
                let hourlyRate = (basePrice / 10.0);
                total = hourlyRate * multiplier * numRooms * hours;
            } else {
                let days = 1;
                if(!isNaN(checkIn) && !isNaN(checkOut)) {
                    if(checkOut <= checkIn) {
                        alert("Check-Out date must be after Check-In date");
                        document.getElementById("checkOut").value = "";
                        document.getElementById("priceDisplay").innerText = "₹0.00";
                        return;
                    }
                    days = (checkOut - checkIn) / (1000 * 60 * 60 * 24);
                }
                total = basePrice * multiplier * numRooms * days;
            }

            customTotalInput.value = total.toFixed(2);
            document.getElementById("priceDisplay").innerText = "₹" + total.toFixed(2);
        }

        function toggleBookingType() {
            let type = document.getElementById("bookingTypeToggle").value;
            if (type === "day") {
                document.getElementById("nightDates").style.display = "none";
                document.getElementById("dayHours").style.display = "block";
                // auto-fill checkout date to match checkin date to satisfy backend constraints
                document.getElementById("checkOut").value = document.getElementById("checkIn").value;
            } else {
                document.getElementById("nightDates").style.display = "block";
                document.getElementById("dayHours").style.display = "none";
            }
            updatePrice();
        }

        let qrTimerInterval;
        function showQRPayment(e) {
            e.preventDefault();
            const total = document.getElementById("customTotal").value;
            if(!total || total <= 0) {
                alert("Please fill all details correctly first.");
                return;
            }
            
            document.getElementById("qrModal").classList.add("active");
            document.getElementById("qrTotal").innerText = "₹" + total;
            document.getElementById("randomBookingId").innerText = Math.floor(100000 + Math.random() * 900000);
            
            let timeLeft = 300; // 5 minutes
            const timerDisplay = document.getElementById("paymentTimer");
            
            clearInterval(qrTimerInterval);
            qrTimerInterval = setInterval(() => {
                timeLeft--;
                let m = Math.floor(timeLeft / 60);
                let s = timeLeft % 60;
                timerDisplay.innerText = "Waiting for payment... (" + (m < 10 ? '0' : '') + m + ":" + (s < 10 ? '0' : '') + s + ")";
                
                if (timeLeft <= 0) {
                    clearInterval(qrTimerInterval);
                    if(document.getElementById("qrModal").classList.contains("active")) {
                        alert("Payment timed out!");
                        closeQRModal();
                    }
                }
            }, 1000);
        }

        function closeQRModal() {
            document.getElementById("qrModal").classList.remove("active");
        }

        function confirmPayment() {
            alert("Payment Successful! Processing booking...");
            document.getElementById("bookingForm").submit();
        }
    </script>
</head>
<body>
    <div class="page-loader"><div class="spinner"></div></div>
    
    <nav class="navbar">
        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
        <ul class="nav-links">
            <li><a href="home"><i class="fa-solid fa-house"></i> Home</a></li>
            <li><a href="ReservationServlet?action=list"><i class="fa-solid fa-suitcase"></i> My Bookings</a></li>
            <li><a href="AuthServlet?action=logout"><i class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
        </ul>
    </nav>

    <section class="section-padding fade-in">
        <h2 class="section-title">Complete your <span>Booking</span></h2>
        
        <div style="display:grid; grid-template-columns: 1fr 1fr; gap: 2rem; max-width:1000px; margin:0 auto;">
            <!-- Hotel Info -->
            <div class="card">
                <img src="${hotel.image}" alt="${hotel.name}" class="card-img-top" style="height:300px;">
                <div class="card-body">
                    <h3 class="card-title">${hotel.name} <i class="fa-solid fa-location-dot" style="color:var(--primary-color);"></i></h3>
                    <p style="color:var(--text-secondary); margin-bottom: 0.5rem;"><i class="fa-solid fa-location-crosshairs" style="color:var(--primary-color);"></i> ${hotel.location}</p>
                    <p style="color:var(--text-secondary); margin-bottom: 1rem;">${hotel.description}</p>
                    <div style="background: rgba(2, 12, 27, 0.5); padding:1rem; border-radius:8px;">
                        <span style="display:block; color:var(--text-secondary); font-size:0.9rem;">Estimated Total Price:</span>
                        <div id="priceDisplay" style="font-size:2rem; font-weight:700; color:var(--primary-color);">₹0.00</div>
                    </div>
                </div>
            </div>

            <!-- Booking Form -->
            <div class="form-container" style="margin:0; width:100%;">
                <form id="bookingForm" action="ReservationServlet" method="POST" onchange="updatePrice()" onsubmit="showQRPayment(event)">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="hotelId" value="${hotel.id}">
                    <input type="hidden" name="customTotal" id="customTotal" value="">

                    <div class="input-group no-icon">
                        <label>Booking Type</label>
                        <select id="bookingTypeToggle" onchange="toggleBookingType()" required>
                            <option value="night">🌙 Night Stay (Default)</option>
                            <option value="day">☀️ Day Stay (Hourly)</option>
                        </select>
                    </div>

                    <div class="input-group no-icon">
                        <label>Room Type</label>
                        <select id="roomType" name="roomType" required>
                            <option value="Single Room">Single Room</option>
                            <option value="Double Room">Double Room</option>
                            <option value="Deluxe Room">Deluxe Room</option>
                            <option value="Family Room">Family Room</option>
                        </select>
                    </div>

                    <div class="input-group no-icon" style="display:grid; grid-template-columns:1fr 1fr; gap:1rem;">
                        <div>
                            <label>Rooms</label>
                            <input type="number" id="numRooms" name="numRooms" min="1" value="1" required>
                        </div>
                        <div>
                            <label>Guests</label>
                            <input type="number" name="guests" min="1" value="1" required>
                        </div>
                    </div>

                    <div class="input-group no-icon">
                        <label>Check-In Date</label>
                        <input type="date" id="checkIn" name="checkIn" required onchange="toggleBookingType()">
                    </div>

                    <div id="nightDates">
                        <div class="input-group no-icon">
                            <label>Check-Out Date</label>
                            <input type="date" id="checkOut" name="checkOut" required>
                        </div>
                    </div>

                    <div id="dayHours" style="display:none;">
                        <div class="input-group no-icon">
                            <label>Duration (Hours)</label>
                            <select id="stayDuration" onchange="updatePrice()">
                                <option value="3">3 Hours</option>
                                <option value="6">6 Hours</option>
                                <option value="12">12 Hours</option>
                            </select>
                        </div>
                    </div>

                    <button type="submit" class="btn-primary" style="width:100%; justify-content:center; margin-top:1rem;">
                        <i class="fa-solid fa-qrcode"></i> Proceed to Payment
                    </button>
                </form>
            </div>
        </div>
    </section>

    <!-- QR Payment Modal Popup -->
    <div class="modal-overlay" id="qrModal">
        <div class="modal-content" style="max-width:400px; text-align:center;">
            <div class="modal-header">
                <h3 style="color:var(--primary-color); margin:0;">Complete Payment</h3>
                <button class="modal-close" onclick="closeQRModal()"><i class="fa-solid fa-xmark"></i></button>
            </div>
            <div class="modal-body" style="padding: 2rem;">
                <p style="font-weight:bold; font-size:1.2rem;">${hotel.name}</p>
                <p style="color:var(--text-secondary); margin-bottom: 1.5rem;">Booking ID: #<span id="randomBookingId"></span></p>
                
                <div style="background:white; padding:1.5rem; border-radius:12px; display:inline-block; margin-bottom: 1.5rem; box-shadow: 0 4px 15px rgba(0,0,0,0.2);">
                    <img src="images/qr.png" alt="Scan to Pay" style="width: 200px; height: 200px; object-fit: contain;">
                    <p style="margin-top: 10px; font-weight: 500; font-size: 0.9rem; color: #333;">Scan this QR code to make payment</p>
                </div>
                
                <div id="qrTotal" style="font-size: 2.2rem; font-weight:700; color:var(--primary-color); margin-bottom: 0.5rem;">₹0.00</div>
                <div id="paymentTimer" style="color:#e74c3c; font-size: 0.9rem; margin-bottom: 1.5rem; font-weight:500;">Waiting for payment... (05:00)</div>
                
                <button onclick="confirmPayment()" class="btn-primary" style="width:100%; justify-content:center; padding: 1rem;">
                    <i class="fa-solid fa-check-double"></i> I Have Paid
                </button>
            </div>
        </div>
    </div>
    
    <script src="js/script.js"></script>
</body>
</html>
