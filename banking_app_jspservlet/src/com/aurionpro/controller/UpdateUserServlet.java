package com.aurionpro.controller;

import java.io.IOException;
import java.sql.Date;

import com.aurionpro.dao.UserDao;
import com.aurionpro.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/updateUser")
public class UpdateUserServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int userId = Integer.parseInt(request.getParameter("userId"));
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        Date dob = Date.valueOf(request.getParameter("dob"));
        String phoneNumber = request.getParameter("phoneNumber");

        User user = new User();
        user.setUserId(userId);
        user.setFirstName(firstName);
        user.setLastName(lastName);
        user.setUserName(username);
        user.setEmail(email);
        user.setDob(dob);
        user.setPhoneNumber(phoneNumber);

        UserDao userDao = new UserDao();
        boolean success = userDao.updateUser(user);

        if (success) {
            request.getSession().setAttribute("adminMessage", "Customer updated successfully.");
        } else {
            request.getSession().setAttribute("adminMessage", "Error: Could not update customer.");
        }
        response.sendRedirect("admin");
    }
}
