package com.aurionpro.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.aurionpro.util.DatabaseConnection;
import com.aurionpro.model.TransactionType;
import com.aurionpro.model.Transactions;
import com.aurionpro.model.User;

public class TransactionDao {

    public boolean transferFunds(long fromAccountNo, long toAccountNo, BigDecimal amount) {
        String checkBalanceSql = "SELECT balance FROM users WHERE account_number = ?";
        String checkReceiverSql = "SELECT account_number FROM users WHERE account_number = ?";
        String updateSenderSql = "UPDATE users SET balance = balance - ? WHERE account_number = ?";
        String updateReceiverSql = "UPDATE users SET balance = balance + ? WHERE account_number = ?";
        String insertDebitSql = "INSERT INTO transactions (account_number, transaction_type, amount, description) VALUES (?, 'DEBIT', ?, ?)";
        String insertCreditSql = "INSERT INTO transactions (account_number, transaction_type, amount, description) VALUES (?, 'CREDIT', ?, ?)";

        Connection con = null;
        try {
            con = DatabaseConnection.getConnection();
            con.setAutoCommit(false);
            
            //check if sender has sufficient balance
            try (PreparedStatement chkSmt = con.prepareStatement(checkBalanceSql)) {
                chkSmt.setLong(1, fromAccountNo);
                ResultSet rs = chkSmt.executeQuery();
                if (rs.next()) {
                    if (rs.getBigDecimal("balance").compareTo(amount) < 0) {
                        con.rollback(); 
                        return false;
                    }
                } else {
                    con.rollback(); 
                    return false;
                }
            }

            //check if receiver account exists
            try (PreparedStatement chkReceiverSmt = con.prepareStatement(checkReceiverSql)) {
                chkReceiverSmt.setLong(1, toAccountNo);
                ResultSet rs = chkReceiverSmt.executeQuery();
                if (!rs.next()) {
                    con.rollback(); 
                    return false;
                }
            }

            //update senders balance
            try (PreparedStatement updateSenderSmt = con.prepareStatement(updateSenderSql)) {
                updateSenderSmt.setBigDecimal(1, amount);
                updateSenderSmt.setLong(2, fromAccountNo);
                updateSenderSmt.executeUpdate();
            }

            //update receivers balance
            try (PreparedStatement updateReceiverSmt = con.prepareStatement(updateReceiverSql)) {
                updateReceiverSmt.setBigDecimal(1, amount);
                updateReceiverSmt.setLong(2, toAccountNo);
                updateReceiverSmt.executeUpdate();
            }

            //insert debit transaction for sender
            try (PreparedStatement insertDebitStmt = con.prepareStatement(insertDebitSql)) {
                insertDebitStmt.setLong(1, fromAccountNo);
                insertDebitStmt.setBigDecimal(2, amount);
                insertDebitStmt.setString(3, "Transfer to " + toAccountNo);
                insertDebitStmt.executeUpdate();
            }

            //insert credit transaction for receiver
            try (PreparedStatement insertCreditStmt = con.prepareStatement(insertCreditSql)) {
                insertCreditStmt.setLong(1, toAccountNo);
                insertCreditStmt.setBigDecimal(2, amount);
                insertCreditStmt.setString(3, "Transfer from " + fromAccountNo);
                insertCreditStmt.executeUpdate();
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

  //passbook
    public List<Transactions> getTransactionsByAccountNumber(long accountNumber) {
        String sql = "SELECT * FROM transactions WHERE account_number = ? ORDER BY transaction_date DESC";
        List<Transactions> transactions = new ArrayList<>();
        
        UserDao userDao = new UserDao(); 
        User user = userDao.getUserByAccountNumber(accountNumber);
        if (user == null) {
            return transactions; // Return empty list if user not found
        }
        BigDecimal runningBalance = user.getBalance();

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, accountNumber);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Transactions transaction = new Transactions();
                transaction.setTransactionId(rs.getInt("transaction_id"));
                transaction.setAccountnumber(rs.getLong("account_number"));
                TransactionType type = TransactionType.valueOf(rs.getString("transaction_type").toUpperCase());
                transaction.setTransactionType(type);
                BigDecimal amount = rs.getBigDecimal("amount");
                transaction.setAmount(amount);
                transaction.setDescription(rs.getString("description"));
                transaction.setTransactionDate(rs.getTimestamp("transaction_date"));
                
                transaction.setAvailableBalance(runningBalance);
                
                if (type == TransactionType.DEBIT) {
                    runningBalance = runningBalance.add(amount);
                } else {
                    runningBalance = runningBalance.subtract(amount);
                }
                
                transactions.add(transaction);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return transactions;
    }

    public List<Transactions> getAllTransactions() {
        String sql = "SELECT t.*, u.first_name, u.last_name FROM transactions t " +
                     "JOIN users u ON t.account_number = u.account_number " +
                     "ORDER BY t.transaction_date DESC";
        List<Transactions> transactions = new ArrayList<>();

        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            while (rs.next()) {
                Transactions transaction = new Transactions();
                transaction.setTransactionId(rs.getInt("transaction_id"));
                transaction.setAccountnumber(rs.getLong("account_number"));
                transaction.setTransactionType(TransactionType.valueOf(rs.getString("transaction_type").toUpperCase()));
                transaction.setAmount(rs.getBigDecimal("amount"));
                transaction.setDescription(rs.getString("description"));
                transaction.setTransactionDate(rs.getTimestamp("transaction_date"));
                transaction.setCustomerName(rs.getString("first_name") + " " + rs.getString("last_name"));
                transactions.add(transaction);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return transactions;
    }
    
    public List<Transactions> searchTransactions(String transactionId, String customerName, String transactionDate) {
        StringBuilder sql = new StringBuilder("SELECT t.*, u.first_name, u.last_name FROM transactions t JOIN users u ON t.account_number = u.account_number WHERE 1=1");
        
        List<Object> params = new ArrayList<>();

        if (transactionId != null && !transactionId.isEmpty()) {
            sql.append(" AND t.transaction_id = ?");
            params.add(Integer.parseInt(transactionId));
        }
        if (customerName != null && !customerName.isEmpty()) {
            sql.append(" AND (u.first_name LIKE ? OR u.last_name LIKE ?)");
            params.add("%" + customerName + "%");
            params.add("%" + customerName + "%");
        }
        if (transactionDate != null && !transactionDate.isEmpty()) {
            sql.append(" AND t.transaction_date LIKE ?");
            params.add(transactionDate + "%");
        }

        sql.append(" ORDER BY t.transaction_date DESC");

        List<Transactions> transactions = new ArrayList<>();
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }

            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                Transactions transaction = new Transactions();
                transaction.setTransactionId(rs.getInt("transaction_id"));
                transaction.setAccountnumber(rs.getLong("account_number"));
                transaction.setTransactionType(TransactionType.valueOf(rs.getString("transaction_type").toUpperCase()));
                transaction.setAmount(rs.getBigDecimal("amount"));
                transaction.setDescription(rs.getString("description"));
                transaction.setTransactionDate(rs.getTimestamp("transaction_date"));
                transaction.setCustomerName(rs.getString("first_name") + " " + rs.getString("last_name"));
                transactions.add(transaction);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return transactions;
    }
    
    public Map<String, BigDecimal> getMonthlySummary(long accountNumber) {
        Map<String, BigDecimal> summary = new HashMap<>();
        summary.put("totalCredit", BigDecimal.ZERO);
        summary.put("totalDebit", BigDecimal.ZERO);

        String sql = "SELECT " +
                     "  SUM(CASE WHEN transaction_type = 'CREDIT' THEN amount ELSE 0 END) as total_credit, " +
                     "  SUM(CASE WHEN transaction_type = 'DEBIT' THEN amount ELSE 0 END) as total_debit " +
                     "FROM transactions " +
                     "WHERE account_number = ? " +
                     "  AND MONTH(transaction_date) = MONTH(CURRENT_DATE()) " +
                     "  AND YEAR(transaction_date) = YEAR(CURRENT_DATE())";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setLong(1, accountNumber);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                BigDecimal totalCredit = rs.getBigDecimal("total_credit");
                BigDecimal totalDebit = rs.getBigDecimal("total_debit");
                
                if (totalCredit != null) {
                    summary.put("totalCredit", totalCredit);
                }
                if (totalDebit != null) {
                    summary.put("totalDebit", totalDebit);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return summary;
    }
}
