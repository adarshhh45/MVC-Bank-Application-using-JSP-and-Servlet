package com.aurionpro.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.aurionpro.util.DatabaseConnection;
import com.aurionpro.util.PasswordUtil;
import com.aurionpro.model.Role;
import com.aurionpro.model.User;

public class UserDao {
    public User validateUser(String username, String password) {
        String hashedPassword = PasswordUtil.hashPassowrd(password);
        String sql = "SELECT * FROM users WHERE username=? AND password=?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement stmt = con.prepareStatement(sql)) {
            stmt.setString(1, username);
            stmt.setString(2, hashedPassword);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setUserName(rs.getString("username"));
                    user.setFirstName(rs.getString("first_name")); 
                    user.setLastName(rs.getString("last_name"));  
                    user.setAccountNumber(rs.getLong("account_number"));
                    user.setBalance(rs.getBigDecimal("balance"));
                    user.setRole(Role.valueOf(rs.getString("role").toUpperCase()));
                    user.setEmail(rs.getString("email"));
                    user.setDob(rs.getDate("dob"));
                    user.setPhoneNumber(rs.getString("phone_number"));
                    return user;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean createUser(User user) {
        String hashedPassword = PasswordUtil.hashPassowrd(user.getPassword());
        String sql = "INSERT INTO users (username, password, first_name, last_name, account_number, balance, role, email, dob, phone_number) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getUserName());
            ps.setString(2, hashedPassword);
            ps.setString(3, user.getFirstName()); 
            ps.setString(4, user.getLastName());  
            ps.setLong(5, user.getAccountNumber());
            ps.setBigDecimal(6, user.getBalance());
            ps.setString(7, user.getRole().name());
            ps.setString(8, user.getEmail());
            ps.setDate(9, user.getDob());
            ps.setString(10, user.getPhoneNumber());

            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<User> getAllCustomers() {
        List<User> customers = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role ='customer'";
        try (Connection con = DatabaseConnection.getConnection();
             Statement smt = con.createStatement();
             ResultSet rs = smt.executeQuery(sql)) {
            while (rs.next()) {
                User user = new User();
                user.setUserId(rs.getInt("user_id"));
                user.setUserName(rs.getString("username"));
                user.setFirstName(rs.getString("first_name")); 
                user.setLastName(rs.getString("last_name"));   
                user.setAccountNumber(rs.getLong("account_number"));
                user.setBalance(rs.getBigDecimal("balance"));
                user.setRole(Role.valueOf(rs.getString("role").toUpperCase()));
                customers.add(user);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return customers;
    }

    public User getUserById(int userId) {
        String sql = "SELECT * FROM users WHERE user_id = ?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                User user = new User();
                user.setUserId(rs.getInt("user_id"));
                user.setUserName(rs.getString("username"));
                user.setFirstName(rs.getString("first_name")); // Updated
                user.setLastName(rs.getString("last_name"));   // Updated
                user.setAccountNumber(rs.getLong("account_number"));
                user.setBalance(rs.getBigDecimal("balance"));
                user.setRole(Role.valueOf(rs.getString("role").toUpperCase()));
                user.setEmail(rs.getString("email"));
                user.setDob(rs.getDate("dob"));
                user.setPhoneNumber(rs.getString("phone_number"));
                return user;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updateUser(User user) {
        String sql = "UPDATE users SET first_name = ?, last_name = ?, username = ?, email = ?, dob = ?, phone_number = ? WHERE user_id = ?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, user.getFirstName());
            ps.setString(2, user.getLastName());
            ps.setString(3, user.getUserName());
            ps.setString(4, user.getEmail());
            ps.setDate(5, user.getDob());
            ps.setString(6, user.getPhoneNumber());
            ps.setInt(7, user.getUserId());

            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;

        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteUser(int userId) {
        String findAccountSql = "SELECT account_number FROM users WHERE user_id = ?";
        String deleteTransactionsSql = "DELETE FROM transactions WHERE account_number = ?";
        String deleteUserSql = "DELETE FROM users WHERE user_id = ?";
        Connection con = null;
        long accountNumber = -1;

        try {
            con = DatabaseConnection.getConnection();
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(findAccountSql)) {
                ps.setInt(1, userId);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    accountNumber = rs.getLong("account_number");
                } else {
                    con.rollback();
                    return false;
                }
            }

            try (PreparedStatement ps = con.prepareStatement(deleteTransactionsSql)) {
                ps.setLong(1, accountNumber);
                ps.executeUpdate();
            }

            try (PreparedStatement ps = con.prepareStatement(deleteUserSql)) {
                ps.setInt(1, userId);
                ps.executeUpdate();
            }

            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
    public User getUserByAccountNumber(long accountNumber) {
        String sql = "SELECT * FROM users WHERE account_number = ?";
        try (Connection con = DatabaseConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, accountNumber);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                User user = new User();
                user.setUserId(rs.getInt("user_id"));
                user.setUserName(rs.getString("username"));
                user.setFirstName(rs.getString("first_name"));
                user.setLastName(rs.getString("last_name"));
                user.setAccountNumber(rs.getLong("account_number"));
                user.setBalance(rs.getBigDecimal("balance"));
                user.setRole(Role.valueOf(rs.getString("role").toUpperCase()));
                return user;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}
