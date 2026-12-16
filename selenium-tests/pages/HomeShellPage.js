/**
 * Selenium POM: Responsive Shell Sidebar, Home, AI Chat & Profile Screen
 */

const BasePage = require('./BasePage');

class HomeShellPage extends BasePage {
    constructor(driver) {
        super(driver);
        this.routes = {
            home: '/#/home',
            apps: '/#/apps',
            aiChat: '/#/ai-assistant',
            dashboard: '/#/dashboard',
            fraud: '/#/fraud-reporting',
            profile: '/#/account/profile',
            settings: '/#/settings'
        };
    }

    async navigateToHash(hash) {
        await this.driver.executeScript((h) => {
            window.location.hash = h;
        }, hash);
        await this.waitForRoute(hash.replace(/^#/, ''));
    }

    async verifyNoHorizontalOverflow() {
        return await this.driver.executeScript(
            () => document.documentElement.scrollWidth <= window.innerWidth
        );
    }
}

module.exports = HomeShellPage;
