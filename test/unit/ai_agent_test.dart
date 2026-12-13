import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:secureshieldx/core/services/ai_security_agent_service.dart';
import 'package:secureshieldx/core/services/network_security_service.dart';
import 'package:secureshieldx/core/services/quarantine_service.dart';
import 'package:secureshieldx/core/services/security_state_service.dart';
import 'package:secureshieldx/screens/ai_assistant_screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Autonomous AI Security Agent & Voice Tests', () {
    test('Agent executes scan_all_apps and audit_networks on scan command', () async {
      final agent = AiSecurityAgentService();
      agent.startNewSession();

      final reply = await agent.runAgentTurn('Scan all installed apps and check critical networks');
      expect(reply.toolSteps.any((s) => s.toolName == 'scan_all_apps'), isTrue);
      expect(reply.text, isNotEmpty);
    });

    test('Agent autonomously quarantines critical threats and blocks harmful networks', () async {
      final agent = AiSecurityAgentService();
      agent.startNewSession();

      final qReply = await agent.runAgentTurn('Quarantine all critical threats');
      expect(qReply.toolSteps.any((s) => s.toolName == 'quarantine_app'), isTrue);
      expect(QuarantineService().quarantinedCount, greaterThan(0));

      final nReply = await agent.runAgentTurn('Block all critical harming networks');
      expect(nReply.toolSteps.any((s) => s.toolName == 'block_harmful_network'), isTrue);
      expect(NetworkSecurityService().lastAudit?.criticalNetworksCount, equals(0));

      // Clean up singleton state
      for (final app in QuarantineService().quarantinedApps.toList()) {
        QuarantineService().unquarantineApp(app.packageName);
      }
      final nets = NetworkSecurityService().lastAudit?.detectedNetworks ?? [];
      for (final net in nets) {
        if (NetworkSecurityService().isNetworkBlocked(net.id)) {
          NetworkSecurityService().toggleBlockNetwork(net.id);
        }
      }
    });

    test('Agent toggles security rules via natural language', () async {
      final agent = AiSecurityAgentService();
      final state = SecurityStateService();
      state.updateSettings(() => state.autoQuarantineCritical = false);

      final reply = await agent.runAgentTurn('Turn on auto quarantine');
      expect(reply.toolSteps.any((s) => s.toolName == 'toggle_security_rule'), isTrue);
      expect(state.autoQuarantineCritical, isTrue);

      state.updateSettings(() => state.autoQuarantineCritical = false);
    });

    testWidgets('AiChatScreen and AiVoiceCommandScreen render agent controls', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: AiChatScreen()));
      await tester.pumpAndSettle();
      expect(find.text('AI Security Agent'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: AiVoiceCommandScreen()));
      await tester.pump();
      expect(find.text('AI Voice Agent Hub'), findsOneWidget);
      expect(find.text('Execute Command'), findsOneWidget);
    });
  });
}
