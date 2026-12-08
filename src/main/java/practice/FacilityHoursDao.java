package practice;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.time.LocalTime;

final class FacilityHoursDao {
    record Hours(int facilityId, String facilityName, LocalTime openingTime, LocalTime closingTime) {
    }

    enum UpdateResult {
        SAVED, FACILITY_NOT_FOUND, CONFLICTING_BOOKING
    }

    Hours find(Connection connection, int facilityId) throws SQLException {
        return readHours(connection, facilityId, false);
    }

    UpdateResult update(Connection connection, int facilityId, LocalTime opening, LocalTime closing)
            throws SQLException {
        connection.setAutoCommit(false);
        try {
            if (readHours(connection, facilityId, true) == null) {
                connection.rollback();
                return UpdateResult.FACILITY_NOT_FOUND;
            }
            if (hasConflictingBooking(connection, facilityId, opening, closing)) {
                connection.rollback();
                return UpdateResult.CONFLICTING_BOOKING;
            }

            String sql = "UPDATE facilities SET opening_time = ?, closing_time = ? WHERE facility_id = ?";
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setTime(1, Time.valueOf(opening));
                statement.setTime(2, Time.valueOf(closing));
                statement.setInt(3, facilityId);
                statement.executeUpdate();
            }
            connection.commit();
            return UpdateResult.SAVED;
        } catch (SQLException e) {
            try {
                connection.rollback();
            } catch (SQLException rollbackError) {
                e.addSuppressed(rollbackError);
            }
            throw e;
        }
    }

    private Hours readHours(Connection connection, int facilityId, boolean lock) throws SQLException {
        String sql = """
            SELECT facility_id, facility_name, opening_time, closing_time
            FROM facilities
            WHERE facility_id = ?
            """;
        if (lock) {
            sql += " FOR UPDATE";
        }
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return null;
                }
                return new Hours(row.getInt("facility_id"), row.getString("facility_name"),
                    row.getObject("opening_time", LocalTime.class),
                    row.getObject("closing_time", LocalTime.class));
            }
        }
    }

    private boolean hasConflictingBooking(Connection connection, int facilityId, LocalTime opening,
                                          LocalTime closing) throws SQLException {
        String sql = """
            SELECT EXISTS (
                SELECT 1
                FROM time_slots s
                JOIN bookings b ON b.booking_id = s.reserved_booking_id
                WHERE s.facility_id = ?
                  AND s.slot_date >= DATE(UTC_TIMESTAMP() + INTERVAL 8 HOUR)
                  AND TIMESTAMP(s.slot_date, s.end_time) > UTC_TIMESTAMP() + INTERVAL 8 HOUR
                  AND b.status = 'CONFIRMED'
                  AND (s.start_time < ? OR s.end_time > ?)
            )
            """;
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            statement.setTime(2, Time.valueOf(opening));
            statement.setTime(3, Time.valueOf(closing));
            try (ResultSet row = statement.executeQuery()) {
                row.next();
                return row.getBoolean(1);
            }
        }
    }
}
