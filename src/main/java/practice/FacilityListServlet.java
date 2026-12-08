package practice;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/facilities-preview")
public class FacilityListServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Facility> facilities;
        try (Connection connection = CampusDatabase.openConnection()) {
            facilities = new FacilityDao().findAll(connection);
        } catch (SQLException e) {
            throw new ServletException("Failed to load the facility list.", e);
        }

        HttpSession session = request.getSession();
        request.setAttribute("facilityNotice", session.getAttribute("facilityNotice"));
        session.removeAttribute("facilityNotice");
        request.setAttribute("facilities", facilities);
        request.getRequestDispatcher("/WEB-INF/facilities.jsp").forward(request, response);
    }
}
