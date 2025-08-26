<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.aurionpro.dao.TransactionDao, com.aurionpro.model.User, java.util.Map, java.math.BigDecimal" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<c:if test="${empty sessionScope.user || sessionScope.user.role != 'CUSTOMER'}">
    <c:redirect url="login.jsp"/>
</c:if>

<%
    User user = (User) session.getAttribute("user");
    TransactionDao transactionDao = new TransactionDao();
    Map<String, BigDecimal> monthlySummary = transactionDao.getMonthlySummary(user.getAccountNumber());
    request.setAttribute("summary", monthlySummary);
%>

<html>
<head>
    <title>Customer Dashboard</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/styles.css">
    <style>
        /* Enhanced dashboard-specific styles */
        .dashboard-grid {
            display: grid;
            gap: 30px;
            margin-bottom: 30px;
        }
        
        .balance-highlight {
            font-size: 1.4rem;
            font-weight: 700;
            background: var(--gradient-primary);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .summary-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-top: 20px;
        }
        
        .summary-item {
            padding: 15px;
            border-radius: 12px;
            border: 2px solid var(--border-color);
            background: rgba(255, 255, 255, 0.5);
            backdrop-filter: blur(5px);
        }
        
        @media (max-width: 768px) {
            .summary-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <main class="main-content">
        <div style="margin-bottom: 30px;">
            <h1 style="color: var(--text-color); margin-bottom: 10px;">Welcome, ${sessionScope.user.firstName} ${sessionScope.user.lastName}</h1>
            <p style="color: var(--light-text);">Manage your account and transactions</p>
        </div>
        
        <div class="dashboard-grid">
            <%-- Account Summary Card --%>
            <div class="card">
                <div class="card-header">
                    <h2>Account Summary</h2>
                </div>
                <div style="margin-bottom: 20px;">
                    <p><strong>Account Number:</strong> 
                        <span style="font-family: 'Courier New', monospace; font-size: 1.1rem;">${sessionScope.user.accountNumber}</span>
                    </p>
                    <p><strong>Current Balance:</strong></p>
                    <div class="balance-highlight">
                        <fmt:formatNumber value="${sessionScope.user.balance}" type="currency" currencySymbol="₹"/>
                    </div>
                </div>
                
                <hr style="margin: 25px 0; border: 0; border-top: 2px solid transparent; border-image: var(--gradient-primary) 1;">
                
                <h3 style="color: var(--text-color); margin-bottom: 15px;">This Month's Summary</h3>
                <div class="summary-grid">
                    <div class="summary-item">
                        <p><strong>Total Credited:</strong></p>
                        <div style="color: var(--success-color); font-weight: 600; font-size: 1.2rem;">
                            <fmt:formatNumber value="${summary.totalCredit}" type="currency" currencySymbol="₹"/>
                        </div>
                    </div>
                    <div class="summary-item">
                        <p><strong>Total Debited:</strong></p>
                        <div style="color: var(--danger-color); font-weight: 600; font-size: 1.2rem;">
                            <fmt:formatNumber value="${summary.totalDebit}" type="currency" currencySymbol="₹"/>
                        </div>
                    </div>
                </div>
            </div>

            <%-- Transfer Funds Card --%>
            <div class="card">
                <div class="card-header">
                    <h2>Transfer Funds</h2>
                </div>
                <c:if test="${not empty sessionScope.message}">
                    <p class="${sessionScope.message.startsWith('Transfer failed') ? 'error-message' : 'success-message'}">
                        ${sessionScope.message}
                    </p>
                    <c:remove var="message" scope="session" />
                </c:if>
                
                <form action="transfer" method="post">
                    <div class="form-group">
                        <label for="toAccountNumber">Recipient's Account Number:</label>
                        <input type="number" id="toAccountNumber" name="toAccountNumber" placeholder="Enter recipient's account number" required>
                    </div>
                    <div class="form-group">
                        <label for="amount">Amount:</label>
                        <div style="position: relative;">
                            <input type="number" id="amount" name="amount" step="0.01" min="0.01" placeholder="0.00" required>
                            <span style="position: absolute; left: 15px; top: 50%; transform: translateY(-50%); color: var(--light-text);">₹</span>
                        </div>
                    </div>
                    <button type="submit" style="width: 100%;">Transfer Money</button>
                </form>
            </div>
        </div>

        <%-- Quick Actions --%>
        <div class="card">
            <div class="card-header">
                <h2>Quick Actions</h2>
            </div>
            <div style="display: flex; gap: 15px; flex-wrap: wrap;">
                <a href="passbook.jsp" class="btn" style="text-decoration: none;">
                    📊 View Passbook
                </a>
                <a href="customerDashboard.jsp" class="btn btn-secondary" style="text-decoration: none;">
                    🔄 Refresh Dashboard
                </a>
            </div>
        </div>
    </main>

    <%-- Include theme script --%>
    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            if (window.themeManager) {
                window.themeManager.initForPage('customer');
            }
            
            const amountInput = document.getElementById('amount');
            if (amountInput) {
                amountInput.addEventListener('input', function() {
                    let value = this.value;
                    if (value && !isNaN(value)) {
                        this.style.borderColor = 'var(--success-color)';
                    } else if (value) {
                        this.style.borderColor = 'var(--danger-color)';
                    } else {
                        this.style.borderColor = 'var(--border-color)';
                    }
                });
            }
        });
    </script>
</body>
</html>