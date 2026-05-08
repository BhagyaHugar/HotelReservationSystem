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
import java.util.List;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {
    private ReservationDAO reservationDAO;
    private HotelDAO hotelDAO;

    public void init() {
        reservationDAO = new ReservationDAO();
        hotelDAO = new HotelDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!isAdmin(request, response)) {
            return;
        }

        String action = request.getParameter("action");
        if ("addHotel".equals(action)) {
            Hotel hotel = readHotel(request);
            hotelDAO.addHotel(hotel);
            response.sendRedirect("AdminServlet?action=hotels&msg=Hotel added successfully");
        } else if ("updateHotel".equals(action)) {
            Hotel hotel = readHotel(request);
            hotel.setId(Integer.parseInt(request.getParameter("id")));
            hotelDAO.updateHotel(hotel);
            response.sendRedirect("AdminServlet?action=hotels&msg=Hotel updated successfully");
        } else if ("deleteHotel".equals(action)) {
            int hotelId = Integer.parseInt(request.getParameter("id"));
            hotelDAO.deleteHotel(hotelId);
            response.sendRedirect("AdminServlet?action=hotels&msg=Hotel deleted successfully");
        } else if ("cancelBooking".equals(action)) {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            reservationDAO.updateReservationStatus(reservationId, "Cancelled");
            response.sendRedirect("AdminServlet?action=dashboard&msg=Booking cancelled");
        } else if ("restoreBooking".equals(action)) {
            int reservationId = Integer.parseInt(request.getParameter("id"));
            reservationDAO.updateReservationStatus(reservationId, "Confirmed");
            response.sendRedirect("AdminServlet?action=dashboard&msg=Booking restored");
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        if (!isAdmin(request, response)) {
            return;
        }

        String action = request.getParameter("action");
        if (action == null) { action = "dashboard"; }

        switch (action) {
            case "hotels":
                listHotels(request, response);
                break;
            case "dashboard":
            default:
                listAllReservations(request, response);
                break;
        }
    }

    private void listAllReservations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Reservation> listReservations = reservationDAO.getAllReservations();
        request.setAttribute("listReservations", listReservations);
        RequestDispatcher dispatcher = request.getRequestDispatcher("admin-dashboard.jsp");
        dispatcher.forward(request, response);
    }
    
    private void listHotels(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Hotel> hotels = hotelDAO.getAllHotels();
        request.setAttribute("hotels", hotels);
        String editId = request.getParameter("editId");
        if (editId != null && !editId.trim().isEmpty()) {
            request.setAttribute("editHotel", hotelDAO.getHotelById(Integer.parseInt(editId)));
        }
        RequestDispatcher dispatcher = request.getRequestDispatcher("admin-hotels.jsp");
        dispatcher.forward(request, response);
    }

    private Hotel readHotel(HttpServletRequest request) {
        return new Hotel(
            0,
            request.getParameter("name"),
            request.getParameter("location"),
            request.getParameter("description"),
            request.getParameter("image"),
            Double.parseDouble(request.getParameter("basePrice"))
        );
    }

    private boolean isAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null || !"admin".equals(user.getRole())) {
            response.sendRedirect("login.jsp?error=Admin Access Required");
            return false;
        }
        return true;
    }
}
