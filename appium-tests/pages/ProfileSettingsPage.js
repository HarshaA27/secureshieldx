/**
 * Mobile Page Object: User Profile, Settings, Permissions & Logout
 */

const BasePage = require('./BasePage');

class ProfileSettingsPage extends BasePage {
    constructor(driver, isIOS) {
        super(driver, isIOS);
        this.locators = {
            profileHeader: this.byText('User Profile & Identity'),
            guestUserLabel: this.byText('Guest User'),
            exitGuestBtn: this.byText('Exit Guest Mode'),
            logoutFullBtn: this.byText('Log Out of SecureShield X'),
            confirmLogoutBtn: this.byText('Logout'),
            settingsHeader: this.byText('Settings'),
            permissionsHeader: this.byText('Permission')
        };
    }

    async performLogout() {
        await this.scrollDown();
        if (await this.isVisible(this.locators.logoutFullBtn, 2500)) {
            await this.tap(this.locators.logoutFullBtn);
        } else {
            await this.tap(this.locators.exitGuestBtn);
        }
        await this.tap(this.locators.confirmLogoutBtn);
    }
}

module.exports = ProfileSettingsPage;
