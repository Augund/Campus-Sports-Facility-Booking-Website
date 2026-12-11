package practice;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/categories-preview")
public class CategoryServlet extends HttpServlet {
    private static final String PREVIEW_PATH = "/categories-preview";
    private final CategoryDao categoryDao = new CategoryDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        String edit = request.getParameter("edit");
        if (edit == null) {
            render(request, response, 0, "", "", null);
            return;
        }

        int id = parseId(edit);
        if (id == 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID.");
            return;
        }
        CategoryDao.Category category;
        try (Connection connection = CampusDatabase.openConnection()) {
            category = categoryDao.findById(connection, id);
        } catch (SQLException e) {
            throw new ServletException("Failed to load the category.", e);
        }
        if (category == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "Category not found.");
            return;
        }
        render(request, response, id, category.name(), category.description(), null);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());

        String action = field(request, "action");
        if (!action.equals("add") && !action.equals("edit") && !action.equals("delete")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category action.");
            return;
        }
        int id = parseId(field(request, "id"));
        if (!action.equals("add") && id == 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid category ID.");
            return;
        }
        if (action.equals("delete")) {
            redirect(request, response, deleteCategory(id));
            return;
        }

        String name = field(request, "name");
        String description = field(request, "description");
        int editId = action.equals("edit") ? id : 0;
        if (name.isEmpty() || name.codePointCount(0, name.length()) > 100) {
            render(request, response, editId, name, description, "Enter a category name of 1 to 100 characters.");
            return;
        }
        if (description.getBytes(StandardCharsets.UTF_8).length > 65535) {
            render(request, response, editId, name, description, "The description is too long.");
            return;
        }

        String notice;
        try (Connection connection = CampusDatabase.openConnection()) {
            if (editId == 0) {
                categoryDao.insert(connection, name, description);
                notice = "Category added.";
            } else {
                notice = categoryDao.update(connection, editId, name, description)
                    ? "Category updated." : "Category not found.";
            }
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode() != 1062) {
                throw new ServletException("Failed to save the category.", e);
            }
            render(request, response, editId, name, description, "A category with this name already exists.");
            return;
        } catch (SQLException e) {
            throw new ServletException("Failed to save the category.", e);
        }
        redirect(request, response, notice);
    }

    private String deleteCategory(int id) throws ServletException {
        try (Connection connection = CampusDatabase.openConnection()) {
            return categoryDao.delete(connection, id) ? "Category deleted." : "Category not found.";
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode() != 1451) {
                throw new ServletException("Failed to delete the category.", e);
            }
            return "This category is assigned to one or more facilities. Change their category before deleting it.";
        } catch (SQLException e) {
            throw new ServletException("Failed to delete the category.", e);
        }
    }

    private void render(HttpServletRequest request, HttpServletResponse response, int editId,
                        String name, String description, String error) throws IOException, ServletException {
        try (Connection connection = CampusDatabase.openConnection()) {
            request.setAttribute("categories", categoryDao.findAll(connection));
        } catch (SQLException e) {
            throw new ServletException("Failed to load category management.", e);
        }
        HttpSession session = request.getSession();
        request.setAttribute("notice", session.getAttribute("categoryNotice"));
        session.removeAttribute("categoryNotice");
        request.setAttribute("editingId", editId);
        request.setAttribute("categoryName", name);
        request.setAttribute("categoryDescription", description);
        request.setAttribute("error", error);
        if (error != null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
        request.getRequestDispatcher("/WEB-INF/categories.jsp").forward(request, response);
    }

    private void redirect(HttpServletRequest request, HttpServletResponse response, String notice)
            throws IOException {
        request.getSession().setAttribute("categoryNotice", notice);
        response.sendRedirect(request.getContextPath() + PREVIEW_PATH);
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }

    private int parseId(String value) {
        try {
            return Math.max(0, Integer.parseInt(value));
        } catch (NumberFormatException e) {
            return 0;
        }
    }
}
