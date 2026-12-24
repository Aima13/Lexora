import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexora_app/core/lexora_theme.dart';
import 'package:lexora_app/widgets/lexora_components.dart';

void main() {
  testWidgets('Lexora brand header renders logo and title', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: LexoraTheme.light(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: LexoraBrandHeader(),
          ),
        ),
      ),
    );

    expect(find.text('LEXORA'), findsOneWidget);
    expect(find.byType(LexoraLogoMark), findsOneWidget);
  });
}
