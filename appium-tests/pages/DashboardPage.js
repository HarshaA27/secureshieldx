/**
 * Mobile Page Object: Dashboard, Navigation, Search & Notifications
 */

const BasePage = require('./BasePage');

class DashboardPage extends BasePage {
    constructor(driver, isIOS) {
        super(driver, isIOS);
        this.locators = {
            navShield: this.byText('Shield'),
            navApps: this.byText('Apps'),
            navAiChat: this.byText('AI Chat'),
            navFraud: this.byText('Fraud'),
            navProfile: this.byText('Profile'),
            quickScanBtn: this.byText('Quick Scan'),
            fullScanBtn: this.byText('Full Scan'),
            notificationsBtn: this.byText('Notifications'),
            searchAppsInput: this.byText('Search apps')
        };
    }

    async openTab(tabName) {
        await this.tap(this.byText(tabName));
    }
}

module.exports = DashboardPage;
