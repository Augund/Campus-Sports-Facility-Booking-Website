package practice;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

public final class SlotDao {
    static final ZoneOffset CAMPUS_ZONE = ZoneOffset.ofHours(8);

    public record FacilityOption(int id, String name, String status, LocalTime opening, LocalTime closing) {
    }

    public record Slot(int id, LocalTime start, LocalTime end, String status, boolean reserved,
                boolean hasHistory, boolean future, boolean withinHours) {
    }

    List<FacilityOption> facilities(Connection connection) throws SQLException {
        List<FacilityOption> facilities = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT facility_id, facility_name, status, opening_time, closing_time "
                + "FROM facilities ORDER BY facility_name, facility_id");
             ResultSet rows = statement.executeQuery()) {
            while (rows.next()) {
                facilities.add(readFacility(rows));
            }
        }
        return facilities;
    }

    List<Slot> slots(Connection connection, FacilityOption facility, LocalDate date) throws SQLException {
        List<Slot> slots = new ArrayList<>();
        String sql = """
            SELECT s.slot_id, s.start_time, s.end_time, s.status, s.reserved_booking_id,
                EXISTS (SELECT 1 FROM booking_slots bs WHERE bs.slot_id = s.slot_id) AS has_history
            FROM time_slots s WHERE s.facility_id = ? AND s.slot_date = ? ORDER BY s.start_time
            """;
        LocalDateTime now = LocalDateTime.now(CAMPUS_ZONE);
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facility.id());
            statement.setObject(2, date);
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    LocalTime opening = rows.getObject("start_time", LocalTime.class);
                    LocalTime closing = rows.getObject("end_time", LocalTime.class);
                    slots.add(new Slot(rows.getInt("slot_id"), opening, closing, rows.getString("status"),
                        rows.getObject("reserved_booking_id") != null, rows.getBoolean("has_history"),
                        date.atTime(opening).isAfter(now), fits(facility, opening, closing)));
                }
            }
        }
        return slots;
    }

    String changeDay(Connection connection, int facilityId, LocalDate date, String action, LocalTime start,
                     int slotId) throws SQLException {
        connection.setAutoCommit(false);
        try {
            FacilityOption facility = lockFacility(connection, facilityId);
            String message;
            if (facility == null) {
                message = "Facility not found.";
            } else {
                message = switch (action) {
                    case "week" -> {
                        if (!"ACTIVE".equals(facility.status())) {
                            yield "Activate the facility before generating a week of slots.";
                        }
                        for (int day = 0; day < 7; day++) {
                            addSlots(connection, facility, date.plusDays(day), null);
                        }
                        yield "Slots checked from " + date + " through " + date.plusDays(6)
                            + ". Existing reservations and blocked slots were preserved.";
                    }
                    case "generate" -> addSlots(connection, facility, date, null);
                    case "add" -> addSlots(connection, facility, date, start);
                    case "move", "delete", "block", "open" ->
                        changeSlot(connection, facility, date, slotId, action, start);
                    default -> "Invalid slot action.";
                };
            }
            connection.commit();
            return message;
        } catch (SQLException e) {
            connection.rollback();
            throw e;
        }
    }

    String setFacilityStatus(Connection connection, int facilityId, String status) throws SQLException {
        connection.setAutoCommit(false);
        try {
            FacilityOption facility = lockFacility(connection, facilityId);
            if (facility == null) {
                connection.rollback();
                return "Facility not found.";
            }
            try (PreparedStatement statement = connection.prepareStatement(
                    "UPDATE facilities SET status = ? WHERE facility_id = ?")) {
                statement.setString(1, status);
                statement.setInt(2, facilityId);
                statement.executeUpdate();
            }
            int pending = 0;
            if (!"ACTIVE".equals(status)) {
                try (var query = connection.prepareStatement("""
                        SELECT COUNT(DISTINCT b.booking_id) FROM bookings b
                        JOIN time_slots s ON s.reserved_booking_id = b.booking_id
                        WHERE b.facility_id = ? AND b.status = 'CONFIRMED'
                          AND TIMESTAMP(s.slot_date, s.end_time) > ?
                        """)) {
                    query.setInt(1, facilityId);
                    query.setObject(2, LocalDateTime.now(CAMPUS_ZONE));
                    try (var rows = query.executeQuery()) {
                        rows.next();
                        pending = rows.getInt(1);
                    }
                }
            }
            connection.commit();
            return pending == 0 ? "Facility status updated. Existing bookings retain their current status."
                : "Facility status updated. Review " + pending
                    + " upcoming or ongoing confirmed booking(s) in Bookings. None were cancelled.";
        } catch (SQLException e) {
            connection.rollback();
            throw e;
        }
    }

    private FacilityOption lockFacility(Connection connection, int facilityId) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT facility_id, facility_name, status, opening_time, closing_time "
                + "FROM facilities WHERE facility_id = ? FOR UPDATE")) {
            statement.setInt(1, facilityId);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? readFacility(row) : null;
            }
        }
    }

    private FacilityOption readFacility(ResultSet row) throws SQLException {
        return new FacilityOption(row.getInt("facility_id"), row.getString("facility_name"), row.getString("status"),
            row.getObject("opening_time", LocalTime.class), row.getObject("closing_time", LocalTime.class));
    }

    private String addSlots(Connection connection, FacilityOption facility, LocalDate date, LocalTime start)
            throws SQLException {
        LocalDateTime now = LocalDateTime.now(CAMPUS_ZONE);
        if (start != null && (!fits(facility, start, start.plusHours(1)) || !date.atTime(start).isAfter(now))) {
            return "Choose a future slot within the operating hours.";
        }
        String sql = """
            INSERT INTO time_slots (facility_id, slot_date, start_time, end_time)
            VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE slot_id = time_slots.slot_id
            """;
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            for (LocalTime hour = start == null ? facility.opening() : start;
                    hour.isBefore(facility.closing()); hour = hour.plusHours(1)) {
                if (date.atTime(hour).isAfter(now)) {
                    statement.setInt(1, facility.id());
                    statement.setObject(2, date);
                    statement.setObject(3, hour);
                    statement.setObject(4, hour.plusHours(1));
                    statement.addBatch();
                }
                if (start != null) {
                    break;
                }
            }
            statement.executeBatch();
        }
        return start == null ? "Available future hours have been generated for this date."
            : "The requested slot is in the list.";
    }

    private String changeSlot(Connection connection, FacilityOption facility, LocalDate date, int slotId,
                              String action, LocalTime target) throws SQLException {
        Slot slot = slots(connection, facility, date).stream()
            .filter(candidate -> candidate.id() == slotId).findFirst().orElse(null);
        if (slot == null || !slot.future()) {
            return "Select a future slot for this facility and date.";
        }
        if (slot.reserved()) {
            return "This slot has a reservation. Review the booking before changing the slot.";
        }
        if ((action.equals("move") || action.equals("delete")) && slot.hasHistory()) {
            return "This slot has booking history. Use Block to prevent new bookings.";
        }
        if (action.equals("open") && !slot.withinHours()) {
            return "This slot is outside operating hours.";
        }
        String sql;
        switch (action) {
            case "move" -> {
                if (!fits(facility, target, target.plusHours(1))
                        || !date.atTime(target).isAfter(LocalDateTime.now(CAMPUS_ZONE))) {
                    return "Choose a future start time within operating hours.";
                }
                sql = "UPDATE time_slots SET start_time = ?, end_time = ? "
                    + "WHERE slot_id = ? AND reserved_booking_id IS NULL";
            }
            case "delete" -> sql = "DELETE FROM time_slots WHERE slot_id = ? AND reserved_booking_id IS NULL";
            default -> sql = "UPDATE time_slots SET status = ? WHERE slot_id = ? AND reserved_booking_id IS NULL";
        }
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            if (action.equals("move")) {
                statement.setObject(1, target);
                statement.setObject(2, target.plusHours(1));
                statement.setInt(3, slotId);
            } else if (action.equals("delete")) {
                statement.setInt(1, slotId);
            } else {
                statement.setString(1, action.equals("block") ? "BLOCKED" : "OPEN");
                statement.setInt(2, slotId);
            }
            return statement.executeUpdate() == 1 ? "Slot updated." : "The slot is no longer available for editing.";
        } catch (java.sql.SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode() == 1062) {
                return "A slot already starts at that time.";
            }
            if (e.getErrorCode() == 1451) {
                return "This slot has booking history. Use Block instead.";
            }
            throw e;
        }
    }

    private boolean fits(FacilityOption facility, LocalTime start, LocalTime end) {
        return !start.isBefore(facility.opening()) && end.isAfter(start) && !end.isAfter(facility.closing());
    }
}
