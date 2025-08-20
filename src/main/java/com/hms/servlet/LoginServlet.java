package com.hms.servlet;

import com.hms.dao.UserDAO;
import com.hms.model.User;
import jakarta.servlet.ServletConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

public class LoginServlet extends HttpServlet {
    private int rememberMeMaxAge = 604800;

    @Override
    public void init(ServletConfig config) throws ServletException {
        super.init(config);
        String v = config.getInitParameter("rememberMeMaxAge");
        if (v != null) {
            try { rememberMeMaxAge = Integer.parseInt(v); } catch (NumberFormatException ignored) {}
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // ✅ fixed path
        req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String remember = req.getParameter("remember");

        try {
            UserDAO dao = new UserDAO();
            User user = dao.authenticate(username, password);
            if (user != null) {
                HttpSession session = req.getSession(true);
                session.setAttribute("user", user.getUsername());
                session.setAttribute("role", user.getRole());
                session.setAttribute("userId", user.getId());
                if ("on".equals(remember)) {
                    Cookie c = new Cookie("rememberUser", username);
                    c.setMaxAge(rememberMeMaxAge);
                    resp.addCookie(c);
                }
                resp.sendRedirect(req.getContextPath() + "/app/dashboard");
            } else {
                req.setAttribute("error", "Invalid username or password");
                // ✅ fixed path
                req.getRequestDispatcher("/WEB-INF/jsp/login.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}