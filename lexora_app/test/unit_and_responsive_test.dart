import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexora_app/core/app_config.dart';
import 'package:lexora_app/core/lexora_theme.dart';
import 'package:lexora_app/models/lexora_models.dart';
import 'package:lexora_app/widgets/lexora_components.dart';
import 'package:lexora_app/widgets/law_watermark_background.dart';

void main() {
  group('Unit Tests — Models & Config', () {
    test('AppConfig default baseUrl uses HTTPS Railway deployment (never localhost)', () {
      expect(AppConfig.baseUrl.startsWith('https://'), isTrue);
      expect(AppConfig.baseUrl.contains('localhost'), isFalse);
      expect(AppConfig.baseUrl.contains('127.0.0.1'), isFalse);
    });

    test('LexoraUser parses full profile fields safely including Urdu & business type', () {
      final user = LexoraUser.fromJson({
        'userId': 'u-101',
        'fullName': 'Aima Demo',
        'email': 'aima@lexora.demo',
        'role': 'user',
        'language': 'Urdu',
        'city': 'Islamabad',
        'accountType': 'small_business',
        'subscription': {'plan': 'free', 'status': 'active', 'extraDocumentCredits': 0},
      });
      expect(user.firstName, 'Aima');
      expect(user.isUrdu, isTrue);
      expect(user.city, 'Islamabad');
      expect(user.accountType, 'small_business');
      expect(user.planDisplay, contains('مفت'));
    });

    test('LexoraCase parses nested progress & category label accurately', () {
      final c = LexoraCase.fromJson({
        '_id': 'c-202',
        'title': 'Withheld Deposit',
        'category': 'rental',
        'description': 'Deposit dispute',
        'disputeAmount': 90000,
        'currency': 'PKR',
        'status': 'ready_for_report',
        'progress': {
          'completedSteps': 4,
          'totalSteps': 5,
          'percent': 80,
          'nextActionTitle': 'Generate PDF brief',
          'nextActionDescription': 'Ready to export',
          'nextActionRoute': 'report',
        },
        'documentCount': 3,
      });
      expect(c.id, 'c-202');
      expect(c.disputeAmount, 90000);
      expect(c.documentCount, 3);
      expect(c.progressPercent, 80);
      expect(c.categoryLabel.toLowerCase(), contains('rent'));
    });
  });

  group('Responsiveness Tests — Multi-Viewport Layout (Zero Overflow)', () {
    const viewports = <String, Size>{
      'Small Android (320x640)': Size(320, 640),
      'Standard Phone (390x844)': Size(390, 844),
      'Large Android (412x915)': Size(412, 915),
      'Compact Tablet (600x960)': Size(600, 960),
    };

    for (final entry in viewports.entries) {
      testWidgets('Core Lexora UI renders cleanly at ${entry.key}', (tester) async {
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final errors = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (d) => errors.add(d);
        addTearDown(() => FlutterError.onError = prevOnError);

        await tester.pumpWidget(
          MaterialApp(
            theme: LexoraTheme.dark(),
            home: Scaffold(
              body: LawWatermarkBackground(
                iconColor: LexoraColors.gold,
                opacity: 0.045,
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LexoraBrandHeader(),
                        const SizedBox(height: 16),
                        const LexoraSurfaceBox(
                          radius: 14,
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Turn scattered proof into a strong case.'),
                              SizedBox(height: 8),
                              StatusDotLabel(label: 'Ready for report', color: LexoraColors.success),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        LexoraFeedbackBanner.info('Grounded Pakistani legal sources loaded.'),
                        const SizedBox(height: 12),
                        LexoraFeedbackBanner.warning('Sample pending verification notice.'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('LEXORA'), findsOneWidget);
        expect(find.text('Turn scattered proof into a strong case.'), findsOneWidget);
        expect(errors, isEmpty, reason: 'Unexpected layout/overflow errors at ${entry.key}: $errors');
      });
    }
  });
}
