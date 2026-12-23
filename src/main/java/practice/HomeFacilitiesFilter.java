package practice;

import java.io.IOException;
import java.sql.SQLException;
import java.util.LinkedHashMap;
import java.util.Map;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;

@WebFilter({"/Home", "/index.jsp", ""})
public final class HomeFacilitiesFilter implements Filter {
    private final FacilityDao dao = new FacilityDao();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        Map<String, FacilityDao.PublicFacility> facilities = new LinkedHashMap<>();
        try (var connection = CampusDatabase.openConnection()) {
            for (var facility : dao.findPublic(connection)) {
                facilities.putIfAbsent(facility.name(), facility);
            }
        } catch (SQLException e) {
            throw new ServletException("Unable to load featured facilities.", e);
        }
        request.setAttribute("homeFacilities", facilities);
        chain.doFilter(request, response);
    }
}
