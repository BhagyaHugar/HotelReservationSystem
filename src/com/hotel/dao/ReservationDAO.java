package com.hotel.dao;

import com.hotel.model.Reservation;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReservationDAO {

    public boolean insertReservation(Reservation rev) {
        String sql = "INSERT INTO reservations (userId, hotelId, roomType, numRooms, guests, checkIn, checkOut, totalPrice, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Confirmed')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, rev.getUserId());
            stmt.setInt(2, rev.getHotelId());
            stmt.setString(3, rev.getRoomType());
            stmt.setInt(4, rev.getNumRooms());
            stmt.setInt(5, rev.getGuests());
            stmt.setDate(6, rev.getCheckIn());
            stmt.setDate(7, rev.getCheckOut());
            stmt.setDouble(8, rev.getTotalPrice());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Reservation> getReservationsByUser(int userId) {
        List<Reservation> list = new ArrayList<>();
        String sql = "SELECT res.*, h.name as hotelName, u.fullName, u.email, u.phone FROM reservations res " +
                     "JOIN hotels h ON res.hotelId = h.id " +
                     "JOIN users u ON res.userId = u.id WHERE res.userId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                list.add(mapReservation(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Reservation> getAllReservations() {
        List<Reservation> list = new ArrayList<>();
        String sql = "SELECT res.*, h.name as hotelName, u.fullName, u.email, u.phone FROM reservations res " +
                     "JOIN hotels h ON res.hotelId = h.id " +
                     "JOIN users u ON res.userId = u.id";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapReservation(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean cancelReservation(int id) {
        return updateReservationStatus(id, "Cancelled");
    }

    public boolean cancelReservationForUser(int id, int userId) {
        String sql = "UPDATE reservations SET status = 'Cancelled' WHERE id = ? AND userId = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, id);
            stmt.setInt(2, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateReservationStatus(int id, String status) {
        String sql = "UPDATE reservations SET status = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, status);
            stmt.setInt(2, id);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Reservation mapReservation(ResultSet rs) throws SQLException {
        Reservation r = new Reservation();
        r.setId(rs.getInt("id"));
        r.setUserId(rs.getInt("userId"));
        r.setHotelId(rs.getInt("hotelId"));
        r.setRoomType(rs.getString("roomType"));
        r.setNumRooms(rs.getInt("numRooms"));
        r.setGuests(rs.getInt("guests"));
        r.setCheckIn(rs.getDate("checkIn"));
        r.setCheckOut(rs.getDate("checkOut"));
        r.setTotalPrice(rs.getDouble("totalPrice"));
        r.setStatus(rs.getString("status"));
        r.setHotelName(rs.getString("hotelName"));
        r.setGuestName(rs.getString("fullName"));
        r.setGuestEmail(rs.getString("email"));
        r.setGuestPhone(rs.getString("phone"));
        return r;
    }
}
