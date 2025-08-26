/**
 * Enhanced Theme Manager for ISIS Bank Application
 */
class ThemeManager {
    constructor() {
        this.init();
    }

    init() {
        // Get saved theme or default to light
        const savedTheme = this.getSavedTheme();
        this.setTheme(savedTheme);
        this.createToggleButton();
        this.bindEvents();
    }

    getSavedTheme() {
        // Try to get from sessionStorage first, then fallback to memory
        try {
            return sessionStorage.getItem('isis-bank-theme') || 'light';
        } catch (e) {
            // Fallback to memory storage if sessionStorage is not available
            if (typeof window.currentTheme === 'undefined') {
                window.currentTheme = 'light';
            }
            return window.currentTheme;
        }
    }

    // Save theme to sessionStorage and memory
    saveTheme(theme) {
        try {
            sessionStorage.setItem('isis-bank-theme', theme);
        } catch (e) {
            // Fallback to memory storage
            window.currentTheme = theme;
        }
    }

    // Set theme on document
    setTheme(theme) {
        document.documentElement.setAttribute('data-theme', theme);
        this.updateToggleButton(theme);
        this.saveTheme(theme);
        
        // Update body background for smooth transition
        document.body.style.transition = 'background-color 0.3s ease';
    }

    // Toggle between themes
    toggleTheme() {
        const currentTheme = document.documentElement.getAttribute('data-theme') || 'light';
        const newTheme = currentTheme === 'light' ? 'dark' : 'light';
        this.setTheme(newTheme);
        
        // Add animation feedback
        this.animateToggle();
    }

    // Create toggle button
    createToggleButton() {
        // Check if button already exists
        if (document.getElementById('theme-toggle')) {
            return;
        }

        const button = document.createElement('button');
        button.id = 'theme-toggle';
        button.className = 'theme-toggle';
        button.setAttribute('aria-label', 'Toggle dark/light mode');
        button.setAttribute('title', 'Toggle Theme (Ctrl+Shift+L)');
        button.innerHTML = '<span class="icon">🌙</span>';
        
        // Insert after body loads
        if (document.body) {
            document.body.appendChild(button);
        } else {
            document.addEventListener('DOMContentLoaded', () => {
                document.body.appendChild(button);
            });
        }
    }

    // Update toggle button icon
    updateToggleButton(theme) {
        const button = document.getElementById('theme-toggle');
        if (button) {
            const icon = button.querySelector('.icon');
            if (icon) {
                icon.textContent = theme === 'dark' ? '☀️' : '🌙';
            }
            button.setAttribute('title', 
                theme === 'dark' ? 
                'Switch to Light Mode (Ctrl+Shift+L)' : 
                'Switch to Dark Mode (Ctrl+Shift+L)'
            );
        }
    }

    // Animation feedback for button click
    animateToggle() {
        const button = document.getElementById('theme-toggle');
        if (button) {
            button.style.transform = 'translateY(-3px) scale(0.9) rotate(180deg)';
            setTimeout(() => {
                button.style.transform = 'translateY(-3px) scale(1.1)';
            }, 150);
            setTimeout(() => {
                button.style.transform = '';
            }, 300);
        }
    }

    // Bind event listeners
    bindEvents() {
        // Toggle button click
        document.addEventListener('click', (e) => {
            if (e.target.closest('#theme-toggle')) {
                e.preventDefault();
                this.toggleTheme();
            }
        });

        // Keyboard shortcut: Ctrl+Shift+L (or Cmd+Shift+L on Mac)
        document.addEventListener('keydown', (e) => {
            if ((e.ctrlKey || e.metaKey) && e.shiftKey && e.key === 'L') {
                e.preventDefault();
                this.toggleTheme();
            }
        });

        // Optional: Listen for system theme changes
        if (window.matchMedia) {
            const mediaQuery = window.matchMedia('(prefers-color-scheme: dark)');
            mediaQuery.addListener((e) => {
                // Uncomment the next line if you want automatic system theme sync
                // this.setTheme(e.matches ? 'dark' : 'light');
            });
        }

        // Handle page navigation - maintain theme across pages
        window.addEventListener('beforeunload', () => {
            const currentTheme = this.getCurrentTheme();
            this.saveTheme(currentTheme);
        });
    }

    // Get current theme
    getCurrentTheme() {
        return document.documentElement.getAttribute('data-theme') || 'light';
    }

    // Public methods for external use
    switchTo(theme) {
        if (theme === 'light' || theme === 'dark') {
            this.setTheme(theme);
        }
    }

    // Initialize theme on specific pages
    initForPage(pageType) {
        console.log(`Theme initialized for ${pageType} page`);
        
        // Page-specific theme initialization if needed
        switch(pageType) {
            case 'login':
                // Any login-specific theme setup
                break;
            case 'admin':
                // Any admin-specific theme setup
                break;
            case 'customer':
                // Any customer-specific theme setup
                break;
            default:
                break;
        }
    }
}

// Initialize theme manager when DOM is ready
function initTheme(pageType = 'default') {
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', () => {
            if (!window.themeManager) {
                window.themeManager = new ThemeManager();
                window.themeManager.initForPage(pageType);
            }
        });
    } else {
        if (!window.themeManager) {
            window.themeManager = new ThemeManager();
            window.themeManager.initForPage(pageType);
        }
    }
}

// Global utility functions
window.setLightTheme = () => {
    if (window.themeManager) {
        window.themeManager.switchTo('light');
    }
};

window.setDarkTheme = () => {
    if (window.themeManager) {
        window.themeManager.switchTo('dark');
    }
};

window.toggleTheme = () => {
    if (window.themeManager) {
        window.themeManager.toggleTheme();
    }
};

// Auto-initialize for most pages
initTheme();