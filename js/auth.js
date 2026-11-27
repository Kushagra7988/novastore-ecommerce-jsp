/**
 * Authentication Form JavaScript Validation & Interaction
 * Handles Login and Register forms with real-time validation and feedback.
 */
document.addEventListener("DOMContentLoaded", function () {
    // Tab switching support
    const tabLogin = document.getElementById("pills-login-tab");
    const tabRegister = document.getElementById("pills-register-tab");

    // Check URL parameters to auto-switch tab if requested (e.g. ?tab=register)
    const urlParams = new URLSearchParams(window.location.search);
    if (urlParams.get("tab") === "register" && tabRegister) {
        const triggerEl = new bootstrap.Tab(tabRegister);
        triggerEl.show();
    }

    // Toggle password visibility
    document.querySelectorAll(".toggle-password").forEach(function (btn) {
        btn.addEventListener("click", function () {
            const input = this.parentElement.querySelector("input");
            const icon = this.querySelector("i");
            if (input.type === "password") {
                input.type = "text";
                icon.classList.remove("bi-eye");
                icon.classList.add("bi-eye-slash");
            } else {
                input.type = "password";
                icon.classList.remove("bi-eye-slash");
                icon.classList.add("bi-eye");
            }
        });
    });

    // -------------------------------------------------------------
    // Login Form Validation
    // -------------------------------------------------------------
    const loginForm = document.getElementById("loginForm");
    if (loginForm) {
        loginForm.addEventListener("submit", function (e) {
            let isValid = true;
            const usernameInput = document.getElementById("loginUsername");
            const passwordInput = document.getElementById("loginPassword");

            if (!usernameInput.value.trim()) {
                markInvalid(usernameInput, "Username or email is required.");
                isValid = false;
            } else {
                markValid(usernameInput);
            }

            if (!passwordInput.value) {
                markInvalid(passwordInput, "Password is required.");
                isValid = false;
            } else {
                markValid(passwordInput);
            }

            if (!isValid) {
                e.preventDefault();
                e.stopPropagation();
            } else {
                // Show loading indicator
                const submitBtn = loginForm.querySelector("button[type='submit']");
                submitBtn.disabled = true;
                submitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2" role="status"></span>Signing in...';
            }
        });
    }

    // -------------------------------------------------------------
    // Register Form Validation
    // -------------------------------------------------------------
    const registerForm = document.getElementById("registerForm");
    if (registerForm) {
        const regFullname = document.getElementById("regFullname");
        const regUsername = document.getElementById("regUsername");
        const regEmail = document.getElementById("regEmail");
        const regPassword = document.getElementById("regPassword");
        const regConfirmPassword = document.getElementById("regConfirmPassword");
        const regAgree = document.getElementById("regAgree");

        // Live check for password matching
        if (regConfirmPassword && regPassword) {
            regConfirmPassword.addEventListener("input", function () {
                if (regPassword.value && regConfirmPassword.value !== regPassword.value) {
                    markInvalid(regConfirmPassword, "Passwords do not match.");
                } else if (regConfirmPassword.value) {
                    markValid(regConfirmPassword);
                }
            });
        }

        registerForm.addEventListener("submit", function (e) {
            let isValid = true;

            // Full Name
            if (!regFullname.value.trim() || regFullname.value.trim().length < 2) {
                markInvalid(regFullname, "Please enter your full name (at least 2 characters).");
                isValid = false;
            } else {
                markValid(regFullname);
            }

            // Username
            const usernameRegex = /^[a-zA-Z0-9_]{3,20}$/;
            if (!usernameRegex.test(regUsername.value.trim())) {
                markInvalid(regUsername, "Username must be 3-20 characters long and contain only letters, numbers, and underscores.");
                isValid = false;
            } else {
                markValid(regUsername);
            }

            // Email
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailRegex.test(regEmail.value.trim())) {
                markInvalid(regEmail, "Please enter a valid email address.");
                isValid = false;
            } else {
                markValid(regEmail);
            }

            // Password (min 6 chars)
            if (!regPassword.value || regPassword.value.length < 6) {
                markInvalid(regPassword, "Password must be at least 6 characters long.");
                isValid = false;
            } else {
                markValid(regPassword);
            }

            // Confirm Password
            if (regPassword.value !== regConfirmPassword.value) {
                markInvalid(regConfirmPassword, "Passwords do not match.");
                isValid = false;
            } else {
                markValid(regConfirmPassword);
            }

            // Terms check
            if (regAgree && !regAgree.checked) {
                markInvalid(regAgree, "You must agree to the Terms & Conditions.");
                isValid = false;
            } else if (regAgree) {
                markValid(regAgree);
            }

            if (!isValid) {
                e.preventDefault();
                e.stopPropagation();
            } else {
                // Show loading state
                const submitBtn = registerForm.querySelector("button[type='submit']");
                submitBtn.disabled = true;
                submitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2" role="status"></span>Creating Account...';
            }
        });
    }

    // Helper functions for validation styling
    function markInvalid(element, message) {
        element.classList.remove("is-valid");
        element.classList.add("is-invalid");
        const feedback = element.parentElement.querySelector(".invalid-feedback") ||
                         element.closest(".mb-3")?.querySelector(".invalid-feedback");
        if (feedback) {
            feedback.textContent = message;
        }
    }

    function markValid(element) {
        element.classList.remove("is-invalid");
        element.classList.add("is-valid");
    }
});
