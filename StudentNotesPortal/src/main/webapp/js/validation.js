/**
 * Client-side validation helper for Student Notes Sharing Portal.
 */

document.addEventListener("DOMContentLoaded", function () {
    // 1. Password Strength and Match Verification (Register Page)
    const registerForm = document.getElementById("registerForm");
    if (registerForm) {
        const passwordInput = document.getElementById("password");
        const confirmPasswordInput = document.getElementById("confirmPassword");
        const emailInput = document.getElementById("email");
        
        registerForm.addEventListener("submit", function (e) {
            let isValid = true;
            
            // Validate email format
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailRegex.test(emailInput.value.trim())) {
                showValidationError(emailInput, "Please enter a valid email address.");
                isValid = false;
            } else {
                clearValidationError(emailInput);
            }
            
            // Validate password length
            if (passwordInput.value.length < 6) {
                showValidationError(passwordInput, "Password must be at least 6 characters long.");
                isValid = false;
            } else {
                clearValidationError(passwordInput);
            }
            
            // Validate password match
            if (passwordInput.value !== confirmPasswordInput.value) {
                showValidationError(confirmPasswordInput, "Passwords do not match.");
                isValid = false;
            } else {
                clearValidationError(confirmPasswordInput);
            }
            
            if (!isValid) {
                e.preventDefault(); // Stop form submission
            }
        });
    }

    // 2. Client-side File Upload Validation (Upload Page)
    const uploadForm = document.getElementById("uploadForm");
    if (uploadForm) {
        const fileInput = document.getElementById("fileInput");
        const titleInput = document.getElementById("title");
        const subjectSelect = document.getElementById("subject");
        
        uploadForm.addEventListener("submit", function (e) {
            let isValid = true;
            
            // Title check
            if (titleInput.value.trim() === "") {
                showValidationError(titleInput, "Title is required.");
                isValid = false;
            } else {
                clearValidationError(titleInput);
            }
            
            // Subject check
            if (subjectSelect.value === "") {
                showValidationError(subjectSelect, "Please select a subject.");
                isValid = false;
            } else {
                clearValidationError(subjectSelect);
            }
            
            // File check
            const file = fileInput.files[0];
            if (!file) {
                showValidationError(fileInput, "Please choose a file to upload.");
                isValid = false;
            } else {
                // Check extension
                const allowedExtensions = ["pdf", "docx", "doc", "ppt", "pptx"];
                const fileName = file.name;
                const fileExt = fileName.substring(fileName.lastIndexOf('.') + 1).toLowerCase();
                
                if (!allowedExtensions.includes(fileExt)) {
                    showValidationError(fileInput, "Unsupported file format. Please upload PDF, DOC, DOCX, or PPT/PPTX files.");
                    isValid = false;
                } else if (file.size > 10 * 1024 * 1024) { // 10MB
                    showValidationError(fileInput, "File is too large. Maximum file size allowed is 10 MB.");
                    isValid = false;
                } else {
                    clearValidationError(fileInput);
                }
            }
            
            if (!isValid) {
                e.preventDefault();
            }
        });
    }
    
    // Helper function to display input feedback
    function showValidationError(element, message) {
        element.classList.add("is-invalid");
        let feedback = element.nextElementSibling;
        
        // If floating label is used, the sibling might be label. Let's look for feedback div
        let parent = element.parentElement;
        let existingFeedback = parent.querySelector(".invalid-feedback");
        
        if (existingFeedback) {
            existingFeedback.innerText = message;
        } else {
            let div = document.createElement("div");
            div.className = "invalid-feedback d-block";
            div.innerText = message;
            parent.appendChild(div);
        }
    }
    
    function clearValidationError(element) {
        element.classList.remove("is-invalid");
        let parent = element.parentElement;
        let existingFeedback = parent.querySelector(".invalid-feedback");
        if (existingFeedback) {
            existingFeedback.remove();
        }
    }
});

// Password Toggle Visibility
function togglePasswordVisibility(inputId, buttonId) {
    const input = document.getElementById(inputId);
    const button = document.getElementById(buttonId);
    if (input && button) {
        const icon = button.querySelector("i");
        if (input.type === "password") {
            input.type = "text";
            icon.classList.remove("fa-eye");
            icon.classList.add("fa-eye-slash");
        } else {
            input.type = "password";
            icon.classList.remove("fa-eye-slash");
            icon.classList.add("fa-eye");
        }
    }
}
