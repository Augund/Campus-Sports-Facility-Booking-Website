package com.playon.controller;

import com.playon.model.Booking;
import com.playon.model.Equipment;
import com.playon.model.Facility;
import com.playon.model.TimeSlot;
import com.playon.util.DBUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@WebServlet("/booking")
public class BookingServlet extends HttpServlet {

    // Set to false once login is integrated to enforce redirect to login.jsp
    private static final boolean DEMO_MODE_ALLOW_GUEST = true;
    private static final int DEMO_USER_ID = 2; // user_id of Demo Student in seed.sql

    private Integer resolveUserId(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession();
        Object uidObj = session.getAttribute("userId");
        if (uidObj != null) {
            return Integer.parseInt(uidObj.toString());
        }
        if (DEMO_MODE_ALLOW_GUEST) {
            return DEMO_USER_ID;
        }
        resp.sendRedirect("login.jsp?error=Please+login+first");
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = resolveUserId(req, resp);
        if (userId == null) return;

        String action = req.getParameter("action");
        try (Connection conn = DBUtil.getConnection()) {
            if ("mybookings".equals(action)) {
                loadMyBookings(conn, userId, req);
                req.getRequestDispatcher("myBooking.jsp").forward(req, resp);
                return;
            }
            loadBookingPage(conn, req);
            req.getRequestDispatcher("booking.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException("Database error: " + e.getMessage(), e);
        }
    }

    private void loadBookingPage(Connection conn, HttpServletRequest req) throws SQLException {
        List<Facility> facilities = new ArrayList<>();
        Map<Integer, Facility> facilityMap = new HashMap<>();

        String facSql = "SELECT f.*, c.category_name FROM facilities f " +
                        "JOIN categories c ON f.category_id = c.category_id " +
                        "ORDER BY f.facility_id";
        try (PreparedStatement ps = conn.prepareStatement(facSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Facility f = mapFacility(rs);
                facilities.add(f);
                facilityMap.put(f.getFacilityId(), f);
            }
        }
        req.setAttribute("facilities", facilities);

        String facIdParam = req.getParameter("facilityId");
        String dateParam = req.getParameter("date");

        // Default to tomorrow when arriving from facilities page (matches 7-day seeded slots in seed.sql)
        if ((dateParam == null || dateParam.trim().isEmpty()) && facIdParam != null && !facIdParam.trim().isEmpty()) {
            dateParam = LocalDate.now().plusDays(1).toString();
        }

        if (facIdParam != null && !facIdParam.trim().isEmpty() && dateParam != null && !dateParam.trim().isEmpty()) {
            int facId = Integer.parseInt(facIdParam);
            Facility selected = facilityMap.get(facId);
            if (selected != null) {
                LocalDate selectedLocalDate = LocalDate.parse(dateParam);
                LocalDate today = LocalDate.now();
                LocalTime nowTime = LocalTime.now();

                // Load generated time slots for the selected facility and date
                List<TimeSlot> slots = new ArrayList<>();
                String slotSql = "SELECT * FROM time_slots WHERE facility_id = ? AND slot_date = ? ORDER BY start_time";
                try (PreparedStatement ps = conn.prepareStatement(slotSql)) {
                    ps.setInt(1, facId);
                    ps.setDate(2, java.sql.Date.valueOf(selectedLocalDate));
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            TimeSlot ts = new TimeSlot();
                            ts.setSlotId(rs.getInt("slot_id"));
                            ts.setFacilityId(rs.getInt("facility_id"));
                            ts.setSlotDate(rs.getDate("slot_date"));
                            ts.setStartTime(rs.getTime("start_time"));
                            ts.setEndTime(rs.getTime("end_time"));
                            ts.setStatus(rs.getString("status"));
                            int resId = rs.getInt("reserved_booking_id");
                            ts.setReservedBookingId(rs.wasNull() ? null : resId);

                            // Determine slot availability state
                            boolean outsideHours = ts.getStartTime().before(selected.getOpeningTime())
                                                || ts.getEndTime().after(selected.getClosingTime());
                            boolean isPast = selectedLocalDate.isBefore(today)
                                          || (selectedLocalDate.isEqual(today) && !ts.getStartTime().toLocalTime().isAfter(nowTime));

                            if (ts.getReservedBookingId() != null) {
                                ts.setDisplayState("BOOKED");
                            } else if (!"OPEN".equalsIgnoreCase(ts.getStatus())) {
                                ts.setDisplayState("BLOCKED");
                            } else if (outsideHours) {
                                ts.setDisplayState("OUTSIDE_HOURS");
                            } else if (isPast) {
                                ts.setDisplayState("PAST");
                            } else {
                                ts.setDisplayState("AVAILABLE");
                            }
                            slots.add(ts);
                        }
                    }
                }

                // Load available rental equipment for the selected facility
                List<Equipment> equipments = new ArrayList<>();
                String eqSql = "SELECT * FROM equipment WHERE facility_id = ? AND status = 'AVAILABLE' ORDER BY equipment_id";
                try (PreparedStatement ps = conn.prepareStatement(eqSql)) {
                    ps.setInt(1, facId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            Equipment eq = new Equipment();
                            eq.setEquipmentId(rs.getInt("equipment_id"));
                            eq.setFacilityId(rs.getInt("facility_id"));
                            eq.setEquipmentName(rs.getString("equipment_name"));
                            eq.setRentalPrice(rs.getBigDecimal("rental_price"));
                            eq.setDescription(rs.getString("description"));
                            eq.setStatus(rs.getString("status"));
                            equipments.add(eq);
                        }
                    }
                }

                req.setAttribute("selectedFacility", selected);
                req.setAttribute("selectedDate", dateParam);
                req.setAttribute("slots", slots);
                req.setAttribute("equipments", equipments);
            }
        }
    }

    private void loadMyBookings(Connection conn, int userId, HttpServletRequest req) throws SQLException {
        List<Booking> bookings = new ArrayList<>();
        LocalDate today = LocalDate.now();
        LocalTime nowTime = LocalTime.now();

        String sql = "SELECT b.*, f.facility_name, f.location " +
                     "FROM bookings b JOIN facilities f ON b.facility_id = f.facility_id " +
                     "WHERE b.user_id = ? ORDER BY b.booking_date DESC, b.booking_id DESC";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Booking b = new Booking();
                    int bookingId = rs.getInt("booking_id");
                    LocalDate bDate = rs.getDate("booking_date").toLocalDate();
                    b.setBookingId(bookingId);
                    b.setBookingReference(rs.getString("booking_reference"));
                    b.setFacilityId(rs.getInt("facility_id"));
                    b.setFacilityName(rs.getString("facility_name"));
                    b.setLocation(rs.getString("location"));
                    b.setBookingDate(bDate.toString());
                    b.setFacilityFee(rs.getBigDecimal("facility_fee"));
                    b.setEquipmentFee(rs.getBigDecimal("equipment_fee"));
                    b.setTotalFee(rs.getBigDecimal("total_fee"));
                    b.setStatus(rs.getString("status"));

                    // Load historical slots linked to this booking (retained even if cancelled)
                    LocalTime earliestStart = null;
                    String slotSql = "SELECT ts.start_time, ts.end_time FROM booking_slots bs " +
                                     "JOIN time_slots ts ON bs.slot_id = ts.slot_id " +
                                     "WHERE bs.booking_id = ? ORDER BY ts.start_time";
                    try (PreparedStatement psSlot = conn.prepareStatement(slotSql)) {
                        psSlot.setInt(1, bookingId);
                        try (ResultSet rsSlot = psSlot.executeQuery()) {
                            while (rsSlot.next()) {
                                Time st = rsSlot.getTime("start_time");
                                Time et = rsSlot.getTime("end_time");
                                if (earliestStart == null) earliestStart = st.toLocalTime();
                                b.getSlotLabels().add(st.toString().substring(0, 5) + " - " + et.toString().substring(0, 5));
                            }
                        }
                    }

                    // Load equipment items rented with this booking
                    String eqSql = "SELECT e.equipment_name, be.quantity, be.unit_price FROM booking_equipment be " +
                                   "JOIN equipment e ON be.equipment_id = e.equipment_id " +
                                   "WHERE be.booking_id = ? ORDER BY e.equipment_id";
                    try (PreparedStatement psEq = conn.prepareStatement(eqSql)) {
                        psEq.setInt(1, bookingId);
                        try (ResultSet rsEq = psEq.executeQuery()) {
                            while (rsEq.next()) {
                                b.getEquipmentItems().add(
                                    rsEq.getString("equipment_name") + " x" + rsEq.getInt("quantity")
                                );
                            }
                        }
                    }

                    // Only upcoming CONFIRMED bookings can be cancelled
                    boolean isUpcoming = bDate.isAfter(today)
                                      || (bDate.isEqual(today) && earliestStart != null && earliestStart.isAfter(nowTime));
                    b.setCancellable("CONFIRMED".equalsIgnoreCase(b.getStatus()) && isUpcoming);
                    bookings.add(b);
                }
            }
        }
        req.setAttribute("bookings", bookings);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Integer userId = resolveUserId(req, resp);
        if (userId == null) return;

        String action = req.getParameter("action");
        if ("cancel".equals(action)) {
            handleCancelBooking(userId, req, resp);
            return;
        }
        handleCreateBooking(userId, req, resp);
    }

    private void handleCancelBooking(int userId, HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int bookingId = Integer.parseInt(req.getParameter("bookingId"));
        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Lock booking row and verify ownership and status
                LocalDate bookingDate = null;
                String status = null;
                String lockSql = "SELECT booking_date, status FROM bookings WHERE booking_id = ? AND user_id = ? FOR UPDATE";
                try (PreparedStatement ps = conn.prepareStatement(lockSql)) {
                    ps.setInt(1, bookingId);
                    ps.setInt(2, userId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            bookingDate = rs.getDate("booking_date").toLocalDate();
                            status = rs.getString("status");
                        }
                    }
                }

                if (bookingDate == null || !"CONFIRMED".equalsIgnoreCase(status)) {
                    conn.rollback();
                    resp.sendRedirect("booking?action=mybookings&msg=cancel_failed");
                    return;
                }

                // Verify the booking has not started yet
                LocalTime earliestStart = null;
                String minSlotSql = "SELECT MIN(ts.start_time) AS first_start FROM booking_slots bs " +
                                    "JOIN time_slots ts ON bs.slot_id = ts.slot_id WHERE bs.booking_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(minSlotSql)) {
                    ps.setInt(1, bookingId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getTime("first_start") != null) {
                            earliestStart = rs.getTime("first_start").toLocalTime();
                        }
                    }
                }

                LocalDate today = LocalDate.now();
                boolean isUpcoming = bookingDate.isAfter(today)
                                  || (bookingDate.isEqual(today) && earliestStart != null && earliestStart.isAfter(LocalTime.now()));
                if (!isUpcoming) {
                    conn.rollback();
                    resp.sendRedirect("booking?action=mybookings&msg=cancel_failed");
                    return;
                }

                // 1. Release active slot reservation (retain booking_slots history)
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE time_slots SET reserved_booking_id = NULL WHERE reserved_booking_id = ?")) {
                    ps.setInt(1, bookingId);
                    ps.executeUpdate();
                }

                // 2. Mark booking as CANCELLED and set cancelled_at (satisfies DB CHECK constraint)
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE bookings SET status = 'CANCELLED', cancelled_at = NOW() WHERE booking_id = ?")) {
                    ps.setInt(1, bookingId);
                    ps.executeUpdate();
                }

                conn.commit();
                resp.sendRedirect("booking?action=mybookings&msg=cancelled");
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            }
        } catch (Exception e) {
            throw new ServletException("Error cancelling booking: " + e.getMessage(), e);
        }
    }

    private void handleCreateBooking(int userId, HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String facIdStr = req.getParameter("facilityId");
        String dateStr = req.getParameter("date");
        String[] slotIdParams = req.getParameterValues("slotIds");

        if (facIdStr == null || dateStr == null || slotIdParams == null || slotIdParams.length == 0) {
            req.setAttribute("error", "Please select a facility, date, and at least one available time slot.");
            doGet(req, resp);
            return;
        }

        LocalDate bookingDate;
        try {
            bookingDate = LocalDate.parse(dateStr);
        } catch (Exception ex) {
            req.setAttribute("error", "Invalid booking date format.");
            doGet(req, resp);
            return;
        }

        LocalDate today = LocalDate.now();
        if (bookingDate.isBefore(today)) {
            req.setAttribute("error", "Invalid booking: Past dates cannot be booked.");
            doGet(req, resp);
            return;
        }

        int facId = Integer.parseInt(facIdStr);

        // Deduplicate and sort slot IDs to prevent deadlocks under concurrent transactions
        TreeSet<Integer> sortedSlotIds = new TreeSet<>();
        for (String s : slotIdParams) {
            sortedSlotIds.add(Integer.parseInt(s));
        }

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // 1. Verify facility status is ACTIVE
                Facility facility = null;
                String facSql = "SELECT f.*, c.category_name FROM facilities f " +
                                "JOIN categories c ON f.category_id = c.category_id WHERE f.facility_id = ?";
                try (PreparedStatement ps = conn.prepareStatement(facSql)) {
                    ps.setInt(1, facId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) facility = mapFacility(rs);
                    }
                }
                if (facility == null || !"ACTIVE".equalsIgnoreCase(facility.getStatus())) {
                    conn.rollback();
                    req.setAttribute("error", "This facility is currently unavailable (" +
                            (facility == null ? "Not Found" : facility.getStatus()) + ").");
                    doGet(req, resp);
                    return;
                }

                // 2. Lock selected time_slots rows with FOR UPDATE to prevent double booking
                String placeholders = String.join(",", Collections.nCopies(sortedSlotIds.size(), "?"));
                String lockSlotsSql = "SELECT * FROM time_slots WHERE slot_id IN (" + placeholders + ") ORDER BY slot_id FOR UPDATE";
                List<TimeSlot> lockedSlots = new ArrayList<>();
                try (PreparedStatement ps = conn.prepareStatement(lockSlotsSql)) {
                    int idx = 1;
                    for (Integer sid : sortedSlotIds) {
                        ps.setInt(idx++, sid);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            TimeSlot ts = new TimeSlot();
                            ts.setSlotId(rs.getInt("slot_id"));
                            ts.setFacilityId(rs.getInt("facility_id"));
                            ts.setSlotDate(rs.getDate("slot_date"));
                            ts.setStartTime(rs.getTime("start_time"));
                            ts.setEndTime(rs.getTime("end_time"));
                            ts.setStatus(rs.getString("status"));
                            int resId = rs.getInt("reserved_booking_id");
                            ts.setReservedBookingId(rs.wasNull() ? null : resId);
                            lockedSlots.add(ts);
                        }
                    }
                }

                if (lockedSlots.size() != sortedSlotIds.size()) {
                    conn.rollback();
                    req.setAttribute("error", "One or more selected time slots do not exist.");
                    doGet(req, resp);
                    return;
                }

                LocalTime nowTime = LocalTime.now();
                List<String> confirmedSlotLabels = new ArrayList<>();
                for (TimeSlot ts : lockedSlots) {
                    if (ts.getFacilityId() != facId || !ts.getSlotDate().toLocalDate().isEqual(bookingDate)) {
                        conn.rollback();
                        req.setAttribute("error", "Selected slot does not match the chosen facility or date.");
                        doGet(req, resp);
                        return;
                    }
                    if (ts.getStartTime().before(facility.getOpeningTime()) || ts.getEndTime().after(facility.getClosingTime())) {
                        conn.rollback();
                        req.setAttribute("error", "Invalid booking: Slot " + ts.getSlotLabel() + " is outside operating hours.");
                        doGet(req, resp);
                        return;
                    }
                    if (bookingDate.isEqual(today) && !ts.getStartTime().toLocalTime().isAfter(nowTime)) {
                        conn.rollback();
                        req.setAttribute("error", "Invalid booking: Slot " + ts.getSlotLabel() + " has already started or passed.");
                        doGet(req, resp);
                        return;
                    }
                    if (!"OPEN".equalsIgnoreCase(ts.getStatus()) || ts.getReservedBookingId() != null) {
                        conn.rollback();
                        req.setAttribute("error", "Double booking prevented: Slot " + ts.getSlotLabel() + " is no longer available.");
                        doGet(req, resp);
                        return;
                    }
                    confirmedSlotLabels.add(ts.getSlotLabel());
                }

                // 3. Validate and calculate equipment rental fee (charged per order)
                Map<Equipment, Integer> chosenEquipments = new LinkedHashMap<>();
                BigDecimal equipmentFee = BigDecimal.ZERO;
                String eqSql = "SELECT * FROM equipment WHERE facility_id = ? AND status = 'AVAILABLE' ORDER BY equipment_id";
                try (PreparedStatement ps = conn.prepareStatement(eqSql)) {
                    ps.setInt(1, facId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            int eqId = rs.getInt("equipment_id");
                            String qtyParam = req.getParameter("equipQty_" + eqId);
                            if (qtyParam != null && !qtyParam.trim().isEmpty()) {
                                int qty = Integer.parseInt(qtyParam.trim());
                                if (qty < 0 || qty > 10) {
                                    conn.rollback();
                                    req.setAttribute("error", "Invalid equipment quantity (must be between 0 and 10).");
                                    doGet(req, resp);
                                    return;
                                }
                                if (qty > 0) {
                                    Equipment eq = new Equipment();
                                    eq.setEquipmentId(eqId);
                                    eq.setEquipmentName(rs.getString("equipment_name"));
                                    eq.setRentalPrice(rs.getBigDecimal("rental_price"));
                                    chosenEquipments.put(eq, qty);
                                    equipmentFee = equipmentFee.add(eq.getRentalPrice().multiply(BigDecimal.valueOf(qty)));
                                }
                            }
                        }
                    }
                }

                // 4. Calculate facility fee and total fee (satisfies total_fee = facility_fee + equipment_fee)
                BigDecimal slotPrice = facility.getHourlyRate();
                BigDecimal facilityFee = slotPrice.multiply(BigDecimal.valueOf(lockedSlots.size()));
                BigDecimal totalFee = facilityFee.add(equipmentFee);

                String dateTag = LocalDate.now().format(DateTimeFormatter.BASIC_ISO_DATE);
                String randTag = UUID.randomUUID().toString().substring(0, 6).toUpperCase();
                String bookingRef = "BK-" + dateTag + "-" + randTag;

                // 5. Insert main booking record
                int bookingId;
                String insertBookingSql =
                    "INSERT INTO bookings (booking_reference, user_id, facility_id, booking_date, facility_fee, equipment_fee, total_fee, status, cancelled_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, 'CONFIRMED', NULL)";
                try (PreparedStatement ps = conn.prepareStatement(insertBookingSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, bookingRef);
                    ps.setInt(2, userId);
                    ps.setInt(3, facId);
                    ps.setDate(4, java.sql.Date.valueOf(bookingDate));
                    ps.setBigDecimal(5, facilityFee);
                    ps.setBigDecimal(6, equipmentFee);
                    ps.setBigDecimal(7, totalFee);
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        keys.next();
                        bookingId = keys.getInt(1);
                    }
                }

                // 6. Insert booking_slots details and reserve time_slots
                String insertSlotSql = "INSERT INTO booking_slots (booking_id, slot_id, slot_price) VALUES (?, ?, ?)";
                String reserveSlotSql = "UPDATE time_slots SET reserved_booking_id = ? WHERE slot_id = ? AND status = 'OPEN' AND reserved_booking_id IS NULL";
                try (PreparedStatement psIns = conn.prepareStatement(insertSlotSql);
                     PreparedStatement psUpd = conn.prepareStatement(reserveSlotSql)) {
                    for (TimeSlot ts : lockedSlots) {
                        psIns.setInt(1, bookingId);
                        psIns.setInt(2, ts.getSlotId());
                        psIns.setBigDecimal(3, slotPrice);
                        psIns.executeUpdate();

                        psUpd.setInt(1, bookingId);
                        psUpd.setInt(2, ts.getSlotId());
                        if (psUpd.executeUpdate() != 1) {
                            conn.rollback();
                            req.setAttribute("error", "Double booking prevented: A selected slot was just taken.");
                            doGet(req, resp);
                            return;
                        }
                    }
                }

                // 7. Insert booking_equipment details
                List<String> confirmedEquipSummary = new ArrayList<>();
                if (!chosenEquipments.isEmpty()) {
                    String insertEqSql = "INSERT INTO booking_equipment (booking_id, equipment_id, quantity, unit_price) VALUES (?, ?, ?, ?)";
                    try (PreparedStatement psEq = conn.prepareStatement(insertEqSql)) {
                        for (Map.Entry<Equipment, Integer> entry : chosenEquipments.entrySet()) {
                            Equipment eq = entry.getKey();
                            int qty = entry.getValue();
                            psEq.setInt(1, bookingId);
                            psEq.setInt(2, eq.getEquipmentId());
                            psEq.setInt(3, qty);
                            psEq.setBigDecimal(4, eq.getRentalPrice());
                            psEq.executeUpdate();
                            confirmedEquipSummary.add(eq.getEquipmentName() + " x" + qty + " (RM " +
                                eq.getRentalPrice().multiply(BigDecimal.valueOf(qty)).setScale(2) + ")");
                        }
                    }
                }

                conn.commit();

                // Forward to confirmation page
                req.setAttribute("bookingRef", bookingRef);
                req.setAttribute("facility", facility);
                req.setAttribute("bookingDate", dateStr);
                req.setAttribute("bookedSlots", confirmedSlotLabels);
                req.setAttribute("equipmentSummary", confirmedEquipSummary);
                req.setAttribute("facilityFee", facilityFee);
                req.setAttribute("equipmentFee", equipmentFee);
                req.setAttribute("totalFee", totalFee);
                req.getRequestDispatcher("bookingConfirm.jsp").forward(req, resp);
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            }
        } catch (Exception e) {
            throw new ServletException("Error processing booking: " + e.getMessage(), e);
        }
    }

    private Facility mapFacility(ResultSet rs) throws SQLException {
        Facility f = new Facility();
        f.setFacilityId(rs.getInt("facility_id"));
        f.setCategoryName(rs.getString("category_name"));
        f.setFacilityName(rs.getString("facility_name"));
        f.setLocation(rs.getString("location"));
        f.setCapacity(rs.getInt("capacity"));
        f.setDescription(rs.getString("description"));
        f.setRules(rs.getString("rules"));
        f.setOpeningTime(rs.getTime("opening_time"));
        f.setClosingTime(rs.getTime("closing_time"));
        f.setHourlyRate(rs.getBigDecimal("hourly_rate"));
        f.setImageUrl(rs.getString("image_url"));
        f.setStatus(rs.getString("status"));
        return f;
    }
}
