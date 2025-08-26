package com.aurionpro.controller;

import java.io.IOException;
import java.util.List;

import com.aurionpro.dao.TransactionDao;
import com.aurionpro.model.Transactions;
import com.aurionpro.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;


@WebServlet("/AdminTransactionsServlet")
public class AdminTransactionsServlet<Transaction> extends HttpServlet {
    private TransactionDao transactionDAO;

    public void init() {
        transactionDAO = new TransactionDao();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null || !"Admin".equals(((User) session.getAttribute("currentUser")).getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<Transactions> allTransactions = transactionDAO.getAllTransactions();
        request.setAttribute("allTransactions", allTransactions);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/allTransactions.jsp").forward(request, response);
    }
}