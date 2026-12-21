package practice;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeSet;
import java.util.UUID;

final class BookingDao {
    static final int MAX_EQUIPMENT_QTY = 10;
    private static final DateTimeFormatter TIME_FMT = DateTimeFormatter.ofPattern("HH:mm");
    private static final DateTimeFormatter DATE_TIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter REF_DATE_FMT = DateTimeFormatter.BASIC_ISO_DATE;

    public record SlotView(int id, LocalTime start, LocalTime end, String dbStatus,
                           boolean reserved, String displayState) {
        public String label() {
            return start.format(TIME_FMT) + " - " + end.format(TIME_FMT);
        }

        public boolean bookable() {
            return "AVAILABLE".equals(displayState);
        }

        public String stateLabel() {
            return switch (displayState) {
                case "AVAILABLE" -> "Available";
                case "BOOKED" -> "Booked";
                case "BLOCKED" -> "Blocked";
                case "PAST" -> "Past";
                case "FACILITY_CLOSED" -> "Unavailable";
                default -> "Closed";
            };
        }
    }

    public record EquipmentOption(int id, int facilityId, String name,
                                  BigDecimal rentalPrice, String description) {
        public String priceText() {
            return formatMoney(rentalPrice);
        }
    }

    public record BookingItem(String name, int quantity, BigDecimal unitPrice, BigDecimal subtotal) {
        public String unitPriceText() {
            return formatMoney(unitPrice);
        }

        public String subtotalText() {
            return formatMoney(subtotal);
        }
    }

    public record BookingView(int id, String reference, int facilityId, String facilityName,
                              String location, LocalDate date, BigDecimal facilityFee,
                              BigDecimal equipmentFee, BigDecimal totalFee, String status,
                              LocalDateTime createdAt, LocalDateTime cancelledAt,
                              List<String> slotLabels, List<BookingItem> equipmentItems,
                              boolean cancellable) {
        public String facilityFeeText() {
            return formatMoney(facilityFee);
        }

        public String equipmentFeeText() {
            return formatMoney(equipmentFee);
        }

        public String totalFeeText() {
            return formatMoney(totalFee);
        }

        public String createdAtText() {
            return createdAt == null ? "" : createdAt.format(DATE_TIME_FMT);
        }

        public String cancelledAtText() {
            return cancelledAt == null ? "" : cancelledAt.format(DATE_TIME_FMT);
        }
    }

    record CreateResult(boolean success, String reference, String error) {
    }

    record CancelResult(boolean success, String message) {
    }

    private record LockedFacility(int id, LocalTime opening, LocalTime closing,
                                  BigDecimal hourlyRate, String status) {
    }

    private record LockedSlot(int id, int facilityId, LocalDate date, LocalTime start,
                              LocalTime end, String status, boolean reserved) {
        String label() {
            return start.format(TIME_FMT) + " - " + end.format(TIME_FMT);
        }
    }

    private record EquipmentSelection(EquipmentOption option, int quantity) {
    }

    List<SlotView> findSlots(Connection connection, FacilityDao.PublicFacility facility, LocalDate date)
            throws SQLException {
        String sql = """
            SELECT slot_id, start_time, end_time, status, reserved_booking_id
            FROM time_slots
            WHERE facility_id = ? AND slot_date = ?
            ORDER BY start_time
            """;
        LocalDateTime now = LocalDateTime.now(SlotDao.CAMPUS_ZONE);
        List<SlotView> result = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facility.id());
            statement.setObject(2, date);
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    LocalTime start = rows.getObject("start_time", LocalTime.class);
                    LocalTime end = rows.getObject("end_time", LocalTime.class);
                    String status = rows.getString("status");
                    boolean reserved = rows.getObject("reserved_booking_id") != null;
                    boolean future = date.atTime(start).isAfter(now);
                    boolean withinHours = !start.isBefore(facility.opening())
                        && end.isAfter(start) && !end.isAfter(facility.closing());

                    String state;
                    if (reserved) {
                        state = "BOOKED";
                    } else if (!"OPEN".equalsIgnoreCase(status)) {
                        state = "BLOCKED";
                    } else if (!future) {
                        state = "PAST";
                    } else if (!"ACTIVE".equalsIgnoreCase(facility.status())) {
                        state = "FACILITY_CLOSED";
                    } else if (!withinHours) {
                        state = "OUTSIDE_HOURS";
                    } else {
                        state = "AVAILABLE";
                    }
                    result.add(new SlotView(rows.getInt("slot_id"), start, end, status, reserved, state));
                }
            }
        }
        return result;
    }

    List<EquipmentOption> findAvailableEquipment(Connection connection, int facilityId) throws SQLException {
        String sql = """
            SELECT equipment_id, facility_id, equipment_name, rental_price, description
            FROM equipment
            WHERE facility_id = ? AND status = 'AVAILABLE'
            ORDER BY equipment_id
            """;
        List<EquipmentOption> items = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    items.add(new EquipmentOption(
                        rows.getInt("equipment_id"),
                        rows.getInt("facility_id"),
                        rows.getString("equipment_name"),
                        rows.getBigDecimal("rental_price"),
                        rows.getString("description")
                    ));
                }
            }
        }
        return items;
    }

    CreateResult createBooking(Connection connection, int userId, int facilityId, LocalDate bookingDate,
                               TreeSet<Integer> sortedSlotIds, Map<Integer, Integer> requestedEquipment)
            throws SQLException {
        connection.setAutoCommit(false);
        try {
            // Lock order: facility row -> time_slots rows (ascending slot_id)
            LockedFacility facility = lockFacility(connection, facilityId);
            if (facility == null) {
                connection.rollback();
                return new CreateResult(false, null, "The selected facility does not exist.");
            }
            if (!"ACTIVE".equalsIgnoreCase(facility.status())) {
                connection.rollback();
                return new CreateResult(false, null,
                    "This facility is currently unavailable (" + facility.status() + ").");
            }

            List<LockedSlot> slots = lockSlots(connection, sortedSlotIds);
            if (slots.size() != sortedSlotIds.size()) {
                connection.rollback();
                return new CreateResult(false, null, "One or more selected time slots do not exist.");
            }

            LocalDateTime now = LocalDateTime.now(SlotDao.CAMPUS_ZONE);
            for (LockedSlot slot : slots) {
                if (slot.facilityId() != facilityId || !slot.date().equals(bookingDate)) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Selected time slot does not match the chosen facility or date.");
                }
                if (slot.start().isBefore(facility.opening()) || slot.end().isAfter(facility.closing())) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Slot " + slot.label() + " is outside operating hours.");
                }
                if (!slot.date().atTime(slot.start()).isAfter(now)) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Slot " + slot.label() + " has already started or passed.");
                }
                if (!"OPEN".equalsIgnoreCase(slot.status())) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Slot " + slot.label() + " is currently blocked.");
                }
                if (slot.reserved()) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Double booking prevented: Slot " + slot.label() + " has already been reserved.");
                }
            }

            List<EquipmentOption> availableEquipment = findAvailableEquipment(connection, facilityId);
            Map<Integer, EquipmentOption> equipmentMap = new LinkedHashMap<>();
            for (EquipmentOption option : availableEquipment) {
                equipmentMap.put(option.id(), option);
            }

            BigDecimal equipmentFee = moneyZero();
            List<EquipmentSelection> selections = new ArrayList<>();
            for (Map.Entry<Integer, Integer> entry : requestedEquipment.entrySet()) {
                int equipmentId = entry.getKey();
                int qty = entry.getValue();
                if (qty < 1 || qty > MAX_EQUIPMENT_QTY) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "Equipment quantity must be between 0 and " + MAX_EQUIPMENT_QTY + ".");
                }
                EquipmentOption option = equipmentMap.get(equipmentId);
                if (option == null) {
                    connection.rollback();
                    return new CreateResult(false, null,
                        "One or more selected equipment items are unavailable for this facility.");
                }
                BigDecimal unitPrice = scaleMoney(option.rentalPrice());
                equipmentFee = equipmentFee.add(unitPrice.multiply(BigDecimal.valueOf(qty)));
                selections.add(new EquipmentSelection(option, qty));
            }
            equipmentFee = scaleMoney(equipmentFee);

            BigDecimal slotPrice = scaleMoney(facility.hourlyRate());
            BigDecimal facilityFee = scaleMoney(slotPrice.multiply(BigDecimal.valueOf(slots.size())));
            BigDecimal totalFee = scaleMoney(facilityFee.add(equipmentFee));
            String bookingRef = "BK-" + now.toLocalDate().format(REF_DATE_FMT) + "-"
                + UUID.randomUUID().toString().replace("-", "").substring(0, 8).toUpperCase(Locale.ROOT);

            int bookingId;
            String insertBookingSql = """
                INSERT INTO bookings
                    (booking_reference, user_id, facility_id, booking_date,
                     facility_fee, equipment_fee, total_fee, status, cancelled_at)
                VALUES (?, ?, ?, ?, ?, ?, ?, 'CONFIRMED', NULL)
                """;
            try (PreparedStatement statement = connection.prepareStatement(
                    insertBookingSql, Statement.RETURN_GENERATED_KEYS)) {
                statement.setString(1, bookingRef);
                statement.setInt(2, userId);
                statement.setInt(3, facilityId);
                statement.setObject(4, bookingDate);
                statement.setBigDecimal(5, facilityFee);
                statement.setBigDecimal(6, equipmentFee);
                statement.setBigDecimal(7, totalFee);
                statement.executeUpdate();
                try (ResultSet keys = statement.getGeneratedKeys()) {
                    if (!keys.next()) {
                        connection.rollback();
                        return new CreateResult(false, null, "Failed to create booking record.");
                    }
                    bookingId = keys.getInt(1);
                }
            }

            String insertSlotSql = "INSERT INTO booking_slots (booking_id, slot_id, slot_price) VALUES (?, ?, ?)";
            String reserveSlotSql = """
                UPDATE time_slots
                SET reserved_booking_id = ?
                WHERE slot_id = ? AND facility_id = ? AND slot_date = ?
                  AND status = 'OPEN' AND reserved_booking_id IS NULL
                """;
            try (PreparedStatement insertSlot = connection.prepareStatement(insertSlotSql);
                 PreparedStatement reserveSlot = connection.prepareStatement(reserveSlotSql)) {
                for (LockedSlot slot : slots) {
                    insertSlot.setInt(1, bookingId);
                    insertSlot.setInt(2, slot.id());
                    insertSlot.setBigDecimal(3, slotPrice);
                    insertSlot.executeUpdate();

                    reserveSlot.setInt(1, bookingId);
                    reserveSlot.setInt(2, slot.id());
                    reserveSlot.setInt(3, facilityId);
                    reserveSlot.setObject(4, bookingDate);
                    if (reserveSlot.executeUpdate() != 1) {
                        connection.rollback();
                        return new CreateResult(false, null,
                            "Double booking prevented: Slot " + slot.label() + " was just taken.");
                    }
                }
            }

            if (!selections.isEmpty()) {
                String insertEqSql = """
                    INSERT INTO booking_equipment (booking_id, equipment_id, quantity, unit_price)
                    VALUES (?, ?, ?, ?)
                    """;
                try (PreparedStatement insertEq = connection.prepareStatement(insertEqSql)) {
                    for (EquipmentSelection selection : selections) {
                        insertEq.setInt(1, bookingId);
                        insertEq.setInt(2, selection.option().id());
                        insertEq.setInt(3, selection.quantity());
                        insertEq.setBigDecimal(4, scaleMoney(selection.option().rentalPrice()));
                        insertEq.executeUpdate();
                    }
                }
            }

            connection.commit();
            return new CreateResult(true, bookingRef, null);
        } catch (SQLException e) {
            rollbackQuietly(connection, e);
            throw e;
        }
    }

    CancelResult cancelBooking(Connection connection, int userId, int bookingId) throws SQLException {
        int facilityId = findFacilityIdForUserBooking(connection, userId, bookingId);
        if (facilityId == 0) {
            return new CancelResult(false, "Booking not found.");
        }

        connection.setAutoCommit(false);
        try {
            // Lock order: facility row -> booking row -> time_slots rows
            if (lockFacility(connection, facilityId) == null) {
                connection.rollback();
                return new CancelResult(false, "Facility not found.");
            }

            String bookingSql = """
                SELECT facility_id, status
                FROM bookings
                WHERE booking_id = ? AND user_id = ?
                FOR UPDATE
                """;
            try (PreparedStatement statement = connection.prepareStatement(bookingSql)) {
                statement.setInt(1, bookingId);
                statement.setInt(2, userId);
                try (ResultSet row = statement.executeQuery()) {
                    if (!row.next() || row.getInt("facility_id") != facilityId) {
                        connection.rollback();
                        return new CancelResult(false, "Booking not found.");
                    }
                    if (!"CONFIRMED".equalsIgnoreCase(row.getString("status"))) {
                        connection.rollback();
                        return new CancelResult(false, "Only confirmed bookings can be cancelled.");
                    }
                }
            }

            try (PreparedStatement lockSlots = connection.prepareStatement(
                    "SELECT slot_id FROM time_slots WHERE reserved_booking_id = ? ORDER BY slot_id FOR UPDATE")) {
                lockSlots.setInt(1, bookingId);
                try (ResultSet ignored = lockSlots.executeQuery()) {
                    while (ignored.next()) {
                        // Acquired row locks on all currently occupied slots.
                    }
                }
            }

            LocalDateTime firstStart = findEarliestStart(connection, bookingId);
            if (firstStart == null || !firstStart.isAfter(LocalDateTime.now(SlotDao.CAMPUS_ZONE))) {
                connection.rollback();
                return new CancelResult(false,
                    "Bookings can only be cancelled before the first scheduled time slot starts.");
            }

            String cancelSql = """
                UPDATE bookings
                SET status = 'CANCELLED', cancelled_at = UTC_TIMESTAMP() + INTERVAL 8 HOUR
                WHERE booking_id = ? AND user_id = ? AND status = 'CONFIRMED'
                """;
            try (PreparedStatement statement = connection.prepareStatement(cancelSql)) {
                statement.setInt(1, bookingId);
                statement.setInt(2, userId);
                if (statement.executeUpdate() != 1) {
                    connection.rollback();
                    return new CancelResult(false, "This booking could not be cancelled.");
                }
            }

            // Release occupancy while retaining booking_slots history rows.
            try (PreparedStatement releaseSlots = connection.prepareStatement(
                    "UPDATE time_slots SET reserved_booking_id = NULL WHERE reserved_booking_id = ?")) {
                releaseSlots.setInt(1, bookingId);
                releaseSlots.executeUpdate();
            }

            connection.commit();
            return new CancelResult(true, "Booking cancelled and its time slot(s) have been released.");
        } catch (SQLException e) {
            rollbackQuietly(connection, e);
            throw e;
        }
    }

    List<BookingView> findByUser(Connection connection, int userId) throws SQLException {
        String sql = """
            SELECT b.booking_id, b.booking_reference, b.facility_id, f.facility_name, f.location,
                   b.booking_date, b.facility_fee, b.equipment_fee, b.total_fee,
                   b.status, b.created_at, b.cancelled_at
            FROM bookings b
            JOIN facilities f ON f.facility_id = b.facility_id
            WHERE b.user_id = ?
            ORDER BY b.booking_date DESC, b.booking_id DESC
            """;
        LocalDateTime now = LocalDateTime.now(SlotDao.CAMPUS_ZONE);
        List<BookingView> bookings = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    bookings.add(readBookingView(connection, rows, now));
                }
            }
        }
        return bookings;
    }

    BookingView findByReferenceForUser(Connection connection, int userId, String reference) throws SQLException {
        String sql = """
            SELECT b.booking_id, b.booking_reference, b.facility_id, f.facility_name, f.location,
                   b.booking_date, b.facility_fee, b.equipment_fee, b.total_fee,
                   b.status, b.created_at, b.cancelled_at
            FROM bookings b
            JOIN facilities f ON f.facility_id = b.facility_id
            WHERE b.user_id = ? AND b.booking_reference = ?
            """;
        LocalDateTime now = LocalDateTime.now(SlotDao.CAMPUS_ZONE);
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, userId);
            statement.setString(2, reference);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? readBookingView(connection, row, now) : null;
            }
        }
    }

    private BookingView readBookingView(Connection connection, ResultSet row, LocalDateTime now)
            throws SQLException {
        int bookingId = row.getInt("booking_id");
        String status = row.getString("status");
        List<String> slotLabels = new ArrayList<>();
        LocalDateTime earliestStart = null;

        String slotSql = """
            SELECT s.slot_date, s.start_time, s.end_time
            FROM booking_slots bs
            JOIN time_slots s ON s.slot_id = bs.slot_id
            WHERE bs.booking_id = ?
            ORDER BY s.slot_date, s.start_time
            """;
        try (PreparedStatement statement = connection.prepareStatement(slotSql)) {
            statement.setInt(1, bookingId);
            try (ResultSet slotRows = statement.executeQuery()) {
                while (slotRows.next()) {
                    LocalDate slotDate = slotRows.getObject("slot_date", LocalDate.class);
                    LocalTime start = slotRows.getObject("start_time", LocalTime.class);
                    LocalTime end = slotRows.getObject("end_time", LocalTime.class);
                    if (earliestStart == null) {
                        earliestStart = slotDate.atTime(start);
                    }
                    slotLabels.add(start.format(TIME_FMT) + " - " + end.format(TIME_FMT));
                }
            }
        }

        List<BookingItem> items = new ArrayList<>();
        String eqSql = """
            SELECT e.equipment_name, be.quantity, be.unit_price
            FROM booking_equipment be
            JOIN equipment e ON e.equipment_id = be.equipment_id
            WHERE be.booking_id = ?
            ORDER BY e.equipment_id
            """;
        try (PreparedStatement statement = connection.prepareStatement(eqSql)) {
            statement.setInt(1, bookingId);
            try (ResultSet eqRows = statement.executeQuery()) {
                while (eqRows.next()) {
                    int qty = eqRows.getInt("quantity");
                    BigDecimal unit = scaleMoney(eqRows.getBigDecimal("unit_price"));
                    BigDecimal subtotal = scaleMoney(unit.multiply(BigDecimal.valueOf(qty)));
                    items.add(new BookingItem(eqRows.getString("equipment_name"), qty, unit, subtotal));
                }
            }
        }

        boolean cancellable = "CONFIRMED".equalsIgnoreCase(status)
            && earliestStart != null && earliestStart.isAfter(now);
        return new BookingView(
            bookingId,
            row.getString("booking_reference"),
            row.getInt("facility_id"),
            row.getString("facility_name"),
            row.getString("location"),
            row.getObject("booking_date", LocalDate.class),
            scaleMoney(row.getBigDecimal("facility_fee")),
            scaleMoney(row.getBigDecimal("equipment_fee")),
            scaleMoney(row.getBigDecimal("total_fee")),
            status,
            row.getObject("created_at", LocalDateTime.class),
            row.getObject("cancelled_at", LocalDateTime.class),
            slotLabels,
            items,
            cancellable
        );
    }

    private LockedFacility lockFacility(Connection connection, int facilityId) throws SQLException {
        String sql = """
            SELECT facility_id, opening_time, closing_time, hourly_rate, status
            FROM facilities
            WHERE facility_id = ?
            FOR UPDATE
            """;
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, facilityId);
            try (ResultSet row = statement.executeQuery()) {
                if (!row.next()) {
                    return null;
                }
                return new LockedFacility(
                    row.getInt("facility_id"),
                    row.getObject("opening_time", LocalTime.class),
                    row.getObject("closing_time", LocalTime.class),
                    row.getBigDecimal("hourly_rate"),
                    row.getString("status")
                );
            }
        }
    }

    private List<LockedSlot> lockSlots(Connection connection, TreeSet<Integer> sortedSlotIds) throws SQLException {
        String placeholders = String.join(",", Collections.nCopies(sortedSlotIds.size(), "?"));
        String sql = """
            SELECT slot_id, facility_id, slot_date, start_time, end_time, status, reserved_booking_id
            FROM time_slots
            WHERE slot_id IN (%s)
            ORDER BY slot_id
            FOR UPDATE
            """.formatted(placeholders);
        List<LockedSlot> slots = new ArrayList<>();
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            int index = 1;
            for (Integer slotId : sortedSlotIds) {
                statement.setInt(index++, slotId);
            }
            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    slots.add(new LockedSlot(
                        rows.getInt("slot_id"),
                        rows.getInt("facility_id"),
                        rows.getObject("slot_date", LocalDate.class),
                        rows.getObject("start_time", LocalTime.class),
                        rows.getObject("end_time", LocalTime.class),
                        rows.getString("status"),
                        rows.getObject("reserved_booking_id") != null
                    ));
                }
            }
        }
        return slots;
    }

    private int findFacilityIdForUserBooking(Connection connection, int userId, int bookingId) throws SQLException {
        String sql = "SELECT facility_id FROM bookings WHERE booking_id = ? AND user_id = ?";
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            statement.setInt(2, userId);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? row.getInt("facility_id") : 0;
            }
        }
    }

    private LocalDateTime findEarliestStart(Connection connection, int bookingId) throws SQLException {
        String sql = """
            SELECT MIN(TIMESTAMP(s.slot_date, s.start_time)) AS first_start
            FROM booking_slots bs
            JOIN time_slots s ON s.slot_id = bs.slot_id
            WHERE bs.booking_id = ?
            """;
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, bookingId);
            try (ResultSet row = statement.executeQuery()) {
                return row.next() ? row.getObject("first_start", LocalDateTime.class) : null;
            }
        }
    }

    private void rollbackQuietly(Connection connection, SQLException original) {
        try {
            connection.rollback();
        } catch (SQLException rollbackError) {
            original.addSuppressed(rollbackError);
        }
    }

    private static BigDecimal moneyZero() {
        return BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
    }

    private static BigDecimal scaleMoney(BigDecimal value) {
        return (value == null ? BigDecimal.ZERO : value).setScale(2, RoundingMode.HALF_UP);
    }

    private static String formatMoney(BigDecimal value) {
        return scaleMoney(value).toPlainString();
    }
}
