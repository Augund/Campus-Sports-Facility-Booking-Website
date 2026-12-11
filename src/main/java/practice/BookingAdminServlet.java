package practice;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Set;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/bookings")
public final class BookingAdminServlet extends HttpServlet {
    private static final Set<String> STATUSES = Set.of("CONFIRMED", "CANCELLED", "COMPLETED");
    private final BookingAdminDao dao = new BookingAdminDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String filter = request.getParameter("status");
        if (filter == null || !STATUSES.contains(filter)) {
            filter = "";
        }
        try (Connection connection = CampusDatabase.openConnection()) {
            request.setAttribute("bookings", dao.findAll(connection, filter));
        } catch (SQLException e) {
            throw new ServletException("Failed to load bookings.", e);
        }
        HttpSession session = request.getSession();
        request.setAttribute("bookingNotice", session.getAttribute("bookingNotice"));
        session.removeAttribute("bookingNotice");
        request.setAttribute("statusFilter", filter);
        request.getRequestDispatcher("/WEB-INF/admin-bookings.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        int bookingId;
        try {
            bookingId = Integer.parseInt(request.getParameter("bookingId"));
        } catch (NumberFormatException e) {
            bookingId = 0;
        }
        String status = request.getParameter("newStatus");
        if (bookingId <= 0 || (!"CANCELLED".equals(status) && !"COMPLETED".equals(status))) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid booking status request.");
            return;
        }
        try (Connection connection = CampusDatabase.openConnection()) {
            request.getSession().setAttribute("bookingNotice", dao.changeStatus(connection, bookingId, status));
        } catch (SQLException e) {
            throw new ServletException("Failed to update the booking.", e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/bookings");
    }
}
