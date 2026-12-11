package practice;

import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/facilities.jsp")
public final class PublicFacilitiesServlet extends HttpServlet {
    private final FacilityDao dao = new FacilityDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try (Connection connection = CampusDatabase.openConnection()) {
            request.setAttribute("publicFacilities", dao.findPublic(connection));
        } catch (SQLException e) {
            throw new ServletException("Failed to load campus facilities.", e);
        }
        request.getRequestDispatcher("/WEB-INF/public/facilities.jsp").forward(request, response);
    }
}
