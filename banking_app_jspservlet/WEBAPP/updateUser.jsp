<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<%-- Security check --%>
<c:if test="${empty sessionScope.user || sessionScope.user.role != 'ADMIN'}">
    <c:redirect url="login.jsp"/>
</c:if>

<html>
<head>
    <title>Update Customer</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/styles.css">
    <style>
        /* Enhanced update form styles */
        .update-header {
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
        
        .customer-info {
            flex: 1;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 20px;
        }
        
        .readonly-field {
            background: linear-gradient(135deg, #e2e8f0 0%, #f1f5f9 100%);
            color: var(--light-text);
            cursor: not-allowed;
        }
        
        [data-theme="dark"] .readonly-field {
            background: linear-gradient(135deg, #374151 0%, #4b5563 100%);
            color: var(--light-text);
        }
        
        .form-actions {
            display: flex;
            gap: 15px;
            justify-content: flex-end;
            margin-top: 30px;
            padding-top: 20px;
            border-top: 2px solid transparent;
            border-image: var(--gradient-primary) 1;
        }
        
        @media (max-width: 768px) {
            .form-grid {
                grid-template-columns: 1fr;
            }
            
            .update-header {
                flex-direction: column;
                text-align: center;
            }
            
            .form-actions {
                justify-content: center;
                flex-wrap: wrap;
            }
        }
    </style>
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <main class="main-content">
        <%-- Update Header --%>
        <div class="update-header">
            <div class="customer-info">
                <h1 style="color: var(--text-color); margin-bottom: 5px;">Update Customer Details</h1>
                <p style="color: var(--light-text); margin: 0;">
                    Editing: <strong>${userToUpdate.firstName} ${userToUpdate.lastName}</strong>
                </p>
                <p style="color: var(--light-text); margin: 0; font-size: 0.9rem;">
                    Account: ${userToUpdate.accountNumber}
                </p>
            </div>
            <a href="admin" class="btn btn-secondary">&lt;&lt; Back to Dashboard</a>
        </div>

        <%-- Update Form --%>
        <div class="card">
            <div class="card-header">
                <h2>Customer Information</h2>
            </div>
            
            <c:if test="${not empty sessionScope.updateMessage}">
                <p class="${sessionScope.updateMessage.startsWith('Error') ? 'error-message' : 'success-message'}">
                    ${sessionScope.updateMessage}
                </p>
                <c:remove var="updateMessage" scope="session" />
            </c:if>

            <form action="updateUser" method="post" id="updateForm">
                <input type="hidden" name="userId" value="${userToUpdate.userId}">

                <%-- Read-only Account Number --%>
                <div class="form-group">
                    <label>Account Number:</label>
                    <input type="text" value="${userToUpdate.accountNumber}" readonly class="readonly-field" 
                           title="Account number cannot be modified">
                </div>

                <%-- Personal Information Grid --%>
                <div class="form-grid">
                    <div class="form-group">
                        <label for="firstName">First Name: <span style="color: var(--danger-color);">*</span></label>
                        <input type="text" id="firstName" name="firstName" value="${userToUpdate.firstName}" 
                               required maxlength="50">
                    </div>
                    <div class="form-group">
                        <label for="lastName">Last Name: <span style="color: var(--danger-color);">*</span></label>
                        <input type="text" id="lastName" name="lastName" value="${userToUpdate.lastName}" 
                               required maxlength="50">
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="username">Username: <span style="color: var(--danger-color);">*</span></label>
                        <input type="text" id="username" name="username" value="${userToUpdate.userName}" 
                               required maxlength="30" pattern="[a-zA-Z0-9_]+" 
                               title="Username can only contain letters, numbers, and underscores">
                    </div>
                    <div class="form-group">
                        <label for="email">Email Address: <span style="color: var(--danger-color);">*</span></label>
                        <input type="email" id="email" name="email" value="${userToUpdate.email}" 
                               required maxlength="100">
                    </div>
                </div>

                <div class="form-grid">
                    <div class="form-group">
                        <label for="dob">Date of Birth: <span style="color: var(--danger-color);">*</span></label>
                        <input type="date" id="dob" name="dob" 
                               value="<fmt:formatDate value="${userToUpdate.dob}" pattern="yyyy-MM-dd"/>" 
                               required max="<%= java.time.LocalDate.now().minusYears(18) %>">
                    </div>
                    <div class="form-group">
                        <label for="phoneNumber">Phone Number: <span style="color: var(--danger-color);">*</span></label>
                        <input type="tel" id="phoneNumber" name="phoneNumber" value="${userToUpdate.phoneNumber}" 
                               required pattern="[0-9]{10}" maxlength="10" 
                               title="Please enter a valid 10-digit phone number">
                    </div>
                </div>

                <%-- Form Actions --%>
                <div class="form-actions">
                    <button type="button" onclick="resetForm()" class="btn btn-secondary">Reset Changes</button>
                    <button type="submit" class="btn">Save Changes</button>
                </div>
            </form>
        </div>

        <%-- Additional Information Card --%>
        <div class="card">
            <div class="card-header">
                <h2>Account Information</h2>
            </div>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px;">
                <div>
                    <p><strong>User ID:</strong> ${userToUpdate.userId}</p>
                    <p><strong>Account Number:</strong> ${userToUpdate.accountNumber}</p>
                    <p><strong>Current Balance:</strong> 
                        <span class="balance-amount" style="font-family: 'Courier New', monospace; font-weight: 600;">
                            <fmt:formatNumber value="${userToUpdate.balance}" type="currency" currencySymbol="₹"/>
                        </span>
                    </p>
                </div>
                <div>
                    <p><strong>Account Status:</strong> 
                        <span style="color: var(--success-color); font-weight: 600;">Active</span>
                    </p>
                    <p><strong>Account Type:</strong> Savings</p>
                    <p><strong>Last Updated:</strong> 
                        <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd-MMM-yyyy HH:mm"/>
                    </p>
                </div>
            </div>
        </div>
    </main>

    <%-- Include theme script --%>
    <script src="${pageContext.request.contextPath}/js/theme.js"></script>
    <script>
        function resetForm() {
            if (confirm('Are you sure you want to reset all changes?')) {
                document.getElementById('updateForm').reset();
                // Re-populate with original values
                document.getElementById('firstName').value = '${userToUpdate.firstName}';
                document.getElementById('lastName').value = '${userToUpdate.lastName}';
                document.getElementById('username').value = '${userToUpdate.userName}';
                document.getElementById('email').value = '${userToUpdate.email}';
                document.getElementById('dob').value = '<fmt:formatDate value="${userToUpdate.dob}" pattern="yyyy-MM-dd"/>';
                document.getElementById('phoneNumber').value = '${userToUpdate.phoneNumber}';
            }
        }

        document.addEventListener('DOMContentLoaded', function() {
            // Initialize theme for update page
            if (window.themeManager) {
                window.themeManager.initForPage('admin');
            }
            
            // Add form validation feedback
            const form = document.getElementById('updateForm');
            const inputs = form.querySelectorAll('input[required]');
            
            inputs.forEach(input => {
                input.addEventListener('blur', function() {
                    if (this.checkValidity()) {
                        this.style.borderColor = 'var(--success-color)';
                    } else {
                        this.style.borderColor = 'var(--danger-color)';
                    }
                });
                
                input.addEventListener('input', function() {
                    if (this.style.borderColor === 'rgb(245, 101, 101)' || this.style.borderColor === 'var(--danger-color)') {
                        if (this.checkValidity()) {
                            this.style.borderColor = 'var(--success-color)';
                        }
                    }
                });
            });
            
            // Phone number formatting
            const phoneInput = document.getElementById('phoneNumber');
            phoneInput.addEventListener('input', function() {
                // Remove non-digits
                this.value = this.value.replace(/\D/g, '');
                // Limit to 10 digits
                if (this.value.length > 10) {
                    this.value = this.value.substring(0, 10);
                }
            });
            
            // Form submission confirmation
            form.addEventListener('submit', function(e) {
                if (!confirm('Are you sure you want to update this customer\'s information?')) {
                    e.preventDefault();
                }
            });
        });
    </script>
</body>
</html>