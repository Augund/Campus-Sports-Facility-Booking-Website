package practice;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.List;
import java.util.Set;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/slots")
public final class SlotAdminServlet extends HttpServlet {
    private static final Set<String> SLOT_ACTIONS = Set.of("generate", "week", "add", "move", "delete", "block", "open");
    private static final Set<String> FACILITY_STATUSES = Set.of("ACTIVE", "MAINTENANCE", "INACTIVE");
    private final SlotDao dao = new SlotDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        LocalDate date = readDate(request);
        if (date == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid slot date.");
            return;
        }
        int requestedId = readId(request, "facilityId");
        try (Connection connection = CampusDatabase.openConnection()) {
            List<SlotDao.FacilityOption> facilities = dao.facilities(connection);
            SlotDao.FacilityOption selected = facilities.stream()
                .filter(facility -> facility.id() == requestedId).findFirst()
                .orElse(requestedId == 0 && !facilities.isEmpty() ? facilities.get(0) : null);
            if (requestedId != 0 && selected == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Facility not found.");
                return;
            }
            request.setAttribute("date", date.toString());
            request.setAttribute("isCurrentOrFuture", !date.isBefore(LocalDate.now(SlotDao.CAMPUS_ZONE)));
            request.setAttribute("facilityOptions", facilities);
            request.setAttribute("selected", selected);
            if (selected != null) {
                request.setAttribute("slots", dao.slots(connection, selected, date));
            }
        } catch (SQLException e) {
            throw new ServletException("Failed to load time slots.", e);
        }
        HttpSession session = request.getSession();
        request.setAttribute("slotNotice", session.getAttribute("slotNotice"));
        session.removeAttribute("slotNotice");
        request.getRequestDispatcher("/WEB-INF/admin-slots.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        int facilityId = readId(request, "facilityId");
        int slotId = readId(request, "slotId");
        LocalDate date = readDate(request);
        String action = request.getParameter("action");
        String status = request.getParameter("status");
        String startValue = request.getParameter("start");
        LocalTime start = startValue != null && startValue.matches("(?:[01][0-9]|2[0-2]):00")
            ? LocalTime.parse(startValue) : null;
        boolean changeStatus = "status".equals(action);
        if (facilityId == 0 || date == null || action == null
                || (changeStatus && (status == null || !FACILITY_STATUSES.contains(status)))
                || (!changeStatus && !SLOT_ACTIONS.contains(action))
                || (("add".equals(action) || "move".equals(action)) && start == null)
                || ("week".equals(action) && (date.isBefore(LocalDate.now(SlotDao.CAMPUS_ZONE))
                    || date.isAfter(LocalDate.of(9999, 12, 25))))
                || (Set.of("move", "delete", "block", "open").contains(action) && slotId == 0)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid time slot request.");
            return;
        }
        String message;
        try (Connection connection = CampusDatabase.openConnection()) {
            message = changeStatus ? dao.setFacilityStatus(connection, facilityId, status)
                : dao.changeDay(connection, facilityId, date, action, start, slotId);
        } catch (SQLException e) {
            throw new ServletException("Failed to update time slot management.", e);
        }
        request.getSession().setAttribute("slotNotice", message);
        response.sendRedirect(request.getContextPath() + "/admin/slots?facilityId=" + facilityId + "&date=" + date);
    }

    private LocalDate readDate(HttpServletRequest request) {
        String supplied = request.getParameter("date");
        try {
            LocalDate date = supplied == null ? LocalDate.now(SlotDao.CAMPUS_ZONE) : LocalDate.parse(supplied);
            return date.getYear() >= 1000 && date.getYear() <= 9999 ? date : null;
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private int readId(HttpServletRequest request, String name) {
        try {
            return Math.max(0, Integer.parseInt(request.getParameter(name)));
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
