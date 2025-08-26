<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<nav class="navbar">
    <a href="${pageContext.request.contextPath}/" class="logo">ISIS Bank</a>
    <div class="nav-links">
        <c:if test="${sessionScope.user.role == 'ADMIN'}">
            <%-- UPDATED: These links now call the showSection JavaScript function --%>
            <a href="javascript:void(0);" onclick="showSection('add-customer')" style="color: black">Add Customer</a>
            <a href="javascript:void(0);" onclick="showSection('view-customers')" style="color: black">View Customers</a>
            <a href="javascript:void(0);" onclick="showSection('view-transactions')" style="color: black">All Transactions</a>
        </c:if>

        <c:if test="${sessionScope.user.role == 'CUSTOMER'}">
            <a href="customerDashboard.jsp" style="color: black">Dashboard</a>
            <a href="passbook.jsp" style="color: black">Passbook</a>
        </c:if>
    </div>
    <a href="logout" class="logout-btn">Logout</a>
</nav>
