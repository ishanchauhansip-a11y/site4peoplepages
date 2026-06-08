/**
 * Site4People Universal Job Form Integration
 * Automatically intercepts submissions of form#jobForm and saves them directly to Google Sheets.
 */

(function () {
    // CONFIGURATION: Replace with your actual Google Apps Script Web App URL
    const GOOGLE_SCRIPT_URL = "https://script.google.com/macros/s/AKfycbxMSXV8pvvP8LaJPbAyRiz4nrdRJhz0OcWquTPQzRirE9Sqlyz7baepB2AF5I0Lh7PleQ/exec";

    document.addEventListener("DOMContentLoaded", () => {
        const oldForm = document.getElementById("jobForm");
        if (!oldForm) return;

        // Clone the form to clear all existing event listeners attached by inline scripts
        const form = oldForm.cloneNode(true);
        oldForm.parentNode.replaceChild(form, oldForm);

        // Auto-detect the input fields
        const nameField = form.querySelector("#name") || form.querySelector("input[name='name']") || form.querySelector("input[type='text']");
        const phoneField = form.querySelector("#phone") || form.querySelector("input[name='phone']") || form.querySelector("input[type='tel']");
        const emailField = form.querySelector("#email") || form.querySelector("input[name='email']") || form.querySelector("input[type='email']");
        const aboutField = form.querySelector("#about") || form.querySelector("textarea[name='about']") || form.querySelector("textarea");

        // Helper to dynamically build error messages if they don't exist in HTML
        function getOrCreateErrorElement(inputField, suffix) {
            if (!inputField) return null;
            let errEl = form.querySelector(`#${inputField.id}Error`) || document.getElementById(`${inputField.id}Error`);
            if (!errEl) {
                errEl = document.createElement("small");
                errEl.className = "error";
                errEl.style.color = "#fecaca";
                errEl.style.fontSize = "0.9rem";
                errEl.style.marginTop = "0.3rem";
                errEl.style.display = "none";
                inputField.parentNode.appendChild(errEl);
            }
            return errEl;
        }

        const nameError = getOrCreateErrorElement(nameField, "Error");
        const phoneError = getOrCreateErrorElement(phoneField, "Error");
        const emailError = getOrCreateErrorElement(emailField, "Error");
        const aboutError = getOrCreateErrorElement(aboutField, "Error");

        // Find or create the success message container
        let successMessage = form.querySelector("#successMessage") || document.getElementById("successMessage");
        if (!successMessage) {
            successMessage = document.createElement("div");
            successMessage.id = "successMessage";
            successMessage.className = "success";
            successMessage.style.display = "none";
            successMessage.style.marginTop = "1rem";
            successMessage.style.background = "rgba(34, 197, 94, 0.18)";
            successMessage.style.border = "1px solid rgba(34, 197, 94, 0.4)";
            successMessage.style.color = "#dcfce7";
            successMessage.style.padding = "1rem";
            successMessage.style.borderRadius = "12px";
            successMessage.textContent = "We'll be in touch soon! 🎉";
            form.appendChild(successMessage);
        }

        // Create a form-level error element for submission issues
        let formError = form.querySelector("#formError") || document.getElementById("formError");
        if (!formError) {
            formError = document.createElement("div");
            formError.id = "formError";
            formError.style.display = "none";
            formError.style.marginTop = "1rem";
            formError.style.background = "rgba(239, 68, 68, 0.15)";
            formError.style.border = "1px solid rgba(239, 68, 68, 0.4)";
            formError.style.color = "#fecaca";
            formError.style.padding = "1rem";
            formError.style.borderRadius = "12px";
            formError.style.textAlign = "center";
            formError.style.fontSize = "0.95rem";
            form.appendChild(formError);
        }

        // Show error message on UI
        function showError(el, msg) {
            if (el) {
                el.textContent = msg;
                el.style.display = "block";
            }
        }

        // Clear previous error and success messages
        function clearErrors() {
            [nameError, phoneError, emailError, aboutError].forEach(el => {
                if (el) {
                    el.textContent = "";
                    el.style.display = "none";
                }
            });
            if (formError) {
                formError.textContent = "";
                formError.style.display = "none";
            }
            if (successMessage) {
                successMessage.style.display = "none";
            }
        }

        // Form Submit Handler
        form.addEventListener("submit", async (e) => {
            e.preventDefault();
            clearErrors();

            let isValid = true;

            const nameVal = nameField ? nameField.value.trim() : "";
            const phoneVal = phoneField ? phoneField.value.trim() : "";
            const emailVal = emailField ? emailField.value.trim() : "";
            const aboutVal = aboutField ? aboutField.value.trim() : "";

            // 1. Name required validation
            if (nameField && !nameVal) {
                showError(nameError, "Please enter your full name.");
                isValid = false;
            }

            // 2. Mobile number exactly 10 digits validation
            if (phoneField && !/^[0-9]{10}$/.test(phoneVal)) {
                showError(phoneError, "Enter a valid 10-digit mobile number.");
                isValid = false;
            }

            // 3. Valid email validation
            if (emailField && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailVal)) {
                showError(emailError, "Please enter a valid email address.");
                isValid = false;
            }

            // 4. About minimum 10 characters validation
            if (aboutField && aboutVal.length < 10) {
                showError(aboutError, "Tell us about yourself (minimum 10 characters).");
                isValid = false;
            }

            if (!isValid) return;

            // Submit loading state
            const submitButton = form.querySelector("button[type='submit']") || form.querySelector("button");
            const originalButtonHTML = submitButton ? submitButton.innerHTML : "Send My Profile →";

            if (submitButton) {
                submitButton.disabled = true;
                submitButton.innerHTML = "Submitting...";
            }

            // Prepare details to submit
            const payload = {
                name: nameVal,
                phone: phoneVal,
                email: emailVal,
                about: aboutVal,
                pageTitle: document.title,
                pageUrl: window.location.href,
                timestamp: new Date().toISOString()
            };

            try {
                if (GOOGLE_SCRIPT_URL === "YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL") {
                    throw new Error("Google Apps Script URL is not configured. Please edit job-form.js and set the GOOGLE_SCRIPT_URL variable.");
                }

                // Send request as text/plain to completely avoid CORS preflight OPTIONS blocking
                const response = await fetch(GOOGLE_SCRIPT_URL, {
                    method: "POST",
                    mode: "cors",
                    headers: {
                        "Content-Type": "text/plain;charset=utf-8"
                    },
                    body: JSON.stringify(payload)
                });

                if (!response.ok) {
                    throw new Error(`HTTP error! status: ${response.status}`);
                }

                const result = await response.json();

                if (result.status === "success") {
                    // Show success message
                    if (successMessage) {
                        successMessage.textContent = "Application submitted successfully! 🎉";
                        successMessage.style.display = "block";
                    }

                    // Reset form fields
                    form.reset();

                    // Hide success message after 5 seconds
                    setTimeout(() => {
                        if (successMessage) {
                            successMessage.style.display = "none";
                        }
                    }, 5000);

                    // Track GA Event if setup
                    if (typeof gtag === "function") {
                        gtag("event", "form_submit", {
                            form_name: "job_application_form",
                            page_title: document.title,
                            page_url: window.location.href
                        });
                    }
                } else {
                    throw new Error(result.message || "Server rejected the submission.");
                }
            } catch (error) {
                console.error("Form Submission Error:", error);
                if (formError) {
                    formError.textContent = `Submission failed: ${error.message || "Please check your network and try again."}`;
                    formError.style.display = "block";
                }
            } finally {
                if (submitButton) {
                    submitButton.disabled = false;
                    submitButton.innerHTML = originalButtonHTML;
                }
            }
        });
    });
})();
