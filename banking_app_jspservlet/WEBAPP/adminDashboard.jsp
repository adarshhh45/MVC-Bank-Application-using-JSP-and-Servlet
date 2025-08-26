<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<c:if test="${empty sessionScope.user || sessionScope.user.role != 'ADMIN'}">
    <c:redirect url="login.jsp"/>
</c:if>

<html>
<head>
    <title>Admin Dashboard</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/styles.css">
    <style>
        .tab-content {
            display: none;
        }
        
        .tab-content.active {
            display: block;
        }
        
        .form-row {
            display: flex;
            gap: 15px;
            align-items: flex-end;
            margin-bottom: 20px;
        }
        
        .form-row .form-group {
            flex: 1;
            margin-bottom: 0;
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <main class="main-content">
        <%-- Welcome message --%>
        <div style="margin-bottom: 30px;">
            <h1 style="color: var(--text-color); margin-bottom: 10px;">Admin Dashboard</h1>
            <p style="color: black;">Welcome, Admin</p>
        </div>
		
        <%-- Create New Customer Section --%>
        <div class="card tab-content" id="add-customer">
            <div class="card-header">
                <h2>Create new customer</h2>
            </div>
            
            <c:if test="${not empty sessionScope.adminMessage}">
                <p class="${sessionScope.adminMessage.startsWith('Error') ? 'error-message' : 'success-message'}">
                    ${sessionScope.adminMessage}
                </p>
                <c:remove var="adminMessage" scope="session" />
            </c:if>

            <form action="createUser" method="post">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div class="form-group">
                        <label for="firstName">First Name:</label>
                        <input type="text" id="firstName" name="firstName" required>
                    </div>
                    <div class="form-group">
                        <label for="lastName">Last Name:</label>
                        <input type="text" id="lastName" name="lastName" required>
                    </div>
                </div>
                
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div class="form-group">
                        <label for="username">Username:</label>
                        <input type="text" id="username" name="username" required>
                    </div>
                    <div class="form-group">
                        <label for="password">Initial Password:</label>
                        <input type="password" id="password" name="password" required>
                    </div>
                </div>
                
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div class="form-group">
                        <label for="email">Email:</label>
                        <input type="email" id="email" name="email" required>
                    </div>
                    <div class="form-group">
                        <label for="dob">Date of Birth:</label>
                        <input type="date" id="dob" name="dob" required>
                    </div>
                </div>
                
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 20px;">
                    <div class="form-group">
                        <label for="phoneNumber">Phone Number:</label>
                        <input type="tel" id="phoneNumber" name="phoneNumber" required>
                    </div>
                    <div class="form-group">
                        <label for="accountNumber">Account Number:</label>
                        <input type="number" id="accountNumber" name="accountNumber" value="<%= 2000000000L + (long)(Math.random() * 10000000L) %>" required>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="initialBalance">Initial Balance:</label>
                    <input type="number" id="initialBalance" name="initialBalance" step="0.01" value="0.00" required style="max-width: 300px;">
                </div>
                
                <button type="submit">Create Customer</button>
            </form>
        </div>

        <%-- View Customers Section --%>
        <div class="card tab-content" id="view-customers">
            <div class="card-header">
                <h2>All Customer Accounts</h2>
            </div>
            <div style="overflow-x: auto;">
                <table>
                    <thead>
                        <tr>
                            <th>User ID</th>
                            <th>Full Name</th>
                            <th>Username</th>
                            <th>Account Number</th>
                            <th>Balance</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="customer" items="${customers}">
                            <tr>
                                <td>${customer.userId}</td>
                                <td>${customer.firstName} ${customer.lastName}</td>
                                <td>${customer.userName}</td>
                                <td>${customer.accountNumber}</td>
                                <td><fmt:formatNumber value="${customer.balance}" type="currency" currencySymbol="₹"/></td>
                                <td>
                                    <div style="display: flex; gap: 10px;">
                                        <form action="adminActions" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="update">
                                            <input type="hidden" name="userId" value="${customer.userId}">
                                            <button type="submit" class="btn btn-secondary">Update</button>
                                        </form>
                                        <form action="adminActions" method="post" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete this user?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="userId" value="${customer.userId}">
                                            <button type="submit" class="btn btn-danger">Delete</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- View Transactions Section --%>
        <div class="card tab-content" id="view-transactions">
            <div class="card-header">
                <h2>All Transactions</h2>
            </div>
            <form action="admin" method="get" class="form-row">
                <div class="form-group">
                    <label for="searchId">By Transaction ID:</label>
                    <input type="number" id="searchId" name="searchId" value="${param.searchId}" placeholder="Enter transaction ID">
                </div>
                <div class="form-group">
                    <label for="searchName">By Customer Name:</label>
                    <input type="text" id="searchName" name="searchName" value="${param.searchName}" placeholder="Enter customer name">
                </div>
                <div class="form-group">
                    <label for="searchDate">By Date:</label>
                    <input type="date" id="searchDate" name="searchDate" value="${param.searchDate}">
                </div>
                <button type="submit">Search</button>
                <a href="admin" class="btn btn-secondary">Clear</a>
            </form>
            
            <div style="overflow-x: auto;">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Date & Time</th>
                            <th>Customer Name</th>
                            <th>Account No.</th>
                            <th>Type</th>
                            <th>Amount</th>
                            <th>Description</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="tx" items="${transactions}">
                            <tr>
                                <td>${tx.transactionId}</td>
                                <td><fmt:formatDate value="${tx.transactionDate}" pattern="dd-MMM-yyyy HH:mm:ss"/></td>
                                <td>${tx.customerName}</td>
                                <td>${tx.accountnumber}</td>
                                <td style="font-weight: bold; color:${tx.transactionType == 'CREDIT' ? 'var(--success-color)' : 'var(--danger-color)'};">${tx.transactionType}</td>
                                <td><fmt:formatNumber value="${tx.amount}" type="currency" currencySymbol="₹"/></td>
                                <td>${tx.description}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty transactions}">
                            <tr>
                                <td colspan="7" style="text-align:center; color: var(--light-text);">No transactions found.</td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </main>

    <%-- Include theme script --%>
    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        function showSection(sectionId) {
            var sections = document.querySelectorAll('.tab-content');
            sections.forEach(function(section) {
                section.style.display = 'none';
                section.classList.remove('active');
            });
            var activeSection = document.getElementById(sectionId);
            if (activeSection) {
                activeSection.style.display = 'block';
                activeSection.classList.add('active');
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            // Initialize theme for admin page
            if (window.themeManager) {
                window.themeManager.initForPage('admin');
            }
            
            // Show default section
            showSection('add-customer');
        });
    </script>
</body>
</html>