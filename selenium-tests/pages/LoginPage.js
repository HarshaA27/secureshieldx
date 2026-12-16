/**
 * Selenium POM: Login, Registration, OTP, Biometrics & Forgot Password
 */

const BasePage = require('./BasePage');

class LoginPage extends BasePage {
    constructor(driver) {
        super(driver);
        this.locators = {
            phoneInput: { css: 'input[type="tel"], input[aria-label*="phone" i]' },
            emailInput: { css: 'input[aria-label="Email Address"]' },
            passwordInput: { css: 'input[aria-label="Password"], input[type="password"]' },
            fullNameInput: { css: 'input[aria-label="Full Name"]' },
            recoveryEmailInput: { css: 'input[aria-label="Recovery Email (Optional)"]' },
            pinInput: { css: 'input[aria-label*="Security PIN" i]' },
            forgotEmailInput: { css: 'input[type="text"], input[type="email"], input' }
        };
    }

    async signInWithEmail(email, password) {
        await this.clickSemanticButton('Use Email');
        await this.typeInput(this.locators.emailInput, email);
        await this.typeInput(this.locators.passwordInput, password);
        await this.clickSemanticButton('Login to SecureShield X');
    }

    async signInWithDemoPhoneOtp(phone = '9876543210') {
        await this.typeInput(this.locators.phoneInput, phone);
        await this.clickSemanticButton('Login • Send OTP');
        await this.waitForRoute('/register');
        await this.clickSemanticButton('Auto-fill Demo OTP (123456)');
        await this.clickSemanticButton('Verify & Activate Protection');
        await this.waitForRoute('/home');
    }

    async enterGuestMode() {
        await this.clickSemanticButton('Continue as Guest (Limited Preview)');
        await this.waitForRoute('/home');
    }
}

module.exports = LoginPage;
