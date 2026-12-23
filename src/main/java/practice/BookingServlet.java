package practice;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Enumeration;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet({"/booking", "/booking-confirm", "/my-bookings", "/cancel-booking"})
public final class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static final String FLASH_NOTICE = "bookingUserNotice";
    private static final String FLASH_ERROR = "bookingUserError";

    private final FacilityDao facilityDao = new FacilityDao();
    private final BookingDao bookingDao = new BookingDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        response.setHeader("Cache-Control", "no-store");
        AdminAccess.ensureToken(request);

        switch (request.getServletPath()) {
            case "/booking" -> showBookingPage(request, response);
            case "/booking-confirm" -> showConfirmation(request, response);
            case "/my-bookings" -> showMyBookings(request, response);
            case "/cancel-booking" -> {
                response.setHeader("Allow", "POST");
                response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                    "Use the cancel button on My Bookings.");
            }
            default -> response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setHeader("Cache-Control", "no-store");

        switch (request.getServletPath()) {
            case "/booking" -> createBooking(request, response);
            case "/cancel-booking" -> cancelBooking(request, response);
            default -> {
                response.setHeader("Allow", "GET");
                response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            }
        }
    }

    private void showBookingPage(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        HttpSession session = request.getSession();
        String notice = consumeFlash(session, FLASH_NOTICE);
        String error = consumeFlash(session, FLASH_ERROR);

        LocalDate today = LocalDate.now(SlotDao.CAMPUS_ZONE);
        LocalDate tomorrow = today.plusDays(1);
        request.setAttribute("today", today.toString());
        request.setAttribute("defaultDate", tomorrow.toString());
        request.setAttribute("maxEquipmentQty", BookingDao.MAX_EQUIPMENT_QTY);

        String facilityParam = field(request, "facilityId");
        String dateParam = field(request, "date");
        int facilityId = parsePositiveInt(facilityParam);

        try (Connection connection = CampusDatabase.openConnection()) {
            List<FacilityDao.PublicFacility> facilities = facilityDao.findPublic(connection);
            request.setAttribute("publicFacilities", facilities);

            if (!facilityParam.isEmpty()) {
                FacilityDao.PublicFacility selected = facilities.stream()
                    .filter(item -> item.id() == facilityId)
                    .findFirst()
                    .orElse(null);
                if (selected == null) {
                    if (error == null) {
                        error = "The selected facility was not found or is currently inactive.";
                    }
                } else {
                    LocalDate selectedDate = tomorrow;
                    if (!dateParam.isEmpty()) {
                        LocalDate parsed = parseDate(dateParam);
                        if (parsed == null) {
                            if (error == null) {
                                error = "Enter a valid booking date.";
                            }
                        } else {
                            selectedDate = parsed;
                        }
                    }

                    boolean pastDate = selectedDate.isBefore(today);
                    if (pastDate && error == null) {
                        error = "Past dates cannot be booked. Please choose today or a future date.";
                    }

                    request.setAttribute("selectedFacility", selected);
                    request.setAttribute("selectedDate", selectedDate.toString());
                    request.setAttribute("isPastDate", pastDate);
                    request.setAttribute("slots", bookingDao.findSlots(connection, selected, selectedDate));
                    request.setAttribute("equipments", bookingDao.findAvailableEquipment(connection, selected.id()));
                }
            }
        } catch (SQLException e) {
            throw new ServletException("Failed to load booking availability.", e);
        }

        request.setAttribute("bookingNotice", notice);
        request.setAttribute("bookingError", error);
        request.getRequestDispatcher("/WEB-INF/public/booking.jsp").forward(request, response);
    }

    private void createBooking(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        Integer userId = requireUserId(request, response);
        if (userId == null) {
            return;
        }
        if (!hasValidCsrf(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Reload the page and try again.");
            return;
        }

        int facilityId = parsePositiveInt(field(request, "facilityId"));
        String dateParam = field(request, "date");
        LocalDate bookingDate = parseDate(dateParam);
        String returnUrl = buildBookingUrl(request.getContextPath(), facilityId, bookingDate != null ? dateParam : "");

        if (facilityId <= 0) {
            redirectWithFlash(request, response, FLASH_ERROR,
                "Please select a valid sports facility.", returnUrl);
            return;
        }
        if (bookingDate == null) {
            redirectWithFlash(request, response, FLASH_ERROR,
                "Please select a valid booking date.", returnUrl);
            return;
        }
        if (bookingDate.isBefore(LocalDate.now(SlotDao.CAMPUS_ZONE))) {
            redirectWithFlash(request, response, FLASH_ERROR,
                "Past dates cannot be booked.", returnUrl);
            return;
        }

        String[] rawSlots = request.getParameterValues("slotIds");
        if (rawSlots == null || rawSlots.length == 0) {
            redirectWithFlash(request, response, FLASH_ERROR,
                "Please select at least one available time slot.", returnUrl);
            return;
        }
        TreeSet<Integer> sortedSlotIds = new TreeSet<>();
        for (String raw : rawSlots) {
            int slotId = parsePositiveInt(raw == null ? "" : raw.strip());
            if (slotId <= 0) {
                redirectWithFlash(request, response, FLASH_ERROR,
                    "Invalid time slot selection.", returnUrl);
                return;
            }
            sortedSlotIds.add(slotId);
        }

        Map<Integer, Integer> requestedEquipment = new TreeMap<>();
        Enumeration<String> paramNames = request.getParameterNames();
        while (paramNames.hasMoreElements()) {
            String name = paramNames.nextElement();
            if (!name.startsWith("equipQty_")) {
                continue;
            }
            String rawQty = field(request, name);
            if (rawQty.isEmpty()) {
                continue;
            }
            int equipmentId = parsePositiveInt(name.substring("equipQty_".length()));
            int qty;
            try {
                qty = Integer.parseInt(rawQty);
            } catch (NumberFormatException e) {
                redirectWithFlash(request, response, FLASH_ERROR,
                    "Invalid equipment quantity.", returnUrl);
                return;
            }
            if (equipmentId <= 0 || qty < 0 || qty > BookingDao.MAX_EQUIPMENT_QTY) {
                redirectWithFlash(request, response, FLASH_ERROR,
                    "Equipment quantity must be between 0 and " + BookingDao.MAX_EQUIPMENT_QTY + ".", returnUrl);
                return;
            }
            if (qty > 0) {
                requestedEquipment.put(equipmentId, qty);
            }
        }

        BookingDao.CreateResult result;
        try (Connection connection = CampusDatabase.openConnection()) {
            result = bookingDao.createBooking(connection, userId, facilityId, bookingDate,
                sortedSlotIds, requestedEquipment);
        } catch (SQLException e) {
            throw new ServletException("Failed to create booking.", e);
        }

        if (!result.success()) {
            redirectWithFlash(request, response, FLASH_ERROR, result.error(), returnUrl);
            return;
        }

        String encodedRef = URLEncoder.encode(result.reference(), StandardCharsets.UTF_8);
        response.sendRedirect(request.getContextPath() + "/booking-confirm?ref=" + encodedRef);
    }

    private void showConfirmation(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        Integer userId = requireUserId(request, response);
        if (userId == null) {
            return;
        }

        String ref = field(request, "ref");
        if (ref.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/my-bookings");
            return;
        }

        BookingDao.BookingView booking;
        try (Connection connection = CampusDatabase.openConnection()) {
            booking = bookingDao.findByReferenceForUser(connection, userId, ref);
        } catch (SQLException e) {
            throw new ServletException("Failed to load booking confirmation.", e);
        }

        if (booking == null) {
            redirectWithFlash(request, response, FLASH_ERROR,
                "Booking confirmation was not found.", request.getContextPath() + "/my-bookings");
            return;
        }

        request.setAttribute("booking", booking);
        request.getRequestDispatcher("/WEB-INF/public/booking-confirm.jsp").forward(request, response);
    }

    private void showMyBookings(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        Integer userId = requireUserId(request, response);
        if (userId == null) {
            return;
        }

        HttpSession session = request.getSession();
        request.setAttribute("bookingNotice", consumeFlash(session, FLASH_NOTICE));
        request.setAttribute("bookingError", consumeFlash(session, FLASH_ERROR));

        try (Connection connection = CampusDatabase.openConnection()) {
            request.setAttribute("bookings", bookingDao.findByUser(connection, userId));
        } catch (SQLException e) {
            throw new ServletException("Failed to load your bookings.", e);
        }
        request.getRequestDispatcher("/WEB-INF/public/my-bookings.jsp").forward(request, response);
    }

    private void cancelBooking(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        Integer userId = requireUserId(request, response);
        if (userId == null) {
            return;
        }
        if (!hasValidCsrf(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Reload the page and try again.");
            return;
        }

        String myBookingsUrl = request.getContextPath() + "/my-bookings";
        int bookingId = parsePositiveInt(field(request, "bookingId"));
        if (bookingId <= 0) {
            redirectWithFlash(request, response, FLASH_ERROR, "Invalid booking ID.", myBookingsUrl);
            return;
        }

        BookingDao.CancelResult result;
        try (Connection connection = CampusDatabase.openConnection()) {
            result = bookingDao.cancelBooking(connection, userId, bookingId);
        } catch (SQLException e) {
            throw new ServletException("Failed to cancel booking.", e);
        }

        redirectWithFlash(request, response, result.success() ? FLASH_NOTICE : FLASH_ERROR,
            result.message(), myBookingsUrl);
    }

    private Integer requireUserId(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        Object value = session == null ? null : session.getAttribute("userId");
        if (value instanceof Integer id && id > 0) {
            return id;
        }
        if (value instanceof Number number && number.intValue() > 0) {
            return number.intValue();
        }
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return null;
    }

    private boolean hasValidCsrf(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        Object expected = session == null ? null : session.getAttribute(AdminAccess.TOKEN);
        return expected != null && expected.equals(request.getParameter("csrfToken"));
    }

    private String consumeFlash(HttpSession session, String key) {
        Object value = session.getAttribute(key);
        session.removeAttribute(key);
        return value instanceof String text ? text : null;
    }

    private void redirectWithFlash(HttpServletRequest request, HttpServletResponse response,
                                   String key, String message, String targetUrl) throws IOException {
        request.getSession().setAttribute(key, message);
        response.sendRedirect(targetUrl);
    }

    private String buildBookingUrl(String contextPath, int facilityId, String date) {
        if (facilityId <= 0) {
            return contextPath + "/booking";
        }
        String url = contextPath + "/booking?facilityId=" + facilityId;
        if (!date.isEmpty()) {
            url += "&date=" + URLEncoder.encode(date, StandardCharsets.UTF_8);
        }
        return url;
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }

    private int parsePositiveInt(String value) {
        try {
            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : 0;
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private LocalDate parseDate(String value) {
        if (value.isEmpty()) {
            return null;
        }
        try {
            LocalDate date = LocalDate.parse(value);
            return date.getYear() >= 1000 && date.getYear() <= 9999 ? date : null;
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}
