package practice;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public final class BookingAdminDao {
    public record Booking(int id, String reference, String customer, String email, String facility,
                   LocalDate date, String slots, BigDecimal total, LocalDateTime createdAt,
                   String status, boolean ended) {
    }

    List<Booking> findAll(Connection connection, String status) throws SQLException {
        String sql = """
            SELECT b.booking_id, b.booking_reference, u.full_name, u.email, f.facility_name,
                   b.booking_date, b.total_fee, b.created_at, b.status,
                   (SELECT GROUP_CONCAT(CONCAT(TIME_FORMAT(s.start_time, '%H:%i'), '-',
                               TIME_FORMAT(s.end_time, '%H:%i')) ORDER BY s.start_time SEPARATOR ', ')
                    FROM booking_slots bs JOIN time_slots s ON s.slot_id = bs.slot_id
                    WHERE bs.booking_id = b.booking_id) AS slot_times,
                   (SELECT MAX(TIMESTAMP(s.slot_date, s.end_time))
                    FROM booking_slots bs JOIN time_slots s ON s.slot_id = bs.slot_id
                    WHERE bs.booking_id = b.booking_id) AS end_at
            FROM bookings b JOIN users u ON u.user_id = b.user_id
            JOIN facilities f ON f.facility_id = b.facility_id
            """;
        if (!status.isEmpty()) {
            sql += " WHERE b.status = ?";
        }
        sql += " ORDER BY b.created_at DESC, b.booking_id DESC";
        List<Booking> bookings = new ArrayList<>();
        LocalDateTime now = LocalDateTime.now(SlotDao.CAMPUS_ZONE);
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            if (!status.isEmpty()) {
                statement.setString(1, status);
            }
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    LocalDateTime endAt = rows.getObject("end_at", LocalDateTime.class);
                    bookings.add(new Booking(rows.getInt("booking_id"), rows.getString("booking_reference"),
                        rows.getString("full_name"), rows.getString("email"), rows.getString("facility_name"),
                        rows.getObject("booking_date", LocalDate.class), rows.getString("slot_times"),
                        rows.getBigDecimal("total_fee"), rows.getObject("created_at", LocalDateTime.class),
                        rows.getString("status"), endAt != null && !endAt.isAfter(now)));
                }
            }
        }
        return bookings;
    }

    String changeStatus(Connection connection, int bookingId, String status) throws SQLException {
        int facilityId = facilityId(connection, bookingId);
        if (facilityId == 0) {
            return "Booking not found.";
        }
        connection.setAutoCommit(false);
        try {
            try (PreparedStatement statement = connection.prepareStatement(
                    "SELECT facility_id FROM facilities WHERE facility_id = ? FOR UPDATE")) {
                statement.setInt(1, facilityId);
                try (ResultSet row = statement.executeQuery()) {
                    if (!row.next()) {
                        connection.rollback();
                        return "Facility not found.";
                    }
                }
            }
            String message = changeLockedBooking(connection, bookingId, status);
            connection.commit();
            return message;
        } catch (SQLException e) {
            connection.rollback();
            throw e;
        }
    }

    private String changeLockedBooking(Connection connection, int bookingId, String status) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT status FROM bookings WHERE booking_id = ? FOR UPDATE")) {
            statement.setInt(1, bookingId);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return "Booking not found.";
                }
                if (!"CONFIRMED".equals(row.getString("status"))) {
                    return "Only confirmed bookings can be cancelled or marked as completed.";
                }
            }
        }
        if ("COMPLETED".equals(status) && !hasEnded(connection, bookingId)) {
            return "A booking can be completed after its last slot has ended.";
        }
        boolean cancel = "CANCELLED".equals(status);
        String sql = cancel
            ? "UPDATE bookings SET status = 'CANCELLED', cancelled_at = UTC_TIMESTAMP() + INTERVAL 8 HOUR WHERE booking_id = ?"
            : "UPDATE bookings SET status = 'COMPLETED' WHERE booking_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            statement.executeUpdate();
        }
        if (cancel) {
            try (PreparedStatement statement = connection.prepareStatement(
                    "UPDATE time_slots SET reserved_booking_id = NULL WHERE reserved_booking_id = ?")) {
                statement.setInt(1, bookingId);
                statement.executeUpdate();
            }
        }
        return cancel ? "Booking cancelled and its slots released." : "Booking marked as completed.";
    }

    private boolean hasEnded(Connection connection, int bookingId) throws SQLException {
        String sql = """
            SELECT MAX(TIMESTAMP(s.slot_date, s.end_time)) AS end_at
            FROM booking_slots bs JOIN time_slots s ON s.slot_id = bs.slot_id WHERE bs.booking_id = ?
            """;
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            try (ResultSet row = statement.executeQuery()) {
                row.next();
                LocalDateTime endAt = row.getObject("end_at", LocalDateTime.class);
                return endAt != null && !endAt.isAfter(LocalDateTime.now(SlotDao.CAMPUS_ZONE));
            }
        }
    }

    private int facilityId(Connection connection, int bookingId) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT facility_id FROM bookings WHERE booking_id = ?")) {
            statement.setInt(1, bookingId);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? row.getInt("facility_id") : 0;
            }
        }
    }
}
