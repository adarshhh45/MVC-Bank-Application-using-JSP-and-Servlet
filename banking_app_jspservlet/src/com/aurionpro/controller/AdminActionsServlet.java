package com.aurionpro.controller;

import java.io.IOException;

import com.aurionpro.dao.UserDao;
import com.aurionpro.model.User;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/adminActions")
public class AdminActionsServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        int userId = Integer.parseInt(request.getParameter("userId"));
        UserDao userDao = new UserDao();

        if ("delete".equals(action)) {
            boolean success = userDao.deleteUser(userId);
            if (success) {
                request.getSession().setAttribute("adminMessage", "Customer deleted successfully.");
            } else {
                request.getSession().setAttribute("adminMessage", "Error: Could not delete customer.");
            }
            response.sendRedirect("admin");

        } else if ("update".equals(action)) {
            User userToUpdate = userDao.getUserById(userId);
            if (userToUpdate != null) {
                request.setAttribute("userToUpdate", userToUpdate);
                RequestDispatcher dispatcher = request.getRequestDispatcher("updateUser.jsp");
                dispatcher.forward(request, response);
            } else {
                request.getSession().setAttribute("adminMessage", "Error: User not found.");
                response.sendRedirect("admin");
            }
        }
    }
}
