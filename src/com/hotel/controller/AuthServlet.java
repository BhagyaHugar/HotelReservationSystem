package com.hotel.controller;

import com.hotel.dao.UserDAO;
import com.hotel.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("login".equals(action)) {
            login(request, response);
        } else if ("adminLogin".equals(action)) {
            adminLogin(request, response);
        } else if ("register".equals(action)) {
            register(request, response);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) session.invalidate();
            response.sendRedirect("login.jsp");
        }
    }

    private void login(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String identifier = request.getParameter("identifier"); // Email or Phone
        String password = request.getParameter("password");
        
        User user = userDAO.loginUser(identifier, password);
        if (user != null) {
            HttpSession existingSession = request.getSession(false);
            if (existingSession != null) {
                existingSession.invalidate();
            }
            HttpSession session = request.getSession(true);
            session.setAttribute("user", user);
            if ("admin".equals(user.getRole())) {
                response.sendRedirect("AdminServlet?action=dashboard");
            } else {
                response.sendRedirect("home");
            }
        } else {
            response.sendRedirect("login.jsp?error=Invalid Credentials");
        }
    }

    private void adminLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if ("Bhagya".equals(username) && "admin@123".equals(password)) {
            HttpSession existingSession = request.getSession(false);
            if (existingSession != null) {
                existingSession.invalidate();
            }

            HttpSession session = request.getSession(true);
            User adminUser = new User(0, "Bhagya", "Bhagya", "", "", "admin");
            session.setAttribute("user", adminUser);
            response.sendRedirect("AdminServlet?action=dashboard");
        } else {
            response.sendRedirect("admin-login.jsp?error=Invalid Admin Credentials");
        }
    }

    private void register(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");

        User newUser = new User(0, fullName, email, phone, password, "user");
        if (userDAO.registerUser(newUser)) {
            response.sendRedirect("login.jsp?msg=Registration Successful. Please Login.");
        } else {
            response.sendRedirect("register.jsp?error=Registration Failed. Email/Phone may exist.");
        }
    }
}
