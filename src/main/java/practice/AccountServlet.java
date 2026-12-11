package practice;

import java.io.IOException;
import java.security.GeneralSecurityException;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.regex.Pattern;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet({"/login", "/register", "/logout", "/admin/login", "/admin/logout"})
public final class AccountServlet extends HttpServlet {
    private static final Pattern EMAIL = Pattern.compile("[^\\s@]+@[^\\s@]+\\.[^\\s@]+");
    private final AccountDao dao = new AccountDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = request.getServletPath();
        if (path.endsWith("/logout")) {
            response.setHeader("Allow", "POST");
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        response.sendRedirect(request.getContextPath() + (path.equals("/register") ? "/register.jsp" : "/login.jsp"));
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String path = request.getServletPath();
        if (path.endsWith("/logout")) {
            request.getSession().invalidate();
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        } else if (path.equals("/register")) {
            register(request, response);
        } else {
            login(request, response);
        }
    }

    private void login(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String email = field(request, "email");
        String password = request.getParameter("password");
        AccountDao.Account account = null;
        if (validEmail(email) && password != null && !password.isEmpty() && password.length() <= 128) {
            try (Connection connection = CampusDatabase.openConnection()) {
                account = dao.authenticate(connection, email, password);
            } catch (SQLException | GeneralSecurityException e) {
                throw new ServletException("Failed to sign in.", e);
            }
        }
        if (account == null) {
            showError(request, response, "/login.jsp", HttpServletResponse.SC_UNAUTHORIZED,
                "Invalid email or password.");
            return;
        }
        request.changeSessionId();
        HttpSession session = request.getSession();
        session.removeAttribute(AdminAccess.TOKEN);
        AdminAccess.ensureToken(request);
        session.setAttribute("userId", account.id());
        session.setAttribute("fullName", account.fullName());
        session.setAttribute("role", account.role());
        response.sendRedirect(request.getContextPath() + ("ADMIN".equals(account.role()) ? "/admin" : "/index.jsp"));
    }

    private void register(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        String name = field(request, "fullName");
        String studentId = field(request, "studentStaffId");
        String email = field(request, "email");
        String password = request.getParameter("password");
        String phone = field(request, "phone");
        if (name.isEmpty() || name.length() > 100 || studentId.isEmpty() || studentId.length() > 30
                || !validEmail(email) || phone.isEmpty() || phone.length() > 20
                || password == null || password.length() < 8 || password.length() > 128) {
            showError(request, response, "/register.jsp", HttpServletResponse.SC_BAD_REQUEST,
                "Enter all account details and use a password between 8 and 128 characters.");
            return;
        }
        try (Connection connection = CampusDatabase.openConnection()) {
            dao.register(connection, name, studentId, email, password, phone);
        } catch (SQLIntegrityConstraintViolationException e) {
            if (e.getErrorCode() == 1062) {
                showError(request, response, "/register.jsp", HttpServletResponse.SC_CONFLICT,
                    "The email address or student/staff ID is already registered.");
                return;
            }
            throw new ServletException("Failed to register the account.", e);
        } catch (SQLException | GeneralSecurityException e) {
            throw new ServletException("Failed to register the account.", e);
        }
        response.sendRedirect(request.getContextPath() + "/login.jsp?registered=1");
    }

    private void showError(HttpServletRequest request, HttpServletResponse response, String page,
                           int status, String message) throws IOException, ServletException {
        response.setStatus(status);
        request.setAttribute("accountError", message);
        request.getRequestDispatcher(page).forward(request, response);
    }

    private String field(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value == null ? "" : value.strip();
    }

    private boolean validEmail(String email) {
        return email.length() <= 100 && EMAIL.matcher(email).matches();
    }
}
