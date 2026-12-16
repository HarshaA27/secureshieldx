/**
 * Cross-Platform Mobile Capability Factory (Android UiAutomator2 & iOS XCUITest)
 * Driven strictly by environment variables (zero hardcoded secrets/paths).
 */

const path = require('path');

function buildCapabilities(platform = process.env.PLATFORM || 'android') {
    const isIOS = platform.toLowerCase() === 'ios';
    if (isIOS) {
        return {
            platformName: 'iOS',
            'appium:automationName': 'XCUITest',
            'appium:deviceName': process.env.IOS_DEVICE_NAME || 'iPhone 15',
            'appium:platformVersion': process.env.IOS_VERSION || '17.0',
            'appium:app': process.env.IPA_PATH || process.env.IOS_APP_PATH || path.resolve(__dirname, '../../build/ios/iphonesimulator/Runner.app'),
            'appium:bundleId': process.env.IOS_BUNDLE_ID || 'com.secureshieldx.secureshieldx',
            'appium:noReset': process.env.NO_RESET === 'true',
            'appium:newCommandTimeout': parseInt(process.env.COMMAND_TIMEOUT || '300', 10)
        };
    }

    return {
        platformName: 'Android',
        'appium:automationName': 'UiAutomator2',
        'appium:deviceName': process.env.DEVICE_NAME || 'Android Emulator',
        'appium:platformVersion': process.env.ANDROID_VERSION || '14.0',
        'appium:app': process.env.APK_PATH || path.resolve(__dirname, '../../build/app/outputs/flutter-apk/app-release.apk'),
        'appium:appPackage': process.env.APP_PACKAGE || 'com.secureshieldx.secureshieldx',
        'appium:appActivity': process.env.APP_ACTIVITY || '.MainActivity',
        'appium:autoGrantPermissions': true,
        'appium:noReset': process.env.NO_RESET === 'true',
        'appium:newCommandTimeout': parseInt(process.env.COMMAND_TIMEOUT || '300', 10),
        'appium:ensureWebviewsHavePages': true,
        'appium:nativeWebScreenshot': true
    };
}

function getAppiumConnection() {
    return {
        hostname: process.env.APPIUM_HOST || '127.0.0.1',
        port: parseInt(process.env.APPIUM_PORT || '4723', 10),
        path: process.env.APPIUM_PATH || '/'
    };
}

module.exports = { buildCapabilities, getAppiumConnection };
