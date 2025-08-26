<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.aurionpro.dao.TransactionDao, com.aurionpro.model.Transactions, com.aurionpro.model.User, java.util.List" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:if test="${empty sessionScope.user || sessionScope.user.role != 'CUSTOMER'}">
    <c:redirect url="login.jsp"/>
</c:if>

<%
    User user = (User) session.getAttribute("user");
    TransactionDao transactionDao = new TransactionDao();
    List<Transactions> transactionList = transactionDao.getTransactionsByAccountNumber(user.getAccountNumber());
    request.setAttribute("transactions", transactionList);
%>

<html>
<head>
    <title>Passbook - Transaction History</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/styles.css">
    <style>
        /* Enhanced passbook-specific styles */
        .passbook-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 30px;
            padding: 20px;
            background: var(--gradient-card);
            border-radius: 16px;
            border: 1px solid var(--border-color);
        }
        
        .account-info {
            flex: 1;
        }
        
        .transaction-count {
            background: var(--gradient-primary);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            font-weight: 600;
            white-space: nowrap;
        }
        
        .transaction-row {
            transition: all 0.3s ease;
        }
        
        .transaction-row:hover {
            background: rgba(102, 126, 234, 0.05);
            transform: translateX(3px);
        }
        
        .credit-amount {
            color: var(--success-color);
            font-weight: 600;
        }
        
        .debit-amount {
            color: var(--danger-color);
            font-weight: 600;
        }
        
        .balance-amount {
            font-family: 'Courier New', monospace;
            font-weight: 600;
        }
        
        .no-transactions {
            text-align: center;
            padding: 40px 20px;
            color: var(--light-text);
            font-style: italic;
        }
        
        @media (max-width: 768px) {
            .passbook-header {
                flex-direction: column;
                text-align: center;
            }
            
            .card {
                padding: 20px 15px;
            }
            
            table {
                font-size: 0.9rem;
            }
            
            th, td {
                padding: 10px 8px;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <main class="main-content">
        <%-- Passbook Header --%>
        <div class="passbook-header">
            <div class="account-info">
                <h1 style="color: var(--text-color); margin-bottom: 5px;">Transaction History</h1>
                <p style="color: var(--light-text); margin: 0;">
                    Account: <strong>${sessionScope.user.accountNumber}</strong>
                </p>
                <p style="color: var(--light-text); margin: 0;">
                    Holder: <strong>${sessionScope.user.firstName} ${sessionScope.user.lastName}</strong>
                </p>
            </div>
            <div class="transaction-count">
                <c:choose>
                    <c:when test="${not empty transactions}">
                        ${transactions.size()} Transaction<c:if test="${transactions.size() > 1}">s</c:if>
                    </c:when>
                    <c:otherwise>
                        No Transactions
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <%-- Transaction History Table --%>
        <div class="card">
            <div class="card-header">
                <h2>All Transactions</h2>
                <a href="customerDashboard.jsp" class="btn btn-secondary">&lt;&lt; Back to Dashboard</a>
            </div>
            
            <c:choose>
                <c:when test="${not empty transactions}">
                    <div style="overflow-x: auto;">
                        <table>
                            <thead>
                                <tr>
                                    <th>Date & Time</th>
                                    <th>Description</th>
                                    <th>Type</th>
                                    <th>Amount</th>
                                    <th>Available Balance</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="tx" items="${transactions}" varStatus="status">
                                    <tr class="transaction-row">
                                        <td>
                                            <fmt:formatDate value="${tx.transactionDate}" pattern="dd-MMM-yyyy"/>
                                            <br>
                                            <small style="color: var(--light-text);">
                                                <fmt:formatDate value="${tx.transactionDate}" pattern="HH:mm:ss"/>
                                            </small>
                                        </td>
                                        <td>${tx.description}</td>
                                        <td>
                                            <span style="font-weight: bold; color:${tx.transactionType == 'CREDIT' ? 'var(--success-color)' : 'var(--danger-color)'};">
                                                ${tx.transactionType}
                                            </span>
                                        </td>
                                        <td class="${tx.transactionType == 'CREDIT' ? 'credit-amount' : 'debit-amount'}">
                                            <fmt:formatNumber value="${tx.amount}" type="currency" currencySymbol="₹"/>
                                        </td>
                                        <td class="balance-amount">
                                            <fmt:formatNumber value="${tx.availableBalance}" type="currency" currencySymbol="₹"/>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="no-transactions">
                        <h3 style="color: var(--light-text); margin-bottom: 10px;">📋 No Transactions Found</h3>
                        <p>Your transaction history will appear here once you start using your account.</p>
                        <a href="customerDashboard.jsp" class="btn" style="margin-top: 20px; text-decoration: none;">
                            Start Banking
                        </a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- Account Summary Footer --%>
        <div class="card" style="margin-top: 30px;">
            <div style="text-align: center;">
                <h3 style="color: var(--text-color); margin-bottom: 10px;">Current Balance</h3>
                <div style="font-size: 1.5rem; font-weight: 700; background: var(--gradient-primary); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;">
                    <fmt:formatNumber value="${sessionScope.user.balance}" type="currency" currencySymbol="₹"/>
                </div>
                <p style="color: var(--light-text); margin-top: 10px; font-size: 0.9rem;">
                    Last updated: <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd-MMM-yyyy HH:mm"/>
                </p>
            </div>
        </div>
    </main>

    <%-- Include theme script --%>
    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize theme for passbook page
            if (window.themeManager) {
                window.themeManager.initForPage('customer');
            }
            
            // Add search functionality for transactions
            const searchInput = document.createElement('input');
            searchInput.type = 'text';
            searchInput.placeholder = 'Search transactions...';
            searchInput.style.cssText = `
                width: 100%;
                max-width: 300px;
                margin-bottom: 20px;
                padding: 10px 15px;
                border: 2px solid var(--border-color);
                border-radius: 25px;
                background: rgba(255, 255, 255, 0.8);
                backdrop-filter: blur(5px);
            `;
            
            const cardHeader = document.querySelector('.card .card-header');
            if (cardHeader && document.querySelectorAll('tbody tr').length > 0) {
                const searchContainer = document.createElement('div');
                searchContainer.style.cssText = 'margin-top: 15px;';
                searchContainer.appendChild(searchInput);
                cardHeader.appendChild(searchContainer);
                
                searchInput.addEventListener('input', function() {
                    const searchTerm = this.value.toLowerCase();
                    const rows = document.querySelectorAll('tbody tr');
                    
                    rows.forEach(row => {
                        const text = row.textContent.toLowerCase();
                        if (text.includes(searchTerm)) {
                            row.style.display = '';
                        } else {
                            row.style.display = 'none';
                        }
                    });
                });
            }
        });
    </script>
</body>
</html>