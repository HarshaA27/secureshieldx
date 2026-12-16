/**
 * SecureShield X - Appium Mobile E2E Summary & 320 Detailed Test Cases Generator
 * Generates: appium-tests/appium_mobile_test_cases_summary_300.xlsx
 * Zero external npm dependencies (uses Node.js built-in fs, path, zlib).
 */

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

// ============================================================================
// 1. 320 UNIQUE MOBILE TEST CASE SPECIFICATIONS
// ============================================================================

function buildMobileTestCases() {
    const cases = [];
    let counter = 1;

    const add = ({
        module,
        title,
        description,
        preconditions = 'SecureShield X Android/iOS build installed; Appium 2.x UiAutomator2/XCUITest session active.',
        steps,
        testData,
        expected,
        priority = 'P1',
        severity = 'Medium',
        executionType = 'Automated Appium E2E',
        scriptRef = 'tests/app-e2e-tests.js',
        screenRoute = '/login',
        status = 'Ready for Execution',
        notes = 'Aligned with com.secureshieldx.secureshieldx'
    }) => {
        cases.push({
            id: `TC-MOB-${String(counter).padStart(3, '0')}`,
            module,
            title,
            description,
            preconditions,
            steps,
            testData,
            expected,
            priority,
            severity,
            executionType,
            scriptRef,
            screenRoute,
            status,
            notes
        });
        counter++;
    };

    // ------------------------------------------------------------------------
    // MODULE 1: Auth Portal, Cat Companions & Onboarding (35 Cases)
    // ------------------------------------------------------------------------
    const m1 = 'Auth Portal, Cat Companions & Onboarding';
    const m1Specs = [
        ['Cold launch APK to Sign In / Account Setup screen', 'Launch com.secureshieldx.secureshieldx and wait for MainActivity.', 'Cold start APK', 'App opens to "Sign In / Account Setup" without crash.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-001)'],
        ['Verify Mochi Kitten companion renders on initial Returning Login tab', 'Inspect AnimatedCatCompanion in Returning mode.', 'Default state', 'Mochi Kitten avatar and interactive speech bubble render.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-001)'],
        ['Switch to New User / Sign Up tab and display Walking ShieldCat', 'Tap "New User / Sign Up" mode button.', 'Tap New User tab', 'AnimatedSwitcher displays ShieldCat and Create New Shield Account.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-002)'],
        ['Verify "Take Interactive App Tour First" opens Onboarding carousel', 'Swipe down on New User form and tap tour button.', 'Tap Tour CTA', 'Navigates to /onboarding displaying "Welcome to SecureShield".', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-003)'],
        ['Advance Onboarding slides via "Next Step" and Skip to /login', 'Tap Next Step, verify Step 2, then tap Skip.', 'Tap Next -> Skip', 'Slide advances cleanly and Skip returns to /login.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-003)'],
        ['Swipe horizontally through all Onboarding slides via touch gesture', 'Perform horizontal W3C touch swipe across PageView.', 'Horizontal swipe', 'Slides transition smoothly and dot indicator width animates.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:336'],
        ['Verify "Previous" button appears on Onboarding slide 2+', 'Advance to slide 2 and inspect bottom action row.', 'Slide 2', '"Previous" outline button renders beside Next Step.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:451'],
        ['Verify "Get Started" CTA on final Onboarding slide routes to /login', 'Swipe to last onboarding slide and tap Get Started.', 'Final slide CTA', 'Routes cleanly to LoginScreen.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:468'],
        ['Verify Onboarding walking cat speech updates on each slide change', 'Observe AnimatedCatCompanion speech bubble per slide.', 'Slide 1..N', 'Speech updates with "Step X/N: <slide.title>".', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:332'],
        ['Verify Encrypted Identity Verification 256-bit banner on LoginScreen', 'Inspect security card below cat stage.', 'Banner Card', 'Displays "Encrypted Identity Verification" and "256-bit".', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:738'],
        ['Verify KittenAppFeatureGuide cycles 5 features on mobile tap', 'Tap Next feature arrow inside Kitten Guide card.', 'Tap Next feature', 'Cycles through Quick Scan, App Analysis, AI Cyber, Fraud, 55 Hub.', 'P1', 'Medium', 'Manual / Device QA', 'lib/core/widgets/animated_cat_guide.dart:42'],
        ['Verify KittenAppFeatureGuide "Try Feature" navigates to target tab', 'Tap feature try button while AI Cyber is active.', 'Tap Try Feature', 'Routes directly to /ai-assistant.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:773'],
        ['Verify KittenAppFeatureGuide hides when switching to New User tab', 'Switch from Returning Login to New User / Sign Up.', 'Mode toggle', 'KittenAppFeatureGuide disappears cleanly from tree.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:767'],
        ['Verify AppBar "Shield" quick action bypasses login to Home Dashboard', 'Tap Shield button in LoginScreen AppBar.', 'Tap Shield', 'Navigates immediately to /home.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:652'],
        ['Verify AppBar Back arrow on LoginScreen navigates to Onboarding', 'Tap AppBar Back button on LoginScreen.', 'Tap Back', 'Navigates to /onboarding.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:640'],
        ['Verify "Instant Demo Login & Explore App" enters /home immediately', 'Tap Instant Demo Login CTA on LoginScreen.', 'Tap Instant Demo', 'Navigates to HomeScreen with bottom NavigationBar.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> ensureLoggedInToHome()'],
        ['Verify Android soft keyboard dismisses cleanly via hideKeyboard()', 'Tap phone input then dismiss mobile keyboard.', 'IME dismiss', 'Keyboard closes without shifting bottom layout permanently.', 'P1', 'Medium', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> hideKeyboardIfVisible()'],
        ['Verify /splash route displays animated shield brand sequence', 'Navigate to /splash from 55 Hub.', 'Route /splash', 'SplashScreen animates smoothly and transitions.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1'],
        ['Verify /welcome route aliases OnboardingScreen properly', 'Navigate to /welcome via route.', 'Route /welcome', 'Onboarding slides render without error.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:269'],
        ['Verify AnimatedCatCompanion tap callback triggers cute reaction', 'Tap Mochi Kitten / ShieldCat canvas widget.', 'Tap cat widget', 'Animation responds without frame drop or gesture conflict.', 'P3', 'Low', 'Manual / Device QA', 'lib/core/widgets/animated_cat_guide.dart:105'],
        ['Verify Dark/Light theme toggle on LoginScreen preserves tab mode', 'Select New User tab then toggle theme in AppBar.', 'Theme toggle', 'New User tab and Walking ShieldCat stay selected.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:644'],
        ['Verify Dark/Light theme toggle on OnboardingScreen preserves slide', 'Navigate to slide 2 then toggle theme.', 'Slide 2 + Theme', 'Slide remains on Step 2 with updated surface colors.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:309'],
        ['Verify Create Account rejects empty Full Name with Snackbar', 'Leave Full Name blank, keep valid phone, tap Create Account.', 'Name: ""', 'Snackbar shows "Please enter your full name to create an account."', 'P0', 'Critical', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:549'],
        ['Verify Create Account accepts optional blank Recovery Email', 'Fill Full Name + Phone, leave Recovery Email blank, submit.', 'Name: "Aarav", Email: ""', 'Proceeds to /register Complete Account Setup.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:942'],
        ['Verify Create Account button disables and shows "Creating Account..."', 'Tap Create Account and observe button during async verification.', 'Submit tap', 'CircularProgressIndicator replaces icon and blocks double-tap.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:952'],
        ['Verify Onboarding highlight tags wrap cleanly on narrow Android screens', 'Check Wrap chips on 360dp width device.', '360dp width', 'Tag chips wrap into multiple rows without right-edge clipping.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:394'],
        ['Verify SafeArea respects notched status bars on Android & iOS', 'Inspect top AppBar and bottom buttons on notch devices.', 'Notch / Dynamic Island', 'No overlap with system status bar or gesture pill.', 'P1', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:323'],
        ['Verify Mochi Kitten guide handles rapid Next/Prev taps without index error', 'Tap Next feature 10 times and Previous feature 10 times rapidly.', 'Rapid taps', 'Index wraps modulo feature list length without RangeError.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:771'],
        ['Verify Android hardware Back button behavior on LoginScreen', 'Press Android physical/nav Back button on /login.', 'Android KEYCODE_BACK', 'Handled gracefully without crash.', 'P1', 'Medium', 'Manual / Device QA', 'Android System Back'],
        ['Verify iOS swipe-back gesture behavior from OnboardingScreen', 'Swipe from left screen edge on iOS.', 'iOS Edge Swipe', 'Transitions or remains stable without frozen navigation.', 'P2', 'Medium', 'Manual / Device QA', 'iOS Navigation'],
        ['Verify Full Name field capitalizes words automatically on mobile IME', 'Focus Full Name input and type "aarav sharma".', 'TextCapitalization.words', 'Mobile keyboard shifts to word capitalization.', 'P3', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:930'],
        ['Verify Recovery Email field triggers email keyboard layout on Android/iOS', 'Focus Recovery Email input.', 'TextInputType.emailAddress', 'Soft keyboard displays "@" and ".com" keys.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:940'],
        ['Verify mode switcher gradient and icon colors update on selection', 'Compare Returning vs New User button visual states.', 'Tab comparison', 'Selected tab renders white label over accent gradient.', 'P3', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1051'],
        ['Verify Flutter Semantics labels expose all Login buttons to UiAutomator2', 'Dump UI hierarchy via Appium driver.getPageSource().', 'getPageSource()', 'Accessibility nodes appear for tabs, inputs, and CTAs.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> AppShieldPage'],
        ['Verify LoginScreen scroll performance stays smooth (60fps) with Cat animation', 'Scroll up and down while AnimatedCatCompanion ticks.', 'Scroll + Animation', 'Zero UI jank or dropped frames during scroll.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:658']
    ];
    m1Specs.forEach((s) => add({
        module: m1,
        title: s[0],
        description: s[1],
        steps: '1. Launch SecureShield X mobile app\n2. Perform interaction on Login / Onboarding screen\n3. Assert UI semantics and navigation state',
        testData: s[2],
        expected: s[3],
        priority: s[4],
        severity: s[5],
        executionType: s[6],
        scriptRef: s[7],
        screenRoute: '/login | /onboarding'
    }));

    // ------------------------------------------------------------------------
    // MODULE 2: Phone OTP, Email Login & Biometric PIN (35 Cases)
    // ------------------------------------------------------------------------
    const m2 = 'Phone OTP, Email Login & Biometric PIN';
    const m2Specs = [
        ['Authenticate via Returning Phone OTP and Auto-fill Demo OTP 123456', 'Enter 9876543210, tap Send OTP, tap Auto-fill, tap Verify.', '9876543210 + 123456', 'Routes through /register to Home Dashboard.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 1 (TC-MOB-004)'],
        ['Select US (+1) country code from mobile DropdownButton', 'Tap +91 dropdown and pick +1.', '+1', 'Dropdown displays 🇺🇸 +1 and prefixes phone payload.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:996'],
        ['Select UK (+44) country code from mobile DropdownButton', 'Tap country dropdown and pick +44.', '+44', 'Dropdown displays 🇬🇧 +44 and prefixes phone payload.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:998'],
        ['Reject empty mobile number with native Snackbar warning', 'Clear 9876543210 and tap Send Verification Code.', '""', 'Snackbar shows "Please enter a valid mobile number."', 'P0', 'Critical', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:542'],
        ['Reject 5-digit mobile number (< 6 boundary)', 'Type "12345" and tap Send Verification Code.', '"12345"', 'Snackbar shows "Please enter a valid mobile number."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:542'],
        ['Strip spaces inside typed mobile number "98765 43210"', 'Enter number with space and submit.', '"98765 43210"', 'RegExp strips whitespace cleanly before verification.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:541'],
        ['Verify "Use Email" switches Returning Login to Email + Password', 'Tap "Use Email" button.', 'Tap Use Email', 'Email Address and Password fields appear.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:827'],
        ['Verify "Use Phone OTP" switches back from Email Login', 'Tap "Use Phone OTP" while in Email mode.', 'Tap Use Phone OTP', 'Country picker and phone input restore.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:828'],
        ['Reject invalid email without "@" on Email Login', 'Enter "bad_email" and valid password, tap Login.', '"bad_email"', 'Snackbar displays "Please enter a valid email address."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:608'],
        ['Reject password < 4 characters on Email Login', 'Enter valid email and "123", tap Login.', 'Pass: "123"', 'Snackbar displays "Please enter a valid password (min 4 characters)."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:614'],
        ['Sign in with valid Email + Password and verify Mochi welcome snackbar', 'Enter alex.vance@secureshield.io + Shield@2026 and submit.', 'Valid credentials', 'Displays welcome snackbar and navigates to /home.', 'P0', 'Critical', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:622'],
        ['Toggle Password eye icon to reveal and re-hide password text', 'Tap suffix visibility IconButton twice.', 'Tap eye icon x2', 'Password switches between masked and plaintext.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:878'],
        ['Verify 6-digit OTP auto-focus advances across boxes on mobile keypad', 'Tap box 1 and type 6 digits one by one.', '1-2-3-4-5-6', 'Focus advances automatically from box 1 to box 6.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1290'],
        ['Verify Backspace in empty OTP box shifts focus to previous box', 'Clear box 4 and observe focus node.', 'Backspace', 'Focus returns to box 3.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1292'],
        ['Reject incomplete 4-digit OTP on Verify tap', 'Enter 4 digits only and tap Verify & Activate Protection.', '"1234"', 'Snackbar shows "Please enter full 6-digit OTP code."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1173'],
        ['Verify 45-second OTP countdown timer ticks down in real time', 'Observe "Resend OTP in 0:45" for 5 seconds.', '45s timer', 'Timer decrements smoothly (0:45 -> 0:40).', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1342'],
        ['Verify "Resend Now" button appears at 0:00 and resets timer', 'Wait 45s until timer expires and tap Resend Now.', 'Tap Resend Now', 'Resets timer to 0:45 and displays "Resent verification OTP SMS."', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1348'],
        ['Verify OTP screen displays "Complete Account Setup" for New Users', 'Register as New User and inspect /register AppBar.', 'isNewUser=true', 'Shows "Complete Account Setup" and "Verify & Create Account".', 'P1', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1228'],
        ['Verify Biometrics / PIN quick action opens Biometric Shield Unlock', 'Tap "Biometrics / PIN" on LoginScreen.', 'Tap Biometrics/PIN', 'Routes to /auth-pin-biometrics with Sentinel Cat.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:784'],
        ['Verify "Authenticate with Fingerprint" unlocks to /home', 'Tap primary Fingerprint button on Biometric screen.', 'Tap Fingerprint', 'Routes directly to HomeScreen.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1499'],
        ['Toggle "Enter 6-Digit Security PIN" keypad and validate < 4 digits', 'Tap Enter PIN, enter "12", tap Unlock with PIN.', 'PIN: "12"', 'Snackbar displays "Please enter at least a 4-digit PIN."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1410'],
        ['Unlock Biometric Shield using valid 4-digit PIN ("4829")', 'Enter "4829" in PIN field and tap Unlock with PIN.', 'PIN: "4829"', 'Routes cleanly to HomeScreen.', 'P0', 'Critical', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1416'],
        ['Enforce maxLength=6 and masked input on Security PIN field', 'Type 8 digits into PIN field.', '"12345678"', 'Input caps at 6 masked digits.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1481'],
        ['Tap "Use Account Password Instead" returns from Biometric to /login', 'Tap outline return button on Biometric screen.', 'Tap return CTA', 'Navigates back to LoginScreen.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1514'],
        ['Tap "Reset Password" opens ForgotPasswordScreen (/forgot-password)', 'Tap "Reset Password" on LoginScreen.', 'Tap Reset Password', 'Opens "Reset Security PIN" with Sentinel Cat.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:794'],
        ['Reject invalid email on ForgotPasswordScreen', 'Enter "bad" and tap Send Reset Email.', '"bad"', 'Snackbar displays "Please enter a valid registered email address."', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1548'],
        ['Send valid password reset email and return to /login', 'Enter "alex.vance@secureshield.io" and tap Send Reset Email.', 'Valid email', 'Shows "Password reset token sent..." and navigates to /login.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1560'],
        ['Verify Phone TextInputType.phone opens numeric keypad on Android/iOS', 'Tap phone TextField on mobile device.', 'Focus phone input', 'OS opens numeric dialer keypad.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1010'],
        ['Verify OTP boxes open numeric-only keyboard on mobile device', 'Tap OTP box 1 on Android/iOS.', 'Focus OTP box', 'OS opens numeric keypad with digitsOnly filter.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1285'],
        ['Verify Firebase fallback triggers smoothly in offline/emulator mode', 'Run OTP request without Play Services / Firebase phone auth.', 'Offline emulator', 'AuthService falls back to dummy/demo verification ID without crash.', 'P0', 'High', 'Automated Appium E2E', 'lib/core/services/auth_service.dart:30'],
        ['Verify PIN keypad toggle hides when tapping "Hide PIN Keypad"', 'Tap PIN toggle button twice.', 'Toggle x2', 'PIN TextField collapses smoothly.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1507'],
        ['Verify OTP verification loading spinner blocks duplicate taps', 'Tap Verify & Activate Protection and tap again immediately.', 'Double tap', '_isVerifying disables button during verification.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1377'],
        ['Verify Reset Password button shows "Sending Reset Email..." state', 'Tap Send Reset Email and inspect 350ms loading text.', 'Tap Send Reset', 'Button updates label and disables while _isSending is true.', 'P2', 'Low', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1620'],
        ['Verify Back arrow on /register returns cleanly to /login without timer leak', 'Enter /register then tap Back immediately.', 'Back on /register', 'Timer cancels in dispose() and returns to /login.', 'P1', 'High', 'Manual / Device QA', 'lib/screens/onboarding_auth_screens.dart:1209'],
        ['Verify /register OTP digits survive screen rotation (Portrait <-> Landscape)', 'Enter 3 OTP digits and rotate device.', 'Orientation change', 'Entered digits remain populated.', 'P2', 'Medium', 'Manual / Device QA', 'Device Orientation']
    ];
    m2Specs.forEach((s) => add({
        module: m2,
        title: s[0],
        description: s[1],
        steps: '1. Open Login/Auth screen on mobile device\n2. Enter credentials or tap auth controls\n3. Assert snackbar, OTP flow, or Home navigation',
        testData: s[2],
        expected: s[3],
        priority: s[4],
        severity: s[5],
        executionType: s[6],
        scriptRef: s[7],
        screenRoute: '/login | /register | /auth-pin-biometrics | /forgot-password'
    }));

    // ------------------------------------------------------------------------
    // MODULE 3: Home Dashboard & Quick/Full Virus Scan (35 Cases)
    // ------------------------------------------------------------------------
    const m3 = 'Home Dashboard & Quick/Full Virus Scan';
    for (let i = 1; i <= 35; i++) {
        const specs = [
            ['Verify HomeScreen renders "SecureShield X" title and "2026 AI Mobile Security Engine" subtitle', 'Inspect Home AppBar after login.', 'Home Load', 'Title and subtitle display cleanly.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 2 (TC-MOB-005)'],
            ['Verify circular /100 Security Score badge displays numeric rating', 'Inspect Device Protection Rating hero card.', 'Score Circle', 'Displays score /100 and threat summary text.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 2 (TC-MOB-005)'],
            ['Verify "Quick Scan (15s)" button initiates live device/app scan', 'Tap "Quick Scan (15s)" on HomeScreen.', 'Tap Quick Scan', 'Routes to /scan-progress and executes real/simulated scan.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 2 (TC-MOB-006)'],
            ['Verify Light/Dark theme toggle icon in Home AppBar works cleanly', 'Tap theme toggle IconButton on HomeScreen.', 'Tap Theme Icon', 'Theme switches immediately while keeping dashboard state.', 'P1', 'Medium', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 2 (TC-MOB-007)'],
            ['Verify "Scan Results" button navigates to /scan-results', 'Tap "Scan Results" outline button.', 'Tap Scan Results', 'Opens ScanResultsScreen with categorized threat summary.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/home_scanning_screens.dart:194'],
            ['Verify AppBar Profile icon navigates to User Profile & Identity', 'Tap account_circle icon in Home AppBar.', 'Tap Profile Icon', 'Routes to /account/profile.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/home_scanning_screens.dart:57'],
            ['Verify AppBar Notifications bell shows unread badge count', 'Inspect notifications icon when unreadAlertsCount > 0.', 'Unread > 0', 'Badge renders numeric unread count and opens /notifications.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/home_scanning_screens.dart:62'],
            ['Verify Critical-Risk Networks card displays Network Harm Score /100', 'Inspect Network Alert card on HomeScreen.', 'Network Card', 'Displays critical network count and Network Harm Score.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 4 (TC-MOB-011)'],
            ['Verify High Risk Threat Warning banner displays topThreat and "Resolve" CTA', 'Inspect warning card when topThreat != null.', 'Top threat active', 'Shows app name, threat description, and Resolve button.', 'P1', 'High', 'Manual / Device QA', 'lib/screens/home_scanning_screens.dart:261'],
            ['Verify tapping "Resolve" on topThreat opens AppDetailsScreen', 'Tap Resolve on top threat warning banner.', 'Tap Resolve', 'Navigates to /apps/details with topThreat model.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/home_scanning_screens.dart:294']
        ];
        if (i <= specs.length) {
            const s = specs[i - 1];
            add({
                module: m3,
                title: s[0],
                description: s[1],
                steps: '1. Log in to HomeScreen (/home)\n2. Locate target dashboard card or scan button\n3. Tap/inspect and verify expected result',
                testData: s[2],
                expected: s[3],
                priority: s[4],
                severity: s[5],
                executionType: s[6],
                scriptRef: s[7],
                screenRoute: '/home | /scan-progress | /scan-results'
            });
        } else {
            const hubCards = ['App Analysis', 'Permission Guard', 'AI Cyber Assistant', 'Cyber Fraud Portal'];
            const extraTitles = [
                `Verify Security Management Hub "${hubCards[i % 4]}" card routes properly`,
                `Verify Quick Scan progress ring advances from 0% to 100% smoothly`,
                `Verify Full Deep Scan (/full-scan) audits system & user packages`,
                `Verify Scheduled Scans (/scheduled-scans) persists daily/weekly toggle`,
                `Verify Scan Results updates Home Security Score after quarantine`,
                `Verify Firestore scan history stream falls back cleanly when offline`,
                `Verify RiskBadge color changes from Critical/High to Safe when threats resolved`
            ];
            const t = extraTitles[(i - 11) % extraTitles.length];
            add({
                module: m3,
                title: `${t} (Case ${i})`,
                description: `Validate mobile scanning & dashboard state transition scenario #${i} on Android/iOS.`,
                steps: '1. Ensure logged in at /home\n2. Trigger scan or hub card action\n3. Verify scan state, score update, or route',
                testData: `Scan/Dashboard Scenario #${i}`,
                expected: 'Dashboard and scan engine update accurately without UI freeze.',
                priority: i % 3 === 0 ? 'P0' : 'P1',
                severity: 'Medium',
                executionType: 'Manual / Device QA',
                scriptRef: 'lib/screens/home_scanning_screens.dart',
                screenRoute: '/home'
            });
        }
    }

    // ------------------------------------------------------------------------
    // MODULE 4: Installed App Inventory & Camera/Launchable Filter (35 Cases)
    // ------------------------------------------------------------------------
    const m4 = 'Installed App Inventory & Camera/Launchable Filter';
    const m4Base = [
        ['Open "Apps" bottom tab and verify "Installed App Inventory" loads', 'Tap Apps tab in NavigationBar.', 'Tap Apps', 'AppsOverviewScreen displays monitored app count and list.', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 3 (TC-MOB-008)'],
        ['Filter app list using "Critical" RiskLevel ChoiceChip', 'Tap "Critical (...)" chip in horizontal chip row.', 'Chip: Critical', 'List filters exclusively to RiskLevel.critical apps.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 3 (TC-MOB-009)'],
        ['Filter app list using "Harmful Net" FilterChip', 'Tap "Harmful Net (...)" chip.', 'Chip: Harmful Net', 'Shows only apps where hasHarmfulNetworkBehavior is true.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 3 (TC-MOB-009)'],
        ['Search installed apps by name, package, or category', 'Type "Flashlight" into Search bar.', 'Query: "Flashlight"', 'List filters dynamically to matching apps.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 3 (TC-MOB-010)'],
        ['Verify "User & Camera Apps" chip prioritizes launchable & camera apps on real Android', 'Inspect default _onlyLaunchableApps=true on live Android scan.', 'isLiveDevice=true', 'Launchable user apps and camera apps appear first; background packages hidden until unchecked.', 'P0', 'Critical', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:69-72'],
        ['Toggle off "User & Camera Apps" chip to reveal all device packages', 'Tap "User & Camera Apps" FilterChip to deselect.', '_onlyLaunchableApps=false', 'Full device package inventory including background/system packages displays.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:200'],
        ['Toggle "Hide System" FilterChip to exclude system apps', 'Tap "Hide System" chip.', '_hideSystemApps=true', 'All apps with isSystemApp=true are hidden.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:191'],
        ['Clear search input via suffix clear IconButton', 'Enter search query then tap X clear button.', 'Tap Clear Icon', '_searchQuery resets to "" and full filtered list restores.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:113'],
        ['Tap "Rescan Device Packages" AppBar refresh button', 'Tap refresh icon in AppsOverviewScreen AppBar.', 'Tap Refresh', 'Calls AppScannerService().scanInstalledApps(forceRefresh: true).', 'P0', 'High', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:89'],
        ['Tap "Permission Sentinel" AppBar button to open /apps/permissions', 'Tap admin_panel_settings icon in AppBar.', 'Tap Sentinel Icon', 'Routes to PermissionManagerScreen.', 'P1', 'High', 'Manual / Device QA', 'lib/screens/app_analysis_screens.dart:94']
    ];
    for (let i = 1; i <= 35; i++) {
        if (i <= m4Base.length) {
            const s = m4Base[i - 1];
            add({
                module: m4,
                title: s[0],
                description: s[1],
                steps: '1. Navigate to Apps tab (/apps)\n2. Interact with search bar, filter chips, or AppBar action\n3. Assert filtered app inventory and counts',
                testData: s[2],
                expected: s[3],
                priority: s[4],
                severity: s[5],
                executionType: s[6],
                scriptRef: s[7],
                screenRoute: '/apps'
            });
        } else {
            const chips = ['High Risk', 'Medium', 'Safe', 'All Apps'];
            add({
                module: m4,
                title: `Verify "${chips[i % 4]}" filter & live package heuristic sorting (Case ${i})`,
                description: `Test combined search + ${chips[i % 4]} chip filtering and risk badge accuracy on mobile.`,
                steps: '1. Open Apps tab\n2. Apply risk chip + search filter\n3. Verify matching apps, empty-state handling, and tap-to-details',
                testData: `Filter=${chips[i % 4]}, Case=${i}`,
                expected: 'Inventory updates instantaneously with accurate counts and zero lag.',
                priority: i % 4 === 0 ? 'P0' : 'P1',
                severity: 'Medium',
                executionType: 'Manual / Device QA',
                scriptRef: 'lib/screens/app_analysis_screens.dart',
                screenRoute: '/apps'
            });
        }
    }

    // ------------------------------------------------------------------------
    // MODULE 5: Permission Sentinel, Quarantine & App Details (30 Cases)
    // ------------------------------------------------------------------------
    const m5 = 'Permission Sentinel, Quarantine & App Details';
    const m5Topics = [
        'Inspect App Details risk score, permissions & AI risk explanation',
        'Quarantine critical-risk app and verify QuarantineService persistence',
        'Restore quarantined app from App Quarantine (/apps/quarantine)',
        'Audit Camera/Mic/Location/SMS permissions in Permission Sentinel',
        'Inspect live background behavior spikes in Behavior Tracker',
        'Compare two apps side-by-side in App Comparison (/apps/comparison)',
        'Launch Uninstaller Assistant for flagged risky package',
        'Inspect App Privacy Scorecard grades & tracker count',
        'Verify native Android QUERY_ALL_PACKAGES app metadata extraction',
        'Verify cleartext HTTP traffic flag displays network warning badge'
    ];
    for (let i = 0; i < 30; i++) {
        const topic = m5Topics[i % m5Topics.length];
        add({
            module: m5,
            title: `${topic} (Scenario ${Math.floor(i / 10) + 1})`,
            description: `Verify ${topic.toLowerCase()} inside App Analysis sub-screens on mobile.`,
            steps: '1. Open Apps tab and select an app\n2. Navigate to App Details / Permission Guard / Quarantine\n3. Trigger action and verify state persistence',
            testData: `App Analysis Scenario #${i + 1}`,
            expected: 'Sub-screen renders real/mock package telemetry accurately and persists state.',
            priority: i < 10 ? 'P0' : 'P1',
            severity: i < 10 ? 'High' : 'Medium',
            executionType: 'Manual / Device QA',
            scriptRef: 'lib/screens/app_analysis_screens.dart',
            screenRoute: '/apps/*'
        });
    }

    // ------------------------------------------------------------------------
    // MODULE 6: Wi-Fi & Network Security Monitor (Android Scan) (35 Cases)
    // ------------------------------------------------------------------------
    const m6 = 'Wi-Fi & Network Security Monitor (Android Scan)';
    const m6Base = [
        ['Open Wi-Fi & Network Monitor from Home Network Alert card', 'Tap Network Alert card on HomeScreen.', 'Tap Network Card', 'Navigates to /dashboard/network-security showing "Wi-Fi & Network Monitor".', 'P0', 'Critical', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 4 (TC-MOB-011)'],
        ['Trigger "Re-audit Networks" refresh and verify "Open Wi-Fi & Network Settings" CTA', 'Tap refresh icon in NetworkSecurityScreen AppBar.', 'Tap Re-audit', 'Re-runs NetworkSecurityService().auditNetworks() and shows settings button.', 'P0', 'High', 'Automated Appium E2E', 'tests/app-e2e-tests.js -> Suite 4 (TC-MOB-012)'],
        ['Verify active SSID, transport type, local IP, VPN, and Private DNS posture card', 'Inspect top Posture Card on NetworkSecurityScreen.', 'Active Connection', 'Displays SSID, local IP, VPN Active/Off, Private DNS On/Off, Harm Score /100.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/dashboard_analytics_screens.dart:1158'],
        ['Verify Android nearby Wi-Fi scan permission card when Location/Wi-Fi denied', 'Deny NEARBY_WIFI_DEVICES / Location and open Network Monitor.', 'Permission Denied', 'Displays permission prompt card to grant Wi-Fi / Location scan access.', 'P0', 'High', 'Manual / Device QA', 'lib/screens/dashboard_analytics_screens.dart:1193'],
        ['Verify real nearby Wi-Fi networks list renders when Android permissions granted', 'Grant Location & Nearby Wi-Fi permissions on Android 13/14 device.', 'Permission Granted', 'Nearby scanned SSIDs render with security type (Open/WEP/WPA2/WPA3) & risk badges.', 'P0', 'Critical', 'Manual / Device QA', 'lib/core/services/network_security_service.dart'],
        ['Flag Open / Unencrypted nearby Wi-Fi network as Critical Harm', 'Scan nearby open Wi-Fi hotspot without encryption.', 'Open Wi-Fi', 'Highlighted with Critical risk badge and Evil-Twin/MITM warning.', 'P0', 'Critical', 'Manual / Device QA', 'lib/core/services/network_security_service.dart'],
        ['Verify "Open Wi-Fi & Network Settings" launches Android native Wi-Fi settings', 'Tap "Open Wi-Fi & Network Settings" button.', 'Tap Settings CTA', 'Platform channel opens Android Settings.ACTION_WIFI_SETTINGS.', 'P1', 'High', 'Manual / Device QA', 'lib/screens/dashboard_analytics_screens.dart:1185'],
        ['Verify Harmful Network Apps list sorts by descending networkRiskScore', 'Inspect apps with hasHarmfulNetworkBehavior on Network Monitor.', 'Sort order', 'Highest networkRiskScore apps appear at top of section.', 'P1', 'Medium', 'Manual / Device QA', 'lib/screens/dashboard_analytics_screens.dart:1105']
    ];
    for (let i = 1; i <= 35; i++) {
        if (i <= m6Base.length) {
            const s = m6Base[i - 1];
            add({
                module: m6,
                title: s[0],
                description: s[1],
                steps: '1. Navigate to /dashboard/network-security\n2. Trigger Wi-Fi audit or permission action\n3. Verify network posture, nearby SSIDs, and harmful sockets',
                testData: s[2],
                expected: s[3],
                priority: s[4],
                severity: s[5],
                executionType: s[6],
                scriptRef: s[7],
                screenRoute: '/dashboard/network-security'
            });
        } else {
            const netTopics = [
                'Verify DNS resolver list & HTTP Proxy detection displays in monospace card',
                'Verify VPN active state reduces overall network harm score appropriately',
                'Verify Private DNS (DoT) active badge detection on Android 9+',
                'Verify Wi-Fi signal strength (dBm / RSSI) & channel band rendering',
                'Verify captive portal / public Wi-Fi warning alert triggers on open SSID',
                'Verify Location Services disabled prompt guides user to Android Location settings'
            ];
            add({
                module: m6,
                title: `${netTopics[(i - 9) % netTopics.length]} (Case ${i})`,
                description: `Validate Android/iOS network audit & nearby Wi-Fi scanner edge case #${i}.`,
                steps: '1. Open Wi-Fi & Network Monitor\n2. Inspect audit card or toggle OS network state\n3. Re-audit and verify UI updates',
                testData: `Network Audit Case #${i}`,
                expected: 'NetworkSecurityService updates UI metrics accurately without timeout.',
                priority: i % 3 === 0 ? 'P0' : 'P1',
                severity: 'High',
                executionType: 'Manual / Device QA',
                scriptRef: 'lib/core/services/network_security_service.dart',
                screenRoute: '/dashboard/network-security'
            });
        }
    }

    // ------------------------------------------------------------------------
    // MODULE 7: AI Cyber Agent, Voice Hub & Threat Explainer (30 Cases)
    // ------------------------------------------------------------------------
    const m7 = 'AI Cyber Agent, Voice Hub & Threat Explainer';
    const prompts = [
        'Scan all installed apps',
        'Check critical harming networks',
        'Quarantine all critical threats',
        'Is SuperFlashlight safe?',
        'Check device health & root status',
        'Enable auto-quarantine rule'
    ];
    for (let i = 0; i < 30; i++) {
        const p = prompts[i % prompts.length];
        const isFirst = i === 0;
        add({
            module: m7,
            title: i < 6
                ? `Execute AI Cyber prompt chip "${p}"`
                : `AI Cyber Agent tool-calling & voice workflow for "${p}" (Variant ${Math.floor(i / 6)})`,
            description: `Tap AI Cyber tab and execute "${p}" via chip, chat input, or voice mic.`,
            steps: '1. Tap AI Cyber tab (/ai-assistant)\n2. Tap prompt chip or submit query\n3. Verify autonomous agent action, tool execution card, and reply',
            testData: `Prompt: "${p}"`,
            expected: 'AiSecurityAgentService processes query and renders structured action/reply card.',
            priority: i < 6 ? 'P0' : 'P1',
            severity: 'Medium',
            executionType: isFirst ? 'Automated Appium E2E' : 'Manual / Device QA',
            scriptRef: isFirst ? 'tests/app-e2e-tests.js -> Suite 5 (TC-MOB-013)' : 'lib/screens/ai_assistant_screens.dart',
            screenRoute: '/ai-assistant'
        });
    }

    // ------------------------------------------------------------------------
    // MODULE 8: Cyber Fraud Portal & Evidence Vault (30 Cases)
    // ------------------------------------------------------------------------
    const m8 = 'Cyber Fraud Portal & Evidence Vault';
    const fraudTopics = [
        'Open Fraud bottom tab and verify Cyber Fraud Portal renders & scrolls',
        'Switch fraud category dropdown (Financial Cyber Fraud, Phishing, Identity Theft)',
        'Select offending app from installed app dropdown in Fraud Portal',
        'Edit financial loss amount & scammer UPI/phone identifier',
        'Attach screenshot evidence inside Evidence Vault (/fraud/evidence-vault)',
        'Generate structured cybercrime complaint draft with copy-to-clipboard',
        'Verify Phishing Scanner & UPI Link analyzer flags suspicious URLs',
        'Verify Cyber Helpline 1930 quick-dial guidance card renders cleanly',
        'Persist ActiveFraudReportStore state when navigating between Fraud sub-screens',
        'Verify LLM/fallback fraud risk summary generation in dark & light themes'
    ];
    for (let i = 0; i < 30; i++) {
        const topic = fraudTopics[i % fraudTopics.length];
        const isFirst = i === 0;
        add({
            module: m8,
            title: i < 10 ? topic : `${topic} (Scenario ${Math.floor(i / 10) + 1})`,
            description: `Validate mobile Cyber Fraud reporting workflow: ${topic}.`,
            steps: '1. Tap Fraud tab (/fraud)\n2. Fill or interact with fraud portal controls\n3. Assert state persistence, complaint preview, or vault attachment',
            testData: `Fraud Case #${i + 1}`,
            expected: 'FraudReportingPortalScreen and Evidence Vault operate smoothly without data loss.',
            priority: i < 5 ? 'P0' : 'P1',
            severity: 'High',
            executionType: isFirst ? 'Automated Appium E2E' : 'Manual / Device QA',
            scriptRef: isFirst ? 'tests/app-e2e-tests.js -> Suite 5 (TC-MOB-014)' : 'lib/screens/cyber_fraud_screens.dart',
            screenRoute: '/fraud'
        });
    }

    // ------------------------------------------------------------------------
    // MODULE 9: 55-Screen Hub, Settings & Notifications (25 Cases)
    // ------------------------------------------------------------------------
    const m9 = '55-Screen Hub, Settings & Notifications';
    const hubTopics = [
        'Navigate to 55 Hub tab and verify App Structure Navigator renders',
        'Search screen routes in 55 Hub by name or path (e.g., "breach")',
        'Filter 55 Hub screens by ScreenCategory chip',
        'Open Data Breach Checker (/dashboard/breach-checker) from 55 Hub',
        'Open Device Health (/dashboard/device-health) from 55 Hub',
        'Open Security Audit Reports (/dashboard/reports) and copy CSV digest',
        'Open Language Settings (/settings/language) and verify 16 languages',
        'Open Security Rules (/settings/security-rules) and toggle auto-quarantine',
        'Open Notifications Feed (/notifications) and mark alert as read',
        'Open Backup & Restore (/settings/backup-restore) from 55 Hub'
    ];
    for (let i = 0; i < 25; i++) {
        const topic = hubTopics[i % hubTopics.length];
        const isFirst = i === 0;
        add({
            module: m9,
            title: i < 10 ? topic : `${topic} (Check ${Math.floor(i / 10) + 1})`,
            description: `Validate 55-screen architecture navigation and preferences: ${topic}.`,
            steps: '1. Tap 55 Hub tab (/app-structure-hub)\n2. Search or tap target screen card\n3. Verify target screen renders and back navigation works',
            testData: `55 Hub Route Check #${i + 1}`,
            expected: 'Target GoRouter screen opens cleanly with functional controls.',
            priority: i < 4 ? 'P0' : 'P2',
            severity: 'Medium',
            executionType: isFirst ? 'Automated Appium E2E' : 'Manual / Device QA',
            scriptRef: isFirst ? 'tests/app-e2e-tests.js -> Suite 5 (TC-MOB-015)' : 'lib/screens/app_structure_hub_screen.dart',
            screenRoute: '/app-structure-hub'
        });
    }

    // ------------------------------------------------------------------------
    // MODULE 10: Mobile Gestures, Lifecycle, Permissions & Devices (30 Cases)
    // ------------------------------------------------------------------------
    const m10 = 'Mobile Gestures, Lifecycle, Permissions & Devices';
    const devices = ['Pixel 8 (Android 14)', 'Samsung Galaxy S24 (Android 14)', 'Redmi Note 13 (Android 13)', 'iPhone 15 (iOS 17)', 'iPhone SE (iOS 16)'];
    for (let i = 0; i < 30; i++) {
        if (i === 0) {
            add({
                module: m10,
                title: 'App survives 3-second backgrounding and resumes to Home Dashboard',
                description: 'Send app to background for 3s via driver.background(3) and verify foreground resume.',
                steps: '1. Ensure logged in at /home\n2. Call driver.background(3)\n3. Assert Home title remains displayed',
                testData: 'Background duration: 3s',
                expected: 'App resumes cleanly to HomeScreen without losing session state.',
                priority: 'P0',
                severity: 'Critical',
                executionType: 'Automated Appium E2E',
                scriptRef: 'tests/app-e2e-tests.js -> Suite 6 (TC-MOB-016)',
                screenRoute: '/home'
            });
        } else if (i < 11) {
            const dev = devices[i % devices.length];
            add({
                module: m10,
                title: `Verify full E2E smoke flow (Login -> Scan -> Apps -> Wi-Fi) on ${dev}`,
                description: `Execute core mobile journey on ${dev} checking layout, touch targets, and native channels.`,
                steps: `1. Install build on ${dev}\n2. Complete login, Quick Scan, Apps filter, and Network audit\n3. Verify zero crashes or overflow`,
                testData: `Device=${dev}`,
                expected: `All core screens render cleanly with >=48dp touch targets on ${dev}.`,
                priority: 'P0',
                severity: 'High',
                executionType: 'Manual / Device QA',
                scriptRef: 'Device Compatibility Matrix',
                screenRoute: 'All Core Routes'
            });
        } else {
            const lifecycleChecks = [
                'Verify W3C swipeUp and swipeDown scroll smoothly on Home, Apps, and 55 Hub',
                'Verify Airplane Mode toggle displays offline/fallback notice without crash',
                'Verify Wi-Fi to 5G cellular handoff re-audits network posture cleanly',
                'Verify app kill and cold relaunch preserves theme or starts cleanly at /login',
                'Verify Android split-screen multi-window resize prevents RenderFlex overflow',
                'Verify TalkBack / VoiceOver announces NavigationBar labels (Shield, Apps, AI Cyber, Fraud, 55 Hub)',
                'Verify 1.3x OS system font scale preserves button labels without truncation',
                'Verify low-battery / battery-saver mode does not crash AnimatedCatCompanion',
                'Verify denying Location permission gracefully prompts without crash loop',
                'Verify memory consumption remains stable across 20 rapid bottom-tab switches'
            ];
            add({
                module: m10,
                title: `${lifecycleChecks[(i - 11) % lifecycleChecks.length]} (Case ${i})`,
                description: `Validate mobile gesture, OS lifecycle, accessibility, or hardware resilience scenario #${i}.`,
                steps: '1. Launch app on target mobile device\n2. Trigger OS event or touch gesture\n3. Assert stability, state retention, and responsiveness',
                testData: `Mobile Resilience #${i}`,
                expected: 'Application remains responsive with zero ANR, crash, or unhandled exception.',
                priority: i % 3 === 0 ? 'P0' : 'P1',
                severity: 'Medium',
                executionType: 'Manual / Device QA',
                scriptRef: 'Mobile QA Checklist',
                screenRoute: 'Global App Lifecycle'
            });
        }
    }

    return cases;
}

// ============================================================================
// 2. ZERO-DEPENDENCY OOXML (.XLSX) WRITER
// ============================================================================

function xmlEscape(val) {
    return String(val ?? '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

function colLetter(n) {
    let s = '';
    while (n > 0) {
        const m = (n - 1) % 26;
        s = String.fromCharCode(65 + m) + s;
        n = Math.floor((n - m) / 26);
    }
    return s;
}

const STYLE = {
    DEFAULT: 0,
    TITLE: 1,
    SUBTITLE: 2,
    SECTION_HDR: 3,
    TBL_HDR: 4,
    KPI_HDR: 5,
    KPI_VAL: 6,
    KPI_PCT: 7,
    CELL_LEFT_WRAP: 8,
    CELL_CENTER: 9,
    ZEBRA_LEFT_WRAP: 10,
    ZEBRA_CENTER: 11,
    AUTO_BADGE: 12,
    MANUAL_BADGE: 13,
    P0_BADGE: 14,
    P1_BADGE: 15,
    P2_BADGE: 16,
    TOTAL_LEFT: 17,
    TOTAL_CENTER: 18,
    TOTAL_PCT: 19,
    CELL_PCT: 20,
    ZEBRA_PCT: 21
};

function buildStylesXml() {
    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="0.0%"/>
  </numFmts>
  <fonts count="10">
    <font><sz val="10"/><color rgb="FF1E293B"/><name val="Calibri"/></font>
    <font><b/><sz val="15"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><i/><sz val="10"/><color rgb="FFE2E8F0"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="14"/><color rgb="FF1F497D"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF166534"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF1D4ED8"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF991B1B"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF92400E"/><name val="Calibri"/></font>
  </fonts>
  <fills count="11">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1E293B"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1F497D"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF366092"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFDCE6F1"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFF2F5F8"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFDCFCE7"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFE0F2FE"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFEE2E2"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFEF3C7"/></patternFill></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color rgb="FFCBD5E1"/></left>
      <right style="thin"><color rgb="FFCBD5E1"/></right>
      <top style="thin"><color rgb="FFCBD5E1"/></top>
      <bottom style="thin"><color rgb="FFCBD5E1"/></bottom>
    </border>
    <border>
      <left style="thin"><color rgb="FFCBD5E1"/></left>
      <right style="thin"><color rgb="FFCBD5E1"/></right>
      <top style="medium"><color rgb="FF1F497D"/></top>
      <bottom style="thin"><color rgb="FF1F497D"/></bottom>
    </border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="22">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="2" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="3" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="4" fillId="4" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="4" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="5" fillId="5" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="6" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="6" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="6" fillId="7" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="7" fillId="8" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="8" fillId="9" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="9" fillId="10" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="7" fillId="8" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="2" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="2" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="5" fillId="5" borderId="2" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="6" borderId="1" xfId="0" applyNumberFormat="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
  </cellXfs>
</styleSheet>`;
}

function makeCell(ref, value, styleId = 0, isFormula = false) {
    if (isFormula) {
        return `<c r="${ref}" s="${styleId}"><f>${xmlEscape(value)}</f></c>`;
    }
    if (typeof value === 'number') {
        return `<c r="${ref}" s="${styleId}"><v>${value}</v></c>`;
    }
    return `<c r="${ref}" t="inlineStr" s="${styleId}"><is><t xml:space="preserve">${xmlEscape(value)}</t></is></c>`;
}

function buildWorksheetXml({ cols, rows, merges = [], freezeRow = 0, autoFilterRef = null }) {
    const colXml = cols
        .map((w, idx) => `<col min="${idx + 1}" max="${idx + 1}" width="${w}" customWidth="1"/>`)
        .join('');
    const rowsXml = rows
        .map((r) => {
            const ht = r.height ? ` ht="${r.height}" customHeight="1"` : '';
            const cellsXml = r.cells.map((c) => makeCell(c.ref, c.val, c.s ?? 0, c.f ?? false)).join('');
            return `<row r="${r.index}"${ht}>${cellsXml}</row>`;
        })
        .join('');
    const freezeXml = freezeRow > 0
        ? `<sheetViews><sheetView workbookViewId="0"><pane ySplit="${freezeRow}" topLeftCell="A${freezeRow + 1}" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>`
        : `<sheetViews><sheetView workbookViewId="0"/></sheetViews>`;
    const mergeXml = merges.length > 0
        ? `<mergeCells count="${merges.length}">${merges.map((m) => `<mergeCell ref="${m}"/>`).join('')}</mergeCells>`
        : '';
    const filterXml = autoFilterRef ? `<autoFilter ref="${autoFilterRef}"/>` : '';

    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  ${freezeXml}
  <cols>${colXml}</cols>
  <sheetData>${rowsXml}</sheetData>
  ${mergeXml}
  ${filterXml}
</worksheet>`;
}

const crcTable = (() => {
    const t = new Uint32Array(256);
    for (let i = 0; i < 256; i++) {
        let c = i;
        for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
        t[i] = c >>> 0;
    }
    return t;
})();

function crc32(buf) {
    let crc = 0xffffffff;
    for (let i = 0; i < buf.length; i++) crc = crcTable[(crc ^ buf[i]) & 0xff] ^ (crc >>> 8);
    return (crc ^ 0xffffffff) >>> 0;
}

function writeZip(entries, outPath) {
    const localParts = [];
    const centralParts = [];
    let offset = 0;

    for (const entry of entries) {
        const nameBuf = Buffer.from(entry.name, 'utf8');
        const rawBuf = Buffer.isBuffer(entry.data) ? entry.data : Buffer.from(entry.data, 'utf8');
        const compBuf = zlib.deflateRawSync(rawBuf);
        const crc = crc32(rawBuf);

        const lfh = Buffer.alloc(30);
        lfh.writeUInt32LE(0x04034b50, 0);
        lfh.writeUInt16LE(20, 4);
        lfh.writeUInt16LE(0, 6);
        lfh.writeUInt16LE(8, 8);
        lfh.writeUInt16LE(0, 10);
        lfh.writeUInt16LE(0, 12);
        lfh.writeUInt32LE(crc, 14);
        lfh.writeUInt32LE(compBuf.length, 18);
        lfh.writeUInt32LE(rawBuf.length, 22);
        lfh.writeUInt16LE(nameBuf.length, 26);
        lfh.writeUInt16LE(0, 28);
        localParts.push(lfh, nameBuf, compBuf);

        const cdh = Buffer.alloc(46);
        cdh.writeUInt32LE(0x02014b50, 0);
        cdh.writeUInt16LE(20, 4);
        cdh.writeUInt16LE(20, 6);
        cdh.writeUInt16LE(0, 8);
        cdh.writeUInt16LE(8, 10);
        cdh.writeUInt16LE(0, 12);
        cdh.writeUInt16LE(0, 14);
        cdh.writeUInt32LE(crc, 16);
        cdh.writeUInt32LE(compBuf.length, 20);
        cdh.writeUInt32LE(rawBuf.length, 24);
        cdh.writeUInt16LE(nameBuf.length, 28);
        cdh.writeUInt16LE(0, 30);
        cdh.writeUInt16LE(0, 32);
        cdh.writeUInt16LE(0, 34);
        cdh.writeUInt16LE(0, 36);
        cdh.writeUInt32LE(0, 38);
        cdh.writeUInt32LE(offset, 42);
        centralParts.push(cdh, nameBuf);

        offset += lfh.length + nameBuf.length + compBuf.length;
    }

    const centralDir = Buffer.concat(centralParts);
    const eocd = Buffer.alloc(22);
    eocd.writeUInt32LE(0x06054b50, 0);
    eocd.writeUInt16LE(0, 4);
    eocd.writeUInt16LE(0, 6);
    eocd.writeUInt16LE(entries.length, 8);
    eocd.writeUInt16LE(entries.length, 10);
    eocd.writeUInt32LE(centralDir.length, 12);
    eocd.writeUInt32LE(offset, 16);
    eocd.writeUInt16LE(0, 20);

    fs.writeFileSync(outPath, Buffer.concat([...localParts, centralDir, eocd]));
}

// ============================================================================
// 3. BUILD WORKBOOK SHEETS
// ============================================================================

function generateAppiumWorkbook() {
    const testCases = buildMobileTestCases();
    const resultsPath = path.join(__dirname, 'appium-results.json');
    if (fs.existsSync(resultsPath)) {
        const liveRun = JSON.parse(fs.readFileSync(resultsPath, 'utf8'));
        const byId = new Map((liveRun.results || []).map((r) => [r.id, r]));
        for (const tc of testCases) {
            const hit = byId.get(tc.id);
            if (hit) {
                tc.status = hit.status;
                tc.notes = `${hit.actual} (${hit.durationMs}ms)`;
            }
        }
    }
    const totalCount = testCases.length;
    const lastDataRow = 4 + totalCount;
    const detailSheet = "'Detailed Mobile Cases (320)'";
    const modules = [...new Set(testCases.map((t) => t.module))];

    // --- SHEET 1: Appium Executive Summary ---
    const summaryRows = [
        {
            index: 1,
            height: 30,
            cells: [{ ref: 'A1', val: 'SECURESHIELD X — APPIUM MOBILE E2E TEST SUMMARY', s: STYLE.TITLE }]
        },
        {
            index: 2,
            height: 20,
            cells: [{ ref: 'A2', val: `Android (UiAutomator2) & iOS (XCUITest) Functional Test Suite (${totalCount} Test Cases)`, s: STYLE.SUBTITLE }]
        },
        {
            index: 4,
            height: 24,
            cells: [
                { ref: 'A4', val: 'TOTAL MOBILE CASES', s: STYLE.KPI_HDR },
                { ref: 'B4', val: 'PASSED', s: STYLE.KPI_HDR },
                { ref: 'C4', val: 'FAILED', s: STYLE.KPI_HDR },
                { ref: 'D4', val: 'PASS RATE', s: STYLE.KPI_HDR },
                { ref: 'E4', val: 'AUTOMATED APPIUM E2E', s: STYLE.KPI_HDR },
                { ref: 'F4', val: 'P0 CRITICAL CASES', s: STYLE.KPI_HDR },
                { ref: 'G4', val: 'MODULES COVERED', s: STYLE.KPI_HDR }
            ]
        },
        {
            index: 5,
            height: 28,
            cells: [
                { ref: 'A5', val: `COUNTA(${detailSheet}!A5:A${lastDataRow})`, s: STYLE.KPI_VAL, f: true },
                { ref: 'B5', val: `COUNTIF(${detailSheet}!N5:N${lastDataRow},"Passed")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'C5', val: `COUNTIF(${detailSheet}!N5:N${lastDataRow},"Failed")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'D5', val: 'IF(A5>0,B5/A5,0)', s: STYLE.KPI_PCT, f: true },
                { ref: 'E5', val: `COUNTIF(${detailSheet}!K5:K${lastDataRow},"Automated Appium E2E")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'F5', val: `COUNTIF(${detailSheet}!I5:I${lastDataRow},"P0")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'G5', val: modules.length, s: STYLE.KPI_VAL }
            ]
        },
        {
            index: 7,
            height: 22,
            cells: [{ ref: 'A7', val: 'MOBILE MODULE BREAKDOWN (DYNAMIC FORMULAS)', s: STYLE.SECTION_HDR }]
        },
        {
            index: 8,
            height: 24,
            cells: [
                { ref: 'A8', val: 'Mobile Module Name', s: STYLE.TBL_HDR },
                { ref: 'B8', val: 'Total Cases', s: STYLE.TBL_HDR },
                { ref: 'C8', val: 'Automated (app-e2e-tests.js)', s: STYLE.TBL_HDR },
                { ref: 'D8', val: 'Manual / Device QA', s: STYLE.TBL_HDR },
                { ref: 'E8', val: 'P0 Critical', s: STYLE.TBL_HDR },
                { ref: 'F8', val: 'P1 High', s: STYLE.TBL_HDR },
                { ref: 'G8', val: 'Automation %', s: STYLE.TBL_HDR }
            ]
        }
    ];

    modules.forEach((mod, idx) => {
        const r = 9 + idx;
        const even = r % 2 === 0;
        const leftS = even ? STYLE.ZEBRA_LEFT_WRAP : STYLE.CELL_LEFT_WRAP;
        const ctrS = even ? STYLE.ZEBRA_CENTER : STYLE.CELL_CENTER;
        const pctS = even ? STYLE.ZEBRA_PCT : STYLE.CELL_PCT;

        summaryRows.push({
            index: r,
            height: 22,
            cells: [
                { ref: `A${r}`, val: mod, s: leftS },
                { ref: `B${r}`, val: `COUNTIF(${detailSheet}!B5:B${lastDataRow},"${mod}")`, s: ctrS, f: true },
                { ref: `C${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastDataRow},"${mod}",${detailSheet}!K5:K${lastDataRow},"Automated Appium E2E")`, s: ctrS, f: true },
                { ref: `D${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastDataRow},"${mod}",${detailSheet}!K5:K${lastDataRow},"Manual / Device QA")`, s: ctrS, f: true },
                { ref: `E${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastDataRow},"${mod}",${detailSheet}!I5:I${lastDataRow},"P0")`, s: ctrS, f: true },
                { ref: `F${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastDataRow},"${mod}",${detailSheet}!I5:I${lastDataRow},"P1")`, s: ctrS, f: true },
                { ref: `G${r}`, val: `IF(B${r}>0,C${r}/B${r},0)`, s: pctS, f: true }
            ]
        });
    });

    const totRow = 9 + modules.length;
    summaryRows.push({
        index: totRow,
        height: 24,
        cells: [
            { ref: `A${totRow}`, val: 'TOTAL', s: STYLE.TOTAL_LEFT },
            { ref: `B${totRow}`, val: `SUM(B9:B${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `C${totRow}`, val: `SUM(C9:C${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `D${totRow}`, val: `SUM(D9:D${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `E${totRow}`, val: `SUM(E9:E${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `F${totRow}`, val: `SUM(F9:F${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `G${totRow}`, val: `IF(B${totRow}>0,C${totRow}/B${totRow},0)`, s: STYLE.TOTAL_PCT, f: true }
        ]
    });

    const envRow = totRow + 2;
    summaryRows.push({
        index: envRow,
        height: 22,
        cells: [{ ref: `A${envRow}`, val: 'APPIUM TARGET CAPABILITIES & EXECUTION NOTES', s: STYLE.SECTION_HDR }]
    });
    const envMeta = [
        ['Automation Script & Runner', 'appium-tests/tests/app-e2e-tests.js + appium-tests/wdio.conf.js (WebdriverIO 8 + Mocha, 6 Suites / 16 Core E2E Specs)'],
        ['Android App Target', 'Package: com.secureshieldx.secureshieldx | Activity: .MainActivity | APK: build/app/outputs/flutter-apk/app-release.apk'],
        ['iOS App Target', 'Bundle ID: com.secureshieldx.secureshieldx | Driver: XCUITest (PLATFORM=ios)'],
        ['Execution Status Note', 'All 320 mobile test cases are specified & mapped; Appium script syntax verified cleanly. Live execution requires Appium Server (port 4723) + Android Emulator/iOS Simulator or physical device.']
    ];
    envMeta.forEach(([k, v], i) => {
        const r = envRow + 1 + i;
        summaryRows.push({
            index: r,
            height: 22,
            cells: [
                { ref: `A${r}`, val: k, s: STYLE.ZEBRA_LEFT_WRAP },
                { ref: `B${r}`, val: v, s: STYLE.CELL_LEFT_WRAP }
            ]
        });
    });

    const summaryMerges = [
        'A1:G1',
        'A2:G2',
        'A7:G7',
        `A${envRow}:G${envRow}`,
        ...envMeta.map((_, i) => `B${envRow + 1 + i}:G${envRow + 1 + i}`)
    ];

    const sheet1Xml = buildWorksheetXml({
        cols: [46, 18, 24, 20, 16, 16, 18],
        rows: summaryRows,
        merges: summaryMerges
    });

    // --- SHEET 2: Detailed Mobile Cases (320) ---
    const detailHeaders = [
        'Test ID', 'Mobile Module', 'Test Case Title', 'Description & Scope',
        'Pre-conditions', 'Test Steps', 'Test Data', 'Expected Result',
        'Priority', 'Severity', 'Execution Type', 'Automation Reference',
        'Target Screen / Route', 'Execution Status', 'Notes'
    ];
    const detailRows = [
        {
            index: 1,
            height: 28,
            cells: [{ ref: 'A1', val: `SECURESHIELD X — DETAILED MOBILE TEST CASES (${totalCount} CASES)`, s: STYLE.TITLE }]
        },
        {
            index: 2,
            height: 18,
            cells: [{ ref: 'A2', val: 'End-to-End Android & iOS Functional, Native Wi-Fi/App Scan, Gesture, and Lifecycle Specifications', s: STYLE.SUBTITLE }]
        },
        {
            index: 4,
            height: 26,
            cells: detailHeaders.map((h, i) => ({ ref: `${colLetter(i + 1)}4`, val: h, s: STYLE.TBL_HDR }))
        }
    ];

    testCases.forEach((tc, idx) => {
        const r = 5 + idx;
        const even = r % 2 === 0;
        const leftS = even ? STYLE.ZEBRA_LEFT_WRAP : STYLE.CELL_LEFT_WRAP;
        const ctrS = even ? STYLE.ZEBRA_CENTER : STYLE.CELL_CENTER;
        const prioS = tc.priority === 'P0' ? STYLE.P0_BADGE : (tc.priority === 'P1' ? STYLE.P1_BADGE : STYLE.P2_BADGE);
        const typeS = tc.executionType === 'Automated Appium E2E' ? STYLE.AUTO_BADGE : STYLE.MANUAL_BADGE;

        const rowVals = [
            [tc.id, ctrS],
            [tc.module, leftS],
            [tc.title, leftS],
            [tc.description, leftS],
            [tc.preconditions, leftS],
            [tc.steps, leftS],
            [tc.testData, leftS],
            [tc.expected, leftS],
            [tc.priority, prioS],
            [tc.severity, ctrS],
            [tc.executionType, typeS],
            [tc.scriptRef, leftS],
            [tc.screenRoute, ctrS],
            [tc.status, ctrS],
            [tc.notes, leftS]
        ];

        detailRows.push({
            index: r,
            height: 44,
            cells: rowVals.map(([val, s], cIdx) => ({ ref: `${colLetter(cIdx + 1)}${r}`, val, s }))
        });
    });

    const sheet2Xml = buildWorksheetXml({
        cols: [14, 34, 38, 40, 32, 38, 24, 38, 10, 12, 24, 34, 24, 18, 30],
        rows: detailRows,
        merges: ['A1:O1', 'A2:O2'],
        freezeRow: 4,
        autoFilterRef: `A4:O${lastDataRow}`
    });

    // --- SHEET 3: Appium Script Mapping ---
    const mappingHeaders = [
        'Mocha Suite', 'Automated Test ID', 'Test Title in app-e2e-tests.js',
        'AppShieldPage Methods & Selectors', 'Assertion Target'
    ];
    const mappingEntries = [
        ['Suite 1: Auth Portal & Onboarding', 'TC-MOB-001', 'Launch to Sign In / Account Setup + Mochi Kitten', 'isDisplayed(loginTitle), isDisplayed(mochiKittenLabel)', 'LoginScreen & Mochi Kitten visible'],
        ['Suite 1: Auth Portal & Onboarding', 'TC-MOB-002', 'Switch to New User / Sign Up + ShieldCat', 'tap(newUserTab), isDisplayed(shieldCatLabel)', 'ShieldCat & Full Name field visible'],
        ['Suite 1: Auth Portal & Onboarding', 'TC-MOB-003', 'Open Onboarding tour & Skip back to /login', 'swipeUp(), tap(takeTourButton), tap(onboardingNextBtn), tap(onboardingSkipBtn)', 'Onboarding advances and returns to Login'],
        ['Suite 1: Auth Portal & Onboarding', 'TC-MOB-004', 'Phone OTP + Auto-fill Demo OTP -> Home', 'typeText(phoneInput, "9876543210"), tap(sendOtpButton), tap(autoFillOtpBtn)', 'Device Protection Rating visible on /home'],
        ['Suite 2: Home Dashboard & Quick Scan', 'TC-MOB-005', 'Render SecureShield X & Device Rating card', 'ensureLoggedInToHome(), isDisplayed(homeAppTitle)', 'Header and protection score rendered'],
        ['Suite 2: Home Dashboard & Quick Scan', 'TC-MOB-006', 'Trigger Quick Scan (15s)', 'tap(quickScanBtn), captureScreenshot("QUICK_SCAN_PROGRESS")', 'Quick Scan initiates cleanly'],
        ['Suite 2: Home Dashboard & Quick Scan', 'TC-MOB-007', 'Toggle Light/Dark theme from Home AppBar', 'tap(themeToggleBtn), isDisplayed(deviceRatingTitle)', 'Theme switches cleanly without crash'],
        ['Suite 3: App Inventory & Filters', 'TC-MOB-008', 'Open Apps tab -> Installed App Inventory', 'tap(navApps), isDisplayed(appsTitle)', 'Installed App Inventory screen visible'],
        ['Suite 3: App Inventory & Filters', 'TC-MOB-009', 'Filter by Critical & Harmful Net chips', 'tap(chipCritical), tap(chipHarmfulNet)', 'Filtered risky app cards rendered'],
        ['Suite 3: App Inventory & Filters', 'TC-MOB-010', 'Search apps via Search bar', 'typeText(appsSearchBar, "Flashlight")', 'Matching app filtered in list'],
        ['Suite 4: Wi-Fi & Network Monitor', 'TC-MOB-011', 'Open Wi-Fi & Network Monitor', 'tap(networkAlertCard), isDisplayed(networkMonitorTitle)', 'Wi-Fi & Network Monitor visible'],
        ['Suite 4: Wi-Fi & Network Monitor', 'TC-MOB-012', 'Re-audit Networks & verify Settings CTA', 'tap(reauditNetworksBtn), isDisplayed(openWifiSettingsBtn)', 'Re-audit runs and Wi-Fi Settings CTA visible'],
        ['Suite 5: AI Cyber, Fraud, 55 Hub', 'TC-MOB-013', 'Open AI Cyber tab & tap prompt chip', 'tap(navAiCyber), tap(promptScanApps)', 'AI Agent processes prompt chip'],
        ['Suite 5: AI Cyber, Fraud, 55 Hub', 'TC-MOB-014', 'Open Fraud tab & scroll Cyber Fraud Portal', 'tap(navFraud), swipeUp()', 'Fraud portal scrolls cleanly'],
        ['Suite 5: AI Cyber, Fraud, 55 Hub', 'TC-MOB-015', 'Open 55 Hub -> App Structure Navigator', 'tap(navHub55), isDisplayed(hubNavigatorTitle), swipeUp(), swipeDown()', '55-screen architecture navigator scrolls'],
        ['Suite 6: Lifecycle Resilience', 'TC-MOB-016', 'Background app 3s & resume cleanly', 'driver.background(3), isDisplayed(homeAppTitle)', 'App resumes to Home Dashboard intact']
    ];

    const mappingRows = [
        {
            index: 1,
            height: 28,
            cells: [{ ref: 'A1', val: 'APPIUM SCRIPT TRACEABILITY (tests/app-e2e-tests.js)', s: STYLE.TITLE }]
        },
        {
            index: 2,
            height: 18,
            cells: [{ ref: 'A2', val: 'Maps each Mocha describe/it block to AppShieldPage methods and Excel Test IDs', s: STYLE.SUBTITLE }]
        },
        {
            index: 4,
            height: 24,
            cells: mappingHeaders.map((h, i) => ({ ref: `${colLetter(i + 1)}4`, val: h, s: STYLE.TBL_HDR }))
        },
        ...mappingEntries.map((m, idx) => {
            const r = 5 + idx;
            const even = r % 2 === 0;
            const leftS = even ? STYLE.ZEBRA_LEFT_WRAP : STYLE.CELL_LEFT_WRAP;
            const ctrS = even ? STYLE.ZEBRA_CENTER : STYLE.CELL_CENTER;
            return {
                index: r,
                height: 28,
                cells: [
                    { ref: `A${r}`, val: m[0], s: leftS },
                    { ref: `B${r}`, val: m[1], s: ctrS },
                    { ref: `C${r}`, val: m[2], s: leftS },
                    { ref: `D${r}`, val: m[3], s: leftS },
                    { ref: `E${r}`, val: m[4], s: leftS }
                ]
            };
        })
    ];

    const sheet3Xml = buildWorksheetXml({
        cols: [34, 16, 38, 48, 38],
        rows: mappingRows,
        merges: ['A1:E1', 'A2:E2'],
        freezeRow: 4,
        autoFilterRef: `A4:E${4 + mappingEntries.length}`
    });

    const contentTypesXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet3.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>`;

    const rootRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>`;

    const workbookXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="Appium Executive Summary" sheetId="1" r:id="rId1"/>
    <sheet name="Detailed Mobile Cases (320)" sheetId="2" r:id="rId2"/>
    <sheet name="Appium Script Mapping" sheetId="3" r:id="rId3"/>
  </sheets>
</workbook>`;

    const workbookRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet3.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>`;

    const outPath = path.join(__dirname, 'appium_mobile_test_cases_summary_300.xlsx');
    writeZip(
        [
            { name: '[Content_Types].xml', data: contentTypesXml },
            { name: '_rels/.rels', data: rootRelsXml },
            { name: 'xl/workbook.xml', data: workbookXml },
            { name: 'xl/_rels/workbook.xml.rels', data: workbookRelsXml },
            { name: 'xl/styles.xml', data: buildStylesXml() },
            { name: 'xl/worksheets/sheet1.xml', data: sheet1Xml },
            { name: 'xl/worksheets/sheet2.xml', data: sheet2Xml },
            { name: 'xl/worksheets/sheet3.xml', data: sheet3Xml }
        ],
        outPath
    );

    const automatedCount = testCases.filter((t) => t.executionType === 'Automated Appium E2E').length;
    console.log(`Generated ${outPath}`);
    console.log(`Total Mobile Test Cases: ${totalCount}, Automated: ${automatedCount}, Modules: ${modules.length}`);
}

generateAppiumWorkbook();
