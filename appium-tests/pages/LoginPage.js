/**
 * Mobile Page Object: Login, Registration, OTP, Biometrics & Forgot Password
 */

const BasePage = require('./BasePage');

class LoginPage extends BasePage {
    constructor(driver, isIOS) {
        super(driver, isIOS);
        this.locators = {
            title: this.byText('Sign In / Account Setup'),
            returningTab: this.byText('Returning Login'),
            newUserTab: this.byText('New User / Sign Up'),
            mochiKitten: this.byText('Mochi Kitten'),
            shieldCat: this.byText('ShieldCat'),
            useEmailBtn: this.byText('Use Email'),
            usePhoneBtn: this.byText('Use Phone OTP'),
            guestBtn: this.byText('Continue as Guest'),
            loginSendOtpBtn: this.byText('Login • Send OTP'),
            emailLoginBtn: this.byText('Login to SecureShield X'),
            createAccountBtn: this.byText('Create Account & Send OTP'),
            autoFillOtpBtn: this.byText('Auto-fill Demo OTP'),
            verifyActivateBtn: this.byText('Verify & Activate Protection'),
            verifyCreateBtn: this.byText('Verify & Create Account'),
            biometricsPinBtn: this.byText('Biometrics / PIN'),
            resetPasswordBtn: this.byText('Reset Password'),
            sendResetEmailBtn: this.byText('Send Reset Email'),
            phoneInput: this.isIOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField"'
                : '//android.widget.EditText[contains(@hint, "10-digit") or contains(@text, "9876543210")]',
            fullNameInput: this.isIOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField" AND label CONTAINS "Full Name"'
                : '//android.widget.EditText[contains(@hint, "Aarav") or contains(@hint, "Full Name")]',
            emailInput: this.isIOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField" AND value CONTAINS "@"'
                : '//android.widget.EditText[contains(@text, "secureshield.io") or contains(@hint, "secureshield.io")]',
            passwordInput: this.isIOS
                ? '-ios predicate string:type == "XCUIElementTypeSecureTextField"'
                : '//android.widget.EditText[@password="true" or contains(@hint, "password")]'
        };
    }

    async loginWithPhoneOtp(phone = '9876543210') {
        await this.typeText(this.locators.phoneInput, phone);
        await this.tap(this.locators.loginSendOtpBtn);
        await this.tap(this.locators.autoFillOtpBtn);
        await this.tap(this.locators.verifyActivateBtn);
    }

    async continueAsGuest() {
        await this.tap(this.locators.guestBtn);
    }
}

module.exports = LoginPage;
