// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vipto/core/theme/tokens.dart';
import 'package:vipto/features/home/widgets/home_search_bar.dart';

void main() {
  test('Vipto Brand Design System Tokens Test', () {
    // Verify brand design system values
    expect(AppColorPalette.navy900.toARGB32(), const Color(0xFF050A22).toARGB32());
    expect(AppColorPalette.mint.toARGB32(), const Color(0xFF2FCF9A).toARGB32());
    expect(AppSpacing.md, 12.0);
    expect(AppRadius.md, 14.0);
  });

  testWidgets('HomeSearchBar displays scan icon and rotating placeholders', (tester) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeSearchBar(
            controller: controller,
            focusNode: focusNode,
          ),
        ),
      ),
    );

    // Initial placeholder: Search laptops…
    expect(find.text('Search laptops…'), findsOneWidget);
    expect(find.byIcon(Icons.qr_code_scanner_rounded), findsOneWidget);

    // Advance 2.6s to trigger timer rotation
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    // Rotated to: Wireless earbuds…
    expect(find.text('Wireless earbuds…'), findsOneWidget);

    // Advance another 2.6s
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();

    // Rotated to: Products near you…
    expect(find.text('Products near you…'), findsOneWidget);

    controller.dispose();
    focusNode.dispose();
  });
}
