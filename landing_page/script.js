/**
 * SecureShield X - Marketing Landing Page Scripts
 * Interactive animations, tab switching, theme toggling, and stat counters.
 */

document.addEventListener('DOMContentLoaded', () => {
    initThemeToggle();
    initMobileMenu();
    initShowcaseTabs();
    initStatCounters();
    initDownloadBtnToast();
});

/* --------------------------------------------------------------------------
   1. Theme Mode Switcher (Dark / Light)
   -------------------------------------------------------------------------- */
function initThemeToggle() {
    const themeBtn = document.getElementById('themeToggleBtn');
    const htmlElem = document.documentElement;

    // Check cached theme or default to dark
    const savedTheme = localStorage.getItem('secureshieldx_theme') || 'dark';
    htmlElem.setAttribute('data-theme', savedTheme);

    if (themeBtn) {
        themeBtn.addEventListener('click', () => {
            const currentTheme = htmlElem.getAttribute('data-theme');
            const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
            htmlElem.setAttribute('data-theme', newTheme);
            localStorage.setItem('secureshieldx_theme', newTheme);
        });
    }
}

/* --------------------------------------------------------------------------
   2. Mobile Navigation Hamburger Menu
   -------------------------------------------------------------------------- */
function initMobileMenu() {
    const menuBtn = document.getElementById('mobileMenuBtn');
    const navLinks = document.getElementById('navLinks');

    if (menuBtn && navLinks) {
        menuBtn.addEventListener('click', () => {
            navLinks.classList.toggle('active');
            const icon = menuBtn.querySelector('i');
            if (navLinks.classList.contains('active')) {
                icon.className = 'fa-solid fa-xmark';
            } else {
                icon.className = 'fa-solid fa-bars';
            }
        });

        // Close menu on link click
        navLinks.querySelectorAll('a').forEach(link => {
            link.addEventListener('click', () => {
                navLinks.classList.remove('active');
                if (menuBtn.querySelector('i')) {
                    menuBtn.querySelector('i').className = 'fa-solid fa-bars';
                }
            });
        });
    }
}

/* --------------------------------------------------------------------------
   3. UI Showcase Tab Switcher
   -------------------------------------------------------------------------- */
function initShowcaseTabs() {
    const tabs = document.querySelectorAll('.showcase-tab');
    const contents = document.querySelectorAll('.showcase-content');

    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            const targetTab = tab.getAttribute('data-tab');

            tabs.forEach(t => t.classList.remove('active'));
            contents.forEach(c => c.classList.remove('active'));

            tab.classList.add('active');
            const activeContent = document.getElementById(targetTab);
            if (activeContent) {
                activeContent.classList.add('active');
            }
        });
    });
}

/* --------------------------------------------------------------------------
   4. Animated Stat Counters
   -------------------------------------------------------------------------- */
function initStatCounters() {
    const counters = document.querySelectorAll('.stat-number');
    let animated = false;

    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting && !animated) {
                animated = true;
                counters.forEach(counter => {
                    const target = parseFloat(counter.getAttribute('data-count'));
                    const duration = 2000;
                    const startTime = performance.now();

                    function updateCount(currentTime) {
                        const elapsed = currentTime - startTime;
                        const progress = Math.min(elapsed / duration, 1);
                        const currentVal = progress * target;

                        if (target % 1 !== 0) {
                            counter.innerText = currentVal.toFixed(1);
                        } else {
                            counter.innerText = Math.floor(currentVal);
                        }

                        if (progress < 1) {
                            requestAnimationFrame(updateCount);
                        } else {
                            counter.innerText = target;
                        }
                    }

                    requestAnimationFrame(updateCount);
                });
            }
        });
    }, { threshold: 0.5 });

    const statsSection = document.querySelector('.hero-stats');
    if (statsSection) {
        observer.observe(statsSection);
    }
}

/* --------------------------------------------------------------------------
   5. Download Button Toast & Contact Form Handler
   -------------------------------------------------------------------------- */
function initDownloadBtnToast() {
    const downloadBtns = [
        document.getElementById('mainDownloadBtn'),
        document.getElementById('navDownloadBtn')
    ];

    downloadBtns.forEach(btn => {
        if (btn) {
            btn.addEventListener('click', () => {
                showDownloadNotification();
            });
        }
    });
}

function showDownloadNotification() {
    const toast = document.createElement('div');
    toast.className = 'download-toast-popup';
    toast.innerHTML = `
        <div style="position: fixed; bottom: 30px; right: 30px; z-index: 9999; background: #00E676; color: #052B19; padding: 14px 24px; border-radius: 12px; font-weight: 700; display: flex; align-items: center; gap: 10px; box-shadow: 0 10px 30px rgba(0,230,118,0.4); animation: slideUp 0.3s ease;">
            <i class="fa-solid fa-circle-check" style="font-size: 20px;"></i>
            <span>Starting SecureShield X APK Download (v4.2 - 54 MB)...</span>
        </div>
    `;
    document.body.appendChild(toast);

    setTimeout(() => {
        toast.remove();
    }, 4000);
}

function handleFormSubmit() {
    const toast = document.getElementById('formSuccessToast');
    if (toast) {
        toast.style.display = 'block';
        document.getElementById('contactForm').reset();
        setTimeout(() => {
            toast.style.display = 'none';
        }, 5000);
    }
}
