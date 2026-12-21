package practice;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebFilter(urlPatterns = {
    "/admin", "/admin/*", "/facilities-preview", "/facilities-preview/*", "/categories-preview",
    "/login", "/login.jsp", "/Login",
    "/register", "/register.jsp", "/Register",
    "/logout"
})
public final class AdminAccess implements Filter {
    static final String TOKEN = "facilityFormToken";

    @Override
    public void doFilter(ServletRequest servletRequest, ServletResponse servletResponse, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) servletRequest;
        HttpServletResponse response = (HttpServletResponse) servletResponse;
        String path = request.getServletPath();
        boolean adminArea = (path.equals("/admin") || path.startsWith("/admin/")
            || path.equals("/facilities-preview") || path.startsWith("/facilities-preview/")
            || path.equals("/categories-preview")) && !path.equals("/admin/login");
        HttpSession session = request.getSession(false);
        if (adminArea && (session == null || session.getAttribute("userId") == null)) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (adminArea && !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Administrator access is required.");
            return;
        }

        response.setHeader("Cache-Control", "no-store");
        if ("POST".equals(request.getMethod())) {
            request.setCharacterEncoding(StandardCharsets.UTF_8.name());
            Object expected = session == null ? null : session.getAttribute(TOKEN);
            if (expected == null || !expected.equals(request.getParameter("csrfToken"))) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Reload the page and try again.");
                return;
            }
        } else {
            ensureToken(request);
        }
        chain.doFilter(request, response);
    }

    static void ensureToken(HttpServletRequest request) {
        HttpSession session = request.getSession();
        synchronized (session) {
            if (session.getAttribute(TOKEN) == null) {
                session.setAttribute(TOKEN, UUID.randomUUID().toString());
            }
        }
    }
}
