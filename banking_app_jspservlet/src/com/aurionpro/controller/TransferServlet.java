package com.aurionpro.controller;

import java.io.IOException;
import java.math.BigDecimal;

import com.aurionpro.dao.TransactionDao;
import com.aurionpro.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/transfer")
public class TransferServlet extends HttpServlet{
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        // get data from the form
        long toAccountNumber = Long.parseLong(request.getParameter("toAccountNumber"));
        BigDecimal amount = new BigDecimal(request.getParameter("amount"));
        
        TransactionDao transactionDao = new TransactionDao();
        boolean success = transactionDao.transferFunds(user.getAccountNumber(), toAccountNumber, amount);

        if (success) {
            BigDecimal newBalance = user.getBalance().subtract(amount);
            user.setBalance(newBalance);
            session.setAttribute("user", user);
            
            session.setAttribute("message", "Transfer successful!");
        } else {
            session.setAttribute("message", "Transfer failed. Insufficient funds or invalid account number.");
        }
        
        //redirect back to the dashboard
        response.sendRedirect("customerDashboard.jsp");
    }
}
