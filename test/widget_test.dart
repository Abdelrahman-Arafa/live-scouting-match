// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:live_scouting_match/main.dart';

void main() {
  testWidgets('app builds and shows live scouting tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LiveScoutingApp());
    await tester.pump();

    expect(find.text('أ: الفريق  0 - 0  ب: المنافس'), findsOneWidget);
    expect(find.text('لايف (0)'), findsOneWidget);
    expect(find.text('ضربات الجزاء (0)'), findsOneWidget);
    expect(find.text('تقييم اللاعبات'), findsOneWidget);
  });

  testWidgets('pitch keeps each team selection and saved shape separate', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LiveScoutingApp());
    await tester.pump();

    await tester.tap(find.text('الملعب والدكة'));
    await tester.pumpAndSettle();

    expect(find.text('الملعب — الفريق'), findsOneWidget);
    await tester.tap(find.text('الفريق ب\nالمنافس'));
    await tester.pumpAndSettle();
    expect(find.text('الملعب — المنافس'), findsOneWidget);

    await tester.tap(find.text('حفظ شكل ما بعد التبديلات'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ شكل ما بعد التبديلات'), findsOneWidget);

    await tester.tap(find.text('الفريق أ\nالفريق'));
    await tester.pumpAndSettle();
    expect(find.text('الملعب — الفريق'), findsOneWidget);
    expect(find.text('تم حفظ شكل ما بعد التبديلات'), findsNothing);

    await tester.tap(find.text('الفريق ب\nالمنافس'));
    await tester.pumpAndSettle();
    expect(find.text('الملعب — المنافس'), findsOneWidget);
    expect(find.text('تم حفظ شكل ما بعد التبديلات'), findsOneWidget);
  });

  testWidgets('goal dialog uses team names from match settings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LiveScoutingApp());
    await tester.pump();

    await tester.tap(find.byTooltip('بيانات الماتش'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField && widget.decoration?.labelText == 'اسم الفريق',
      ),
      'الصقور',
    );
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'اسم المنافس',
      ),
      'النسور',
    );
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('حفظ')),
    );
    await tester.pumpAndSettle();

    final goalsTab = find.text('الأهداف (0)');
    await tester.ensureVisible(goalsTab);
    await tester.pumpAndSettle();
    await tester.tap(goalsTab);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل هدف'));
    await tester.pumpAndSettle();

    expect(find.text('الفريق أ — الصقور'), findsOneWidget);
    expect(find.text('الفريق ب — النسور'), findsOneWidget);
  });
}
