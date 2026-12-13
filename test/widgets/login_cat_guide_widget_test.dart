import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secureshieldx/core/config/env_config.dart';
import 'package:secureshieldx/core/widgets/animated_cat_guide.dart';
import 'package:secureshieldx/screens/onboarding_auth_screens.dart';

void main() {
  group('Animated Cat & Kitten Login Screens Widget Tests', () {
    Widget wrap(Widget child) => MaterialApp(home: child);

    testWidgets('LoginScreen defaults to Returning User with Cute Kitten App Guide',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Sign In / Account Setup'), findsOneWidget);
      expect(find.text('Returning Login'), findsOneWidget);
      expect(find.text('New User / Sign Up'), findsOneWidget);
      expect(find.text('Mochi Kitten'), findsOneWidget);
      expect(
        find.text('Kitten App Guide: What\'s Inside & What to Click'),
        findsOneWidget,
      );
      expect(find.text('Security Shield & Quick Scan'), findsOneWidget);

      // Tap next feature button in the kitten guide
      await tester.ensureVisible(find.byTooltip('Next feature'));
      await tester.tap(find.byTooltip('Next feature'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('App Analysis & Permission Guard'), findsOneWidget);
      expect(
        find.text('Click "Apps" tab -> tap any app or "Permission Guard"'),
        findsOneWidget,
      );
    });

    testWidgets('Switching to New User shows Walking Cat and Create Account form',
        (WidgetTester tester) async {
      await tester.pumpWidget(wrap(const LoginScreen()));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(find.text('New User / Sign Up'));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('ShieldCat'), findsOneWidget);
      expect(find.text('Create New Shield Account'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Create Account & Send OTP'), findsOneWidget);
    });

    testWidgets('Register, Biometric PIN, and Forgot Password screens render cat companions',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        wrap(
          const RegisterScreen(
            authData: {
              'phoneNumber': '+919876543210',
              'verificationId': 'demo_fallback_ver_id',
              'isNewUser': 'true',
              'fullName': 'Aarav',
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Complete Account Setup'), findsOneWidget);
      expect(find.text('Verify & Create Account'), findsOneWidget);

      await tester.pumpWidget(wrap(const AuthPinBiometricsScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Biometric Authentication'), findsOneWidget);
      expect(find.byType(AnimatedCatCompanion), findsOneWidget);

      await tester.pumpWidget(wrap(const ForgotPasswordScreen()));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Reset Instructions'), findsOneWidget);
      expect(find.byType(AnimatedCatCompanion), findsOneWidget);
    });

    test('EnvConfig treats placeholder key as empty', () {
      EnvConfig.parseEnvContent('LLM_API_KEY=your_llm_api_key_here');
      expect(EnvConfig.hasApiKey, isFalse);
    });
  });
}
