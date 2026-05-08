package com.hotel.controller;

import com.hotel.dao.HotelDAO;
import com.hotel.dao.ReservationDAO;
import com.hotel.model.Hotel;
import com.hotel.model.Reservation;
import com.hotel.model.User;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.List;

@WebServlet("/ReservationServlet")
public class ReservationServlet extends HttpServlet {
    
    private ReservationDAO reservationDAO;
    private HotelDAO hotelDAO;

    public void init() {
        reservationDAO = new ReservationDAO();
        hotelDAO = new HotelDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) { action = "list"; }

        try {
            switch (action) {
                case "bookForm":
                    showBookingForm(request, response);
                    break;
                case "add":
                    insertReservation(request, response);
                    break;
                case "cancel":
                    cancelReservation(request, response);
                    break;
                case "list":
                default:
                    listMyReservations(request, response);
                    break;
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    private void showBookingForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int hotelId = Integer.parseInt(request.getParameter("hotelId"));
        Hotel hotel = hotelDAO.getHotelById(hotelId);
        request.setAttribute("hotel", hotel);
        RequestDispatcher dispatcher = request.getRequestDispatcher("book-room.jsp");
        dispatcher.forward(request, response);
    }

    private void listMyReservations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        List<Reservation> listReservations = reservationDAO.getReservationsByUser(user.getId());
        request.setAttribute("listReservations", listReservations);
        RequestDispatcher dispatcher = request.getRequestDispatcher("reservation-list.jsp");
        dispatcher.forward(request, response);
    }

    private void insertReservation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute("user");
        int hotelId = Integer.parseInt(request.getParameter("hotelId"));
        String roomType = request.getParameter("roomType");
        int numRooms = Integer.parseInt(request.getParameter("numRooms"));
        int guests = Integer.parseInt(request.getParameter("guests"));
        Date checkIn = new Date(System.currentTimeMillis());
        Date checkOut = new Date(System.currentTimeMillis() + 86400000L); // +1 day
        try {
            String ci = request.getParameter("checkIn");
            if (ci != null && !ci.trim().isEmpty()) checkIn = Date.valueOf(ci);
            
            String co = request.getParameter("checkOut");
            if (co != null && !co.trim().isEmpty()) checkOut = Date.valueOf(co);
        } catch (Exception e) {}
        
        // Calculate days & pricing
        long diff = checkOut.getTime() - checkIn.getTime();
        int days = (int) (diff / (1000 * 60 * 60 * 24));
        if (days <= 0) days = 1;
        
        Hotel hotel = hotelDAO.getHotelById(hotelId);
        double multiplier = 1.0;
        if(roomType.equals("Double Room")) multiplier = 1.5;
        if(roomType.equals("Deluxe Room")) multiplier = 2.0;
        if(roomType.equals("Family Room")) multiplier = 2.5;
        
        double totalPrice = hotel.getBasePrice() * multiplier * numRooms * days;
        
        String customTotal = request.getParameter("customTotal");
        if (customTotal != null && !customTotal.isEmpty()) {
            try { totalPrice = Double.parseDouble(customTotal); } catch(Exception e) {}
        }
        Reservation newRev = new Reservation();
        newRev.setUserId(user.getId());
        newRev.setHotelId(hotelId);
        newRev.setRoomType(roomType);
        newRev.setNumRooms(numRooms);
        newRev.setGuests(guests);
        newRev.setCheckIn(checkIn);
        newRev.setCheckOut(checkOut);
        newRev.setTotalPrice(totalPrice);
        
        if (reservationDAO.insertReservation(newRev)) {
            request.getSession().setAttribute("message", "Booking confirmed! Total: ₹" + totalPrice);
        } else {
            request.getSession().setAttribute("error", "Error creating reservation. Please try again.");
        }
        response.sendRedirect("ReservationServlet?action=list");
    }

    private void cancelReservation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        User user = (User) request.getSession().getAttribute("user");
        if (user != null && "admin".equals(user.getRole())) {
            reservationDAO.updateReservationStatus(id, "Cancelled");
        } else {
            reservationDAO.cancelReservationForUser(id, user.getId());
        }
        response.sendRedirect("ReservationServlet?action=list");
    }
}
