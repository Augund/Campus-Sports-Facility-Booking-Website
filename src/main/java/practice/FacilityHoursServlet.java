package practice;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalTime;
import java.util.regex.Pattern;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/facilities-preview/hours")
public class FacilityHoursServlet extends HttpServlet {
    private static final Pattern WHOLE_HOUR = Pattern.compile("(?:[01][0-9]|2[0-3]):00");
    private final FacilityHoursDao hoursDao = new FacilityHoursDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        int facilityId = readFacilityId(request);
        if (facilityId == 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid facility ID.");
            return;
        }
        showForm(request, response, facilityId, null, null, null, HttpServletResponse.SC_OK);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        HttpSession session = request.getSession();
        int facilityId = readFacilityId(request);
        if (facilityId == 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid facility ID.");
            return;
        }
        String opening = request.getParameter("openingTime");
        String closing = request.getParameter("closingTime");
        if (!isWholeHour(opening) || !isWholeHour(closing) || opening.compareTo(closing) >= 0) {
            showForm(request, response, facilityId, opening, closing,
                "Select whole hours and set the closing time after the opening time.",
                HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        FacilityHoursDao.UpdateResult result;
        try (Connection connection = CampusDatabase.openConnection()) {
            result = hoursDao.update(connection, facilityId, LocalTime.parse(opening), LocalTime.parse(closing));
        } catch (SQLException e) {
            throw new ServletException("Failed to save the operating hours.", e);
        }

        switch (result) {
            case FACILITY_NOT_FOUND ->
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Facility not found.");
            case CONFLICTING_BOOKING ->
                showForm(request, response, facilityId, opening, closing,
                    "The proposed hours conflict with a confirmed booking. Choose hours that include it.",
                    HttpServletResponse.SC_CONFLICT);
            case SAVED -> {
                session.setAttribute("facilityNotice", "Operating hours updated.");
                response.sendRedirect(request.getContextPath() + "/facilities-preview");
            }
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, int facilityId,
                          String opening, String closing, String error, int status)
            throws IOException, ServletException {
        FacilityHoursDao.Hours current;
        try (Connection connection = CampusDatabase.openConnection()) {
            current = hoursDao.find(connection, facilityId);
        } catch (SQLException e) {
            throw new ServletException("Failed to load the operating hours.", e);
        }
        if (current == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Facility not found.");
            return;
        }
        request.setAttribute("facilityId", current.facilityId());
        request.setAttribute("facilityName", current.facilityName());
        request.setAttribute("currentOpening", current.openingTime().toString());
        request.setAttribute("currentClosing", current.closingTime().toString());
        request.setAttribute("openingSelection", opening == null ? current.openingTime().toString() : opening);
        request.setAttribute("closingSelection", closing == null ? current.closingTime().toString() : closing);
        request.setAttribute("hoursError", error);
        response.setStatus(status);
        request.getRequestDispatcher("/WEB-INF/facility-hours.jsp").forward(request, response);
    }

    private int readFacilityId(HttpServletRequest request) {
        try {
            return Math.max(0, Integer.parseInt(request.getParameter("id")));
        } catch (NumberFormatException e) {
            return 0;
        }
    }

    private boolean isWholeHour(String value) {
        return value != null && WHOLE_HOUR.matcher(value).matches();
    }
}
