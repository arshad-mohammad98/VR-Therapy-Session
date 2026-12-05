/**
 * Shared client-side UI utilities for Virtual Reality Therapy Sessions:
 * - Responsive collapsible navbar toggle
 * - Active navigation highlighting
 * - Accessible inline form validation & submit loading states
 * - Reusable AJAX button loading helper
 * - Range slider label synchronization
 */
document.addEventListener('DOMContentLoaded', () => {
    // 1. Mobile / Tablet Navigation Drawer Toggle
    const navToggle = document.getElementById('navToggle');
    const navMenu = document.getElementById('navMenu');

    if (navToggle && navMenu) {
        navToggle.addEventListener('click', () => {
            const expanded = navToggle.getAttribute('aria-expanded') === 'true';
            navToggle.setAttribute('aria-expanded', String(!expanded));
            navMenu.classList.toggle('is-open', !expanded);
        });

        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && navMenu.classList.contains('is-open')) {
                navToggle.setAttribute('aria-expanded', 'false');
                navMenu.classList.remove('is-open');
                navToggle.focus();
            }
        });
    }

    // 2. Active Navigation Link Indicator
    const currentPath = window.location.pathname;
    document.querySelectorAll('.nav-links .nav-item').forEach(link => {
        const href = link.getAttribute('href');
        if (href && (currentPath === href || (href.length > 1 && currentPath.startsWith(href)))) {
            link.classList.add('active');
            link.setAttribute('aria-current', 'page');
        }
    });

    // 3. Quick Demo Account Auto-Fill on Login Page
    window.fillLogin = function(username, password) {
        const u = document.getElementById('username');
        const p = document.getElementById('password');
        if (u && p) {
            u.value = username;
            p.value = password;
            clearFieldError(u);
            clearFieldError(p);
            u.focus();
        }
    };

    // 4. Auto-sync Range Sliders with Display Badges
    document.querySelectorAll('input[type="range"]').forEach(slider => {
        const label = document.getElementById(slider.id + '-val');
        if (label) {
            slider.addEventListener('input', (e) => {
                label.textContent = e.target.value;
            });
        }
    });

    // 5. Accessible Inline Form Validation + Submit Loading State
    document.querySelectorAll('form[data-validate="true"]').forEach(form => {
        form.setAttribute('novalidate', 'novalidate');

        const controls = form.querySelectorAll('input, select, textarea');
        controls.forEach(ctrl => {
            ctrl.addEventListener('input', () => validateField(ctrl));
            ctrl.addEventListener('blur', () => validateField(ctrl));
        });

        form.addEventListener('submit', (e) => {
            let firstInvalid = null;
            controls.forEach(ctrl => {
                if (!validateField(ctrl) && !firstInvalid) {
                    firstInvalid = ctrl;
                }
            });

            if (firstInvalid) {
                e.preventDefault();
                firstInvalid.focus();
                return;
            }

            const submitBtn = form.querySelector('button[type="submit"]');
            if (submitBtn && !submitBtn.dataset.noLoading) {
                window.setButtonLoading(submitBtn, true, submitBtn.dataset.loadingText || 'Processing...');
            }
        });
    });
});

function getOrCreateErrorEl(field) {
    const errorId = field.id ? field.id + '-error' : null;
    let errEl = errorId ? document.getElementById(errorId) : null;
    if (!errEl && field.parentElement) {
        errEl = field.parentElement.querySelector('.field-error');
    }
    if (!errEl && field.parentElement) {
        errEl = document.createElement('div');
        errEl.className = 'field-error';
        errEl.setAttribute('role', 'alert');
        if (errorId) {
            errEl.id = errorId;
        }
        field.parentElement.appendChild(errEl);
    }
    if (errEl && errEl.id) {
        field.setAttribute('aria-describedby', errEl.id);
    }
    return errEl;
}

function clearFieldError(field) {
    field.classList.remove('is-invalid');
    field.removeAttribute('aria-invalid');
    const errEl = field.id ? document.getElementById(field.id + '-error')
        : (field.parentElement ? field.parentElement.querySelector('.field-error') : null);
    if (errEl) {
        errEl.textContent = '';
    }
}

function validateField(field) {
    if (field.disabled || field.type === 'hidden' || field.offsetParent === null) {
        return true;
    }

    const val = (field.value || '').trim();
    let msg = '';

    if (field.hasAttribute('required') && !val) {
        msg = field.dataset.errorRequired || 'This field is required.';
    } else if (val && field.type === 'email' && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(val)) {
        msg = 'Please enter a valid email address.';
    } else if (val && field.hasAttribute('minlength')) {
        const minLen = parseInt(field.getAttribute('minlength'), 10);
        if (val.length < minLen) {
            msg = `Must be at least ${minLen} characters.`;
        }
    } else if (val && field.type === 'number') {
        const num = Number(val);
        const minAttr = field.getAttribute('min');
        const maxAttr = field.getAttribute('max');
        if (Number.isNaN(num)) {
            msg = 'Please enter a valid number.';
        } else if (minAttr !== null && num < Number(minAttr)) {
            msg = `Value must be at least ${minAttr}.`;
        } else if (maxAttr !== null && num > Number(maxAttr)) {
            msg = `Value must be at most ${maxAttr}.`;
        }
    }

    if (msg) {
        field.classList.add('is-invalid');
        field.setAttribute('aria-invalid', 'true');
        const errEl = getOrCreateErrorEl(field);
        if (errEl) {
            errEl.textContent = msg;
        }
        return false;
    }

    clearFieldError(field);
    return true;
}

/**
 * Shared loading state helper for AJAX action buttons.
 *
 * @param {HTMLButtonElement} btn Target button element
 * @param {boolean} loading Whether loading state is active
 * @param {string} [loadingText] Optional label shown during async request
 */
window.setButtonLoading = function(btn, loading, loadingText) {
    if (!btn) return;
    if (loading) {
        if (!btn.dataset.originalHtml) {
            btn.dataset.originalHtml = btn.innerHTML;
        }
        btn.disabled = true;
        btn.classList.add('is-loading');
        btn.setAttribute('aria-busy', 'true');
        btn.innerHTML = '<span class="spinner" aria-hidden="true"></span> ' + (loadingText || 'Loading...');
    } else {
        btn.disabled = false;
        btn.classList.remove('is-loading');
        btn.removeAttribute('aria-busy');
        if (btn.dataset.originalHtml) {
            btn.innerHTML = btn.dataset.originalHtml;
        }
    }
};
