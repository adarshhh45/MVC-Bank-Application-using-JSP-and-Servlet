package com.aurionpro.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;

import com.aurionpro.dao.UserDao;
import com.aurionpro.model.Role;
import com.aurionpro.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/createUser")
public class CreateUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String firstName = req.getParameter("firstName");
        String lastName = req.getParameter("lastName");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        long accountNumber = Long.parseLong(req.getParameter("accountNumber"));
        BigDecimal initialBalance = new BigDecimal(req.getParameter("initialBalance"));
        String email = req.getParameter("email");
        Date dob = Date.valueOf(req.getParameter("dob"));
        String phoneNumber = req.getParameter("phoneNumber");

        User newUser = new User();
        newUser.setFirstName(firstName); 
        newUser.setLastName(lastName);  
        newUser.setUserName(username);
        newUser.setPassword(password);
        newUser.setAccountNumber(accountNumber);
        newUser.setBalance(initialBalance);
        newUser.setRole(Role.CUSTOMER);
        newUser.setEmail(email);
        newUser.setDob(dob);
        newUser.setPhoneNumber(phoneNumber);

        UserDao userDao = new UserDao();
        boolean success = userDao.createUser(newUser);

        if (success) {
            req.getSession().setAttribute("adminMessage", "Customer created successfully!");
        } else {
            req.getSession().setAttribute("adminMessage", "Error: Could not create customer. Username or Account Number may already exist.");
        }
        resp.sendRedirect("admin");
    }
}
