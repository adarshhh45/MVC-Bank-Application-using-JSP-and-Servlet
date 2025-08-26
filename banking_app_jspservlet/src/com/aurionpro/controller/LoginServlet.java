package com.aurionpro.controller;

import java.io.IOException;

import com.aurionpro.dao.UserDao;
import com.aurionpro.model.Role;
import com.aurionpro.model.User;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
	@Override
	protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		// TODO Auto-generated method stub
		String userName = req.getParameter("username");
		String password=req.getParameter("password");
		
		UserDao userDao = new UserDao();
		User user =userDao.validateUser(userName, password);
		
		if(user!=null) {
			req.getSession().setAttribute("user", user);
			if(user.getRole()==Role.ADMIN) {
				resp.sendRedirect("admin");
			}else {
				resp.sendRedirect("customerDashboard.jsp");
			}
		}else {
			req.setAttribute("errorMessage", "Invalid UserName Password");
			req.getRequestDispatcher("login.jsp").forward(req, resp);
		}
	}
}
