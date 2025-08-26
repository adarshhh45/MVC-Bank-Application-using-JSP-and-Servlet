package com.aurionpro.util;

import java.sql.Date;
import java.time.LocalDate;
import java.time.Period;
import java.util.regex.Pattern;

public class ValidationUtil {
    
    private static final String EMAIL_PATTERN = "^[A-Za-z0-9+_.-]+@([A-Za-z0-9.-]+\\.[A-Za-z]{2,})$";
    private static final String MOBILE_PATTERN = "^[6-9][0-9]{9}$";
    private static final String NAME_PATTERN = "^[A-Za-z\\s]+$";
    private static final String USERNAME_PATTERN = "^[a-zA-Z0-9_.-]+$";
    
    public static String validateFirstName(String firstName) {
        if (firstName == null || firstName.trim().length() < 2) {
            return "First name must be at least 2 characters long.";
        }
        if (firstName.trim().length() > 50) {
            return "First name cannot exceed 50 characters.";
        }
        if (!Pattern.matches(NAME_PATTERN, firstName.trim())) {
            return "First name can only contain letters and spaces.";
        }
        return null;
    }
    
   
    public static String validateLastName(String lastName) {
        if (lastName == null || lastName.trim().length() < 1) {
            return "Last name is required.";
        }
        if (lastName.trim().length() > 50) {
            return "Last name cannot exceed 50 characters.";
        }
        if (!Pattern.matches(NAME_PATTERN, lastName.trim())) {
            return "Last name can only contain letters and spaces.";
        }
        return null;
    }
    
 
    public static String validateUsername(String username) {
        if (username == null || username.trim().length() < 3) {
            return "Username must be at least 3 characters long.";
        }
        if (username.trim().length() > 50) {
            return "Username cannot exceed 50 characters.";
        }
        if (!Pattern.matches(USERNAME_PATTERN, username.trim())) {
            return "Username can only contain letters, numbers, dots, hyphens, and underscores.";
        }
        return null;
    }
    
    public static String validatePassword(String password) {
        if (password == null || password.length() < 6) {
            return "Password must be at least 6 characters long.";
        }
        if (password.length() > 100) {
            return "Password cannot exceed 100 characters.";
        }
        // Optional: Add complexity requirements
        if (!password.matches(".*[a-zA-Z].*")) {
            return "Password must contain at least one letter.";
        }
        return null;
    }
    
    public static String validateEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return "Email address is required.";
        }
        if (email.length() > 100) {
            return "Email cannot exceed 100 characters.";
        }
        if (!Pattern.matches(EMAIL_PATTERN, email.trim())) {
            return "Please enter a valid email address.";
        }
        return null;
    }
    
    public static String validateMobileNumber(String mobileNumber) {
        if (mobileNumber == null || mobileNumber.trim().isEmpty()) {
            return "Mobile number is required.";
        }
        if (!Pattern.matches(MOBILE_PATTERN, mobileNumber.trim())) {
            return "Please enter a valid 10-digit mobile number starting with 6, 7, 8, or 9.";
        }
        return null;
    }
    
    public static String validateDateOfBirth(Date dateOfBirth, int minimumAge) {
        if (dateOfBirth == null) {
            return "Date of birth is required.";
        }
        
        LocalDate birthDate = dateOfBirth.toLocalDate();
        LocalDate currentDate = LocalDate.now();
        
        if (birthDate.isAfter(currentDate)) {
            return "Date of birth cannot be in the future.";
        }
        
        Period age = Period.between(birthDate, currentDate);
        if (age.getYears() < minimumAge) {
            return "Customer must be at least " + minimumAge + " years old.";
        }
        
        if (age.getYears() > 120) {
            return "Please enter a valid date of birth.";
        }
        
        return null;
    }
    
    public static String validateAccountNumber(long accountNumber) {
        String accountStr = String.valueOf(accountNumber);
        if (accountStr.length() < 10 || accountStr.length() > 12) {
            return "Account number must be between 10-12 digits.";
        }
        return null;
    }
    
    public static String sanitizeString(String input) {
        return input == null ? "" : input.trim();
    }
    
    public static boolean isAlphabeticWithSpaces(String str) {
        return str != null && Pattern.matches(NAME_PATTERN, str.trim());
    }
    
    public static boolean isValidUsernameFormat(String username) {
        return username != null && Pattern.matches(USERNAME_PATTERN, username.trim());
    }
}