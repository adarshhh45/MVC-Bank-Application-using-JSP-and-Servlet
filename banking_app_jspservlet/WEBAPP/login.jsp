<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<html>
<head>
    <title>Bank Login</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <%-- Updated CSS file reference --%>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/styles.css">
</head>
<body>
    <div class="login-wrapper">
        <div class="login-container">
            <h1>Welcome to ISIS Online Banking</h1>
            <p>Please sign in to your ISIS account.</p>

            <c:if test="${not empty errorMessage}">
                <p class="error-message">${errorMessage}</p>
            </c:if>
            
            <form action="login" method="post">
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" required>
                </div>
                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" required>
                </div>
                <button type="submit" style="width: 100%;">Login</button>
            </form>
        </div>
    </div>
    
    <%-- Include theme script --%>
    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        // Initialize theme specifically for login page
        document.addEventListener('DOMContentLoaded', function() {
            if (window.themeManager) {
                window.themeManager.initForPage('login');
            }
        });
    </script>
</body>
</html>