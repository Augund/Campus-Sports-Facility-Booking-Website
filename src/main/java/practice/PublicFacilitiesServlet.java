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
    // Keep the existing card template and its price formatting intact.
    public record Card(FacilityDao.PublicFacility facility, String imageFile) {
        public int id() { return facility.id(); }
        public String name() { return facility.name(); }
        public String category() { return facility.category(); }
        public String location() { return facility.location(); }
        public int capacity() { return facility.capacity(); }
        public java.time.LocalTime opening() { return facility.opening(); }
        public java.time.LocalTime closing() { return facility.closing(); }
        public String rateText() { return facility.rateText(); }
        public String status() { return facility.status(); }
        public String description() { return facility.description(); }
        public String rules() { return facility.rules(); }
    }

    private final FacilityDao dao = new FacilityDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        try (Connection connection = CampusDatabase.openConnection()) {
            FacilityImages images = new FacilityImages(getServletContext());
            var stored = images.load(connection);
            request.setAttribute("publicFacilities", dao.findPublic(connection).stream()
                .map(f -> new Card(f, images.resolve(stored.get(f.id()), f.imageFile())))
                .toList());
        } catch (SQLException e) {
            throw new ServletException("Failed to load campus facilities.", e);
        }
        request.getRequestDispatcher("/WEB-INF/public/facilities.jsp").forward(request, response);
    }
}
