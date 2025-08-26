package com.aurionpro.controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

import com.aurionpro.dao.TransactionDao;
import com.aurionpro.dao.UserDao;
import com.aurionpro.model.Transactions;
import com.aurionpro.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        UserDao userDao = new UserDao();
        TransactionDao transactionDao = new TransactionDao();
        
        
        List<User> customerList = userDao.getAllCustomers();
        req.setAttribute("customers", customerList);

        String searchId = req.getParameter("searchId");
        String searchName = req.getParameter("searchName");
        String searchDate = req.getParameter("searchDate");

        List<Transactions> transactionsList;

        if ((searchId != null && !searchId.isEmpty()) || 
            (searchName != null && !searchName.isEmpty()) || 
            (searchDate != null && !searchDate.isEmpty())) {
            
            transactionsList = transactionDao.searchTransactions(searchId, searchName, searchDate);
            req.setAttribute("activeTab", "view-transactions");
        } else {
            transactionsList = transactionDao.getAllTransactions();
        }

        req.setAttribute("transactions", transactionsList);
        req.getRequestDispatcher("adminDashboard.jsp").forward(req, resp);
    }
}
