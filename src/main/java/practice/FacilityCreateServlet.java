package practice;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet({
    "/facilities-preview/add",
    "/facilities-preview/edit",
    "/facilities-preview/deactivate",
    "/facilities-preview/delete"
})
public class FacilityCreateServlet extends HttpServlet {
    private static final String DEACTIVATE_PATH = "/facilities-preview/deactivate";
    private static final String DELETE_PATH = "/facilities-preview/delete";
    private final FacilityDao facilityDao = new FacilityDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String path = request.getServletPath();
        if (DEACTIVATE_PATH.equals(path) || DELETE_PATH.equals(path)) {
            response.setHeader("Allow", "POST");
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                "Use the action buttons on the facility list.");
            return;
        }
        int facilityId = getFacilityId(request);
        if (facilityId < 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid facility ID.");
            return;
        }
        showForm(request, response, facilityId, null);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        int facilityId = getFacilityId(request);
        if (facilityId < 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid facility ID.");
            return;
        }
        String path = request.getServletPath();
        if (DELETE_PATH.equals(path)) {
            session.setAttribute("facilityNotice", deleteFacility(facilityId));
            response.sendRedirect(request.getContextPath() + "/facilities-preview");
            return;
        }
        if (DEACTIVATE_PATH.equals(path)) {
            try (Connection connection = CampusDatabase.openConnection()) {
                facilityDao.deactivate(connection, facilityId);
            } catch (SQLException e) {
                throw new ServletException("Failed to deactivate the facility.", e);
            }
            response.sendRedirect(request.getContextPath() + "/facilities-preview");
            return;
        }
        String name = field(request, "name");
        String location = field(request, "location");
        String description = field(request, "description");
        String rules = field(request, "rules");

        if (name.isEmpty() || name.length() > 100 || location.isEmpty() || location.length() > 200
                || description.isEmpty() || description.length() > 2000
                || rules.isEmpty() || rules.length() > 2000) {
            showForm(request, response, facilityId,
                "Enter a name, location, description, and rules within the stated limits.");
            return;
        }

        int categoryId;
        int capacity;
        BigDecimal hourlyRate;
        try {
            categoryId = Integer.parseInt(field(request, "categoryId"));
            capacity = Integer.parseInt(field(request, "capacity"));
            hourlyRate = new BigDecimal(field(request, "hourlyRate"));
        } catch (NumberFormatException e) {
            showForm(request, response, facilityId, "Check the category, capacity, and hourly rate.");
            return;
        }

        if (categoryId <= 0 || capacity <= 0 || hourlyRate.signum() < 0 || hourlyRate.scale() > 2
                || hourlyRate.compareTo(new BigDecimal("99999999.99")) > 0) {
            showForm(request, response, facilityId,
                "Select a category, enter a positive capacity, and use a valid hourly rate.");
            return;
        }

        LocalTime openingTime = null;
        LocalTime closingTime = null;
        if (facilityId == 0) {
            try {
                openingTime = LocalTime.parse(field(request, "openingTime"));
                closingTime = LocalTime.parse(field(request, "closingTime"));
            } catch (DateTimeParseException e) {
                showForm(request, response, facilityId, "Enter a valid opening time and closing time.");
                return;
            }
            if (!closingTime.isAfter(openingTime)
                    || openingTime.toSecondOfDay() % 3600 != 0 || openingTime.getNano() != 0
                    || closingTime.toSecondOfDay() % 3600 != 0 || closingTime.getNano() != 0) {
                showForm(request, response, facilityId,
                    "Use whole hours and set the closing time after the opening time.");
                return;
            }
        }

        FacilityImages images = new FacilityImages(getServletContext());
        String image = field(request, "imageUrl");
        if (!image.isEmpty() && !images.choices().containsKey(image)) {
            showForm(request, response, facilityId, "Choose an image from the facility library.");
            return;
        }
        boolean saved;
        try (Connection connection = CampusDatabase.openConnection()) {
            connection.setAutoCommit(false);
            try {
                if (image.isEmpty() && facilityId > 0) {
                    image = images.forEdit(connection, facilityId, name);
                }
                if (facilityId > 0) {
                    saved = facilityDao.update(connection, facilityId, categoryId, name, location,
                        capacity, description, rules, hourlyRate);
                } else {
                    saved = facilityDao.insert(connection, categoryId, name, location, capacity,
                        description, rules, openingTime, closingTime, hourlyRate);
                }
                if (saved) {
                    images.save(connection, facilityId, image.isEmpty() ? FacilityImages.DEFAULT : image);
                    connection.commit();
                } else {
                    connection.rollback();
                }
            } catch (SQLException e) {
                connection.rollback();
                throw e;
            }
        } catch (SQLException e) {
            throw new ServletException("Failed to save the facility.", e);
        }

        if (!saved) {
            showForm(request, response, facilityId, "The selected category is unavailable. Choose another category.");
            return;
        }
        response.sendRedirect(request.getContextPath() + "/facilities-preview");
    }

    private String deleteFacility(int facilityId) throws ServletException {
        try (Connection connection = CampusDatabase.openConnection()) {
            if (facilityDao.delete(connection, facilityId)) {
                return "Facility deleted.";
            }
            return "Facility not found.";
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode() == 1451) {
                return "This facility has related records and cannot be deleted. Use Deactivate instead.";
            }
            throw new ServletException("Failed to delete the facility.", e);
        } catch (SQLException e) {
            throw new ServletException("Failed to delete the facility.", e);
        }
    }

    private void showForm(HttpServletRequest request, HttpServletResponse response, int facilityId,
                          String error) throws IOException, ServletException {
        FacilityImages images = new FacilityImages(getServletContext());
        String selected = FacilityImages.DEFAULT;
        try (Connection connection = CampusDatabase.openConnection()) {
            if (facilityId > 0) {
                Map<String, String> values = facilityDao.findForEdit(connection, facilityId);
                if (values.isEmpty()) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Facility not found.");
                    return;
                }
                selected = images.forEdit(connection, facilityId, values.get("name"));
                request.setAttribute("formValues", values);
            }
            request.setAttribute("categories", facilityDao.findCategories(connection));
        } catch (SQLException e) {
            throw new ServletException("Failed to load the facility form.", e);
        }

        String submitted = field(request, "imageUrl");
        request.setAttribute("imageChoices", images.choices());
        request.setAttribute("selectedImage", images.choices().containsKey(submitted) ? submitted : selected);
        request.setAttribute("facilityId", facilityId);
        request.setAttribute("error", error);
        if (error != null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
        request.getRequestDispatcher("/WEB-INF/facility-form.jsp").forward(request, response);
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }

    private int getFacilityId(HttpServletRequest request) {
        if ("/facilities-preview/add".equals(request.getServletPath())) {
            return 0;
        }
        try {
            int id = Integer.parseInt(field(request, "id"));
            return id > 0 ? id : -1;
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}
