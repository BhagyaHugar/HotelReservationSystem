<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
        <%@ page import="com.hotel.model.User" %>
            <% User user=(User) session.getAttribute("user"); %>
                <!DOCTYPE html>
                <html lang="en">

                <head>
                    <meta charset="UTF-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1.0">
                    <title>StayNova - Luxury Stays, Just a Click Away</title>
                    <link rel="stylesheet" href="css/style.css?v=4">
                    <link rel="stylesheet" href="css/custom-map.css">
                    <!-- Include FontAwesome for icons -->
                    <link rel="stylesheet"
                        href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
                </head>

                <body>
                    <div class="page-loader">
                        <div class="spinner"></div>
                    </div>

                    <nav class="navbar">
                        <div class="logo"><i class="fa-solid fa-hotel"></i> StayNova.</div>
                        <ul class="nav-links">
                            <li><a href="home" class="active"><i class="fa-solid fa-house"></i> Home</a></li>
                            <% if (user !=null) { %>
                                <li><a href="ReservationServlet?action=list"><i class="fa-solid fa-suitcase"></i> My
                                        Bookings</a></li>
                                <% if ("admin".equals(user.getRole())) { %>
                                    <li><a href="AdminServlet?action=dashboard"><i
                                                class="fa-solid fa-shield-halved"></i> Admin Panel</a></li>
                                    <% } %>
                                        <li><a href="AuthServlet?action=logout"><i
                                                    class="fa-solid fa-arrow-right-from-bracket"></i> Logout</a></li>
                                        <% } else { %>
                                            <li><a href="admin-login.jsp"><i class="fa-solid fa-shield-halved"></i> Admin</a></li>
                                            <li><a href="login.jsp"><i class="fa-solid fa-right-to-bracket"></i>
                                                    Login</a></li>
                                            <li><a href="register.jsp"><i class="fa-solid fa-user-plus"></i>
                                                    Register</a></li>
                                            <% } %>
                        </ul>
                        <% if (user !=null) { %>
                            <div style="color:var(--primary-color); font-weight:600;"><i
                                    class="fa-solid fa-circle-user"></i>
                                <%= user.getFullName() %>
                            </div>
                            <% } %>
                    </nav>

                    <!-- FULL SCREEN BACKGROUND HERO -->
                    <header class="hero">
                        <div class="hero-content text-center">
                            <h1>Luxury Stays,<br><span>Just a Click Away</span></h1>
                            <p
                                style="font-size: 1.2rem; margin-top: 1rem; color: #fff; text-shadow: 0 2px 4px rgba(0,0,0,0.5);">
                                Experience the most famous and premium hotels in Davanagere, Karnataka with StayNova.</p>
                            <a href="#hotels" class="btn-primary"
                                style="padding: 1rem 2.5rem; font-size: 1.1rem; margin-top: 2rem; display:inline-flex;">
                                Explore Collection <i class="fa-solid fa-arrow-down"></i>
                            </a>
                        </div>
                    </header>

                    <section id="hotels" class="section-padding">
                        <h2 class="section-title">Discover <span>Davanagere</span></h2>
                        
                        <div style="max-width: 600px; margin: 0 auto 2rem auto; position: relative;">
                            <input type="text" id="hotelSearch" onkeyup="filterHotels()" placeholder="Search hotels by name..." style="width: 100%; padding: 1rem 1rem 1rem 3rem; border-radius: 30px; border: 1px solid rgba(255,255,255,0.1); background: var(--bg-card); color: white; font-size: 1.1rem; outline: none;">
                            <i class="fa-solid fa-magnifying-glass" style="position: absolute; left: 1.2rem; top: 1.2rem; color: var(--text-secondary); font-size: 1.1rem;"></i>
                        </div>

                        <div class="card-grid" id="hotelGrid">
                            <c:forEach var="hotel" items="${listHotels}">
                                <!-- Deterministic fake rating generation based on ID -->
                                <c:set var="rating" value="4.${hotel.id % 6 + 4}" />
                                <div class="card hotel-card" data-name="${hotel.name}">
                                    <div style="position:relative;">
                                        <img src="${hotel.image}" alt="${hotel.name}" class="card-img-top">
                                        <!-- Rating Badge Floating on image -->
                                        <div style="position:absolute; top:10px; right:10px; display:flex; flex-direction:column; gap: 5px; align-items:flex-end;">
                                            <div style="background:rgba(0,0,0,0.7); padding:4px 10px; border-radius:8px; border:1px solid var(--primary-color); color:var(--primary-color); font-weight:bold;">
                                                <i class="fa-solid fa-star"></i> ${rating}
                                            </div>
                                            <a href="#" onclick="alert('Reviews for ${hotel.name}: \n\n\'Excellent stay!\' - 5/5\n\'Very clean and comfortable.\' - 4/5'); return false;" style="background:rgba(0,0,0,0.7); padding:2px 8px; border-radius:4px; color:white; font-size: 0.75rem; text-decoration: underline;">
                                                Read Reviews
                                            </a>
                                        </div>
                                        <!-- Room Availability Indicator -->
                                        <div style="position:absolute; top:10px; left:10px; background:rgba(46, 204, 113, 0.9); padding:4px 10px; border-radius:8px; color:#fff; font-size: 0.8rem; font-weight:bold; box-shadow: 0 2px 5px rgba(0,0,0,0.3);">
                                            <i class="fa-solid fa-check-circle"></i> Rooms Available
                                        </div>
                                    </div>
                                    <div class="card-body" style="display:flex; flex-direction:column;">
                                        <h3 class="card-title">${hotel.name}</h3>

                                        <div class="hotel-meta">
                                            <span style="color:var(--text-secondary); font-size:0.85rem;">
                                                <i class="fa-solid fa-location-dot"
                                                    style="color:var(--primary-color);"></i> ${hotel.location}
                                            </span>
                                            <button class="btn-map"
                                                onclick="openMapModal('${hotel.name} ${hotel.location}')">
                                                <i class="fa-solid fa-map-location-dot"></i> View on Map
                                            </button>
                                        </div>

                                        <p
                                            style="color:var(--text-secondary); font-size:0.95rem; margin-top:1rem; flex-grow:1; line-height:1.5;">
                                            ${hotel.description}</p>

                                        <div
                                            style="display:flex; justify-content:space-between; align-items:center; margin-top:1.5rem; padding-top:1rem; border-top:1px solid rgba(255,255,255,0.05);">
                                            <div class="card-price" style="margin:0;">
                                                ₹${hotel.basePrice}<span
                                                    style="font-size:0.8rem; color:var(--text-secondary); font-weight:normal;">
                                                    / night</span>
                                            </div>
                                            <a href="ReservationServlet?action=bookForm&hotelId=${hotel.id}"
                                                class="btn-primary" style="margin:0; padding:0.6rem 1.2rem;">Book
                                                Now</a>
                                        </div>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </section>

                    <section id="about" class="section-padding" style="background: rgba(10,25,47,0.5);">
                        <div class="card" style="max-width: 800px; margin: 0 auto; text-align: center; padding: 3rem;">
                            <h2 style="color:var(--primary-color); margin-bottom: 1.5rem; font-size: 2rem;"><i class="fa-solid fa-circle-info"></i> About Our Services</h2>
                            <p style="font-size: 1.1rem; line-height: 1.8; color: var(--text-secondary);">
                                We provide comfortable and affordable hotel stays with easy online booking, real-time room availability, and a secure reservation system. Our goal is to ensure a smooth and pleasant experience for every customer.
                            </p>
                        </div>
                    </section>

                    <section id="contact" class="section-padding">
                        <div class="card" style="max-width: 800px; margin: 0 auto; text-align: center; padding: 3rem; border-color: rgba(212,175,55,0.3);">
                            <h2 style="color:var(--primary-color); margin-bottom: 1.5rem; font-size: 2rem;"><i class="fa-solid fa-headset"></i> Contact & Support</h2>
                            <p style="font-size: 1.1rem; line-height: 1.8; color: var(--text-secondary); margin-bottom: 2rem;">
                                For any queries regarding booking, room availability, or services, feel free to contact us. We are always ready to assist you.
                            </p>
                            <div style="font-size: 1.5rem; font-weight: bold; margin-bottom: 1.5rem; color: #fff;">
                                <i class="fa-solid fa-phone" style="color:var(--primary-color);"></i> Call Owner: 8618143009
                            </div>
                            <a href="tel:8618143009" class="btn-primary" style="padding: 1rem 2.5rem; font-size: 1.1rem;">
                                <i class="fa-solid fa-phone-volume"></i> Call Now
                            </a>
                        </div>
                    </section>

                    <footer>
                        <p>&copy; 2026 StayNova | Luxury Stays Aggregator | Davanagere Tourism Portal.</p>
                    </footer>

                    <!-- Google Maps Modal Popup -->
                    <div class="modal-overlay" id="mapModal">
                        <div class="modal-content">
                            <div class="modal-header">
                                <h3 id="mapModalTitle" style="color:var(--primary-color); margin:0;">Hotel Location</h3>
                                <button class="modal-close" onclick="closeMapModal()"><i
                                        class="fa-solid fa-xmark"></i></button>
                            </div>
                            <div class="modal-body" id="mapBody">
                                <!-- Iframe injected via JS -->
                            </div>
                            <div
                                style="padding:1rem; background:var(--bg-card); display:flex; justify-content:space-between; align-items:center;">
                                <span style="color:var(--text-secondary); font-size:0.9rem;"><i
                                        class="fa-solid fa-location-crosshairs"></i> Exact coordinates loaded via Google
                                    Maps</span>
                                <button class="action-btn" onclick="closeMapModal()"
                                    style="background:var(--bg-secondary); border:1px solid rgba(255,255,255,0.2);">Close
                                    Map</button>
                            </div>
                        </div>
                    </div>

                    <script src="js/script.js"></script>
                    <script>
                        // Modal Logic for Google Maps
                        const mapModal = document.getElementById('mapModal');
                        const mapBody = document.getElementById('mapBody');
                        const mapModalTitle = document.getElementById('mapModalTitle');

                        function openMapModal(searchQuery) {
                            mapModalTitle.innerText = searchQuery.replace(' Davanagere Karnataka', '');

                            // Generate Google Maps Embed Iframe URL. Note: output=embed handles the interactive map preview.
                            const iframeUrl = "https://maps.google.com/maps?q=" + encodeURIComponent(searchQuery) + "&t=&z=14&ie=UTF8&iwloc=&output=embed";

                            mapBody.innerHTML = '<iframe width="100%" height="100%" frameborder="0" scrolling="no" marginheight="0" marginwidth="0" src="' + iframeUrl + '"></iframe>';
                            mapModal.classList.add('active');
                            document.body.style.overflow = 'hidden'; // prevent background scrolling
                        }

                        function closeMapModal() {
                            mapModal.classList.remove('active');
                            document.body.style.overflow = 'auto'; // restore scrolling
                            // Clear iframe to stop loading/audio
                            setTimeout(() => { mapBody.innerHTML = ''; }, 300);
                        }

                        // Close when clicking outside modal content
                        mapModal.addEventListener('click', function (e) {
                            if (e.target === mapModal) {
                                closeMapModal();
                            }
                        });

                        function filterHotels() {
                            let input = document.getElementById('hotelSearch').value.toLowerCase();
                            let cards = document.getElementsByClassName('hotel-card');
                            for (let i = 0; i < cards.length; i++) {
                                let hotelName = cards[i].getAttribute('data-name').toLowerCase();
                                if (hotelName.includes(input)) {
                                    cards[i].style.display = 'flex';
                                } else {
                                    cards[i].style.display = 'none';
                                }
                            }
                        }
                    </script>
                </body>

                </html>