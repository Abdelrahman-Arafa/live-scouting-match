// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:live_scouting_match/main.dart';
import 'package:live_scouting_match/services/supabase_match_repository.dart';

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

    await tester.tap(find.text('الملعب'));
    await tester.pumpAndSettle();

    expect(find.text('الملعب — الفريق'), findsOneWidget);
    expect(find.text('دكة الفريق (0)'), findsNothing);
    await tester.tap(find.text('الفريق ب\nالمنافس'));
    await tester.pumpAndSettle();
    expect(find.text('الملعب — المنافس'), findsOneWidget);
    expect(find.text('دكة الفريق (0)'), findsNothing);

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

  testWidgets('substitutions have their own tab and are limited per team', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LiveScoutingApp());
    await tester.pump();

    final substitutionsTab = find.text('التبديلات (0)');
    await tester.ensureVisible(substitutionsTab);
    await tester.tap(substitutionsTab);
    await tester.pumpAndSettle();

    await tester.tap(find.text('الفريق ب\nالمنافس'));
    await tester.pumpAndSettle();
    expect(find.text('التبديلات — المنافس (0/6)'), findsOneWidget);
    expect(find.text('دكة المنافس (0)'), findsNothing);
    expect(find.byTooltip('إضافة للدكة'), findsNothing);
    await _recordSubstitution(tester, '2', '30');
    expect(find.text('التبديلات — المنافس (1/6)'), findsOneWidget);
    await tester.tap(find.text('الفريق أ\nالفريق'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إضافة للدكة'), findsNothing);
    await _recordSubstitution(tester, '999', '99');
    expect(find.text('التبديلات — الفريق (1/6)'), findsOneWidget);
    expect(find.text('▼ #999 ⇄ ▲ #99'), findsOneWidget);

    final assessmentsTab = find.text('تقييم اللاعبات');
    await tester.ensureVisible(assessmentsTab);
    await tester.tap(assessmentsTab);
    await tester.pumpAndSettle();
    for (var index = 0; index < 5; index++) {
      await _addBenchPlayer(tester, '${20 + index}', 'بديلة $index');
    }
    final teamSubstitutionsTab = find.text('التبديلات (2)');
    await tester.ensureVisible(teamSubstitutionsTab);
    await tester.tap(teamSubstitutionsTab);
    await tester.pumpAndSettle();

    const outgoingNumbers = ['4', '5', '6', '8', '10'];
    for (var index = 0; index < outgoingNumbers.length; index++) {
      await _recordSubstitution(
        tester,
        outgoingNumbers[index],
        '${20 + index}',
      );
    }

    expect(find.text('التبديلات — الفريق (6/6)'), findsOneWidget);
    final saveSubstitution = tester.widget<IconButton>(
      find.byWidgetPredicate(
        (widget) =>
            widget is IconButton &&
            widget.tooltip == 'تسجيل التبديل وحفظ التشكيل',
      ),
    );
    expect(saveSubstitution.onPressed, isNull);
  });

  testWidgets('ratings roster is capped and displayed as 20 players', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LiveScoutingApp());
    await tester.pump();

    final assessmentsTab = find.text('تقييم اللاعبات');
    await tester.ensureVisible(assessmentsTab);
    await tester.tap(assessmentsTab);
    await tester.pumpAndSettle();
    expect(find.text('تقييم جميع اللاعبات (11/20)'), findsOneWidget);

    for (var index = 0; index < 9; index++) {
      await _addBenchPlayer(tester, '${20 + index}', 'بديلة $index');
    }

    final addButton = tester.widget<IconButton>(
      find.byWidgetPredicate(
        (widget) =>
            widget is IconButton && widget.tooltip == 'إضافة لاعبة للتقييم',
      ),
    );
    expect(addButton.onPressed, isNull);
  });

  testWidgets('cloud match data can be reopened after app restart', (
    WidgetTester tester,
  ) async {
    final repository = _MemoryMatchRepository();
    await tester.pumpWidget(LiveScoutingApp(matchRepository: repository));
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
    await tester.tap(find.text('بناء من الخلف'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(repository.records, hasLength(1));
    expect(repository.records.values.single['events'], hasLength(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(LiveScoutingApp(matchRepository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('المباريات المحفوظة'));
    await tester.pumpAndSettle();
    final savedMatch = find.textContaining('الصقور × النسور');
    expect(savedMatch, findsOneWidget);
    await tester.tap(savedMatch);
    await tester.pumpAndSettle();

    expect(find.text('أ: الصقور  0 - 0  ب: النسور'), findsOneWidget);
    expect(find.text('بناء من الخلف'), findsWidgets);
  });
}

class _MemoryMatchRepository implements MatchRepository {
  final Map<String, Map<String, dynamic>> records = {};
  final Map<String, String> titles = {};

  @override
  Future<List<SavedMatchSummary>> listMatches() async {
    return records.keys
        .map(
          (id) => SavedMatchSummary(
            id: id,
            title: titles[id]!,
            updatedAt: DateTime.utc(2026, 12, 25),
          ),
        )
        .toList();
  }

  @override
  Future<Map<String, dynamic>> loadMatch(String id) async {
    final record = records[id];
    if (record == null) {
      throw const FormatException('unknown match');
    }
    return record;
  }

  @override
  Future<void> saveMatch({
    required String id,
    required String title,
    required Map<String, dynamic> data,
  }) async {
    records[id] = data;
    titles[id] = title;
  }
}

Future<void> _addBenchPlayer(
  WidgetTester tester,
  String number,
  String name,
) async {
  final numberField = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.hintText == 'رقم',
  );
  final nameField = find.byWidgetPredicate(
    (widget) =>
        widget is TextField && widget.decoration?.hintText == 'اسم اللاعبة',
  );
  await tester.ensureVisible(numberField);
  await tester.enterText(numberField, number);
  await tester.enterText(nameField, name);
  final addButton = find.byTooltip('إضافة لاعبة للتقييم');
  await tester.ensureVisible(addButton);
  await tester.tap(addButton);
  await tester.pumpAndSettle();
}

Future<void> _recordSubstitution(
  WidgetTester tester,
  String outgoingNumber,
  String incomingNumber,
) async {
  final outgoingField = find.byWidgetPredicate(
    (widget) =>
        widget is TextField && widget.decoration?.hintText == 'رقم الخارجة',
  );
  final incomingField = find.byWidgetPredicate(
    (widget) =>
        widget is TextField && widget.decoration?.hintText == 'رقم الداخلة',
  );
  await tester.ensureVisible(outgoingField);
  await tester.enterText(outgoingField, outgoingNumber);
  await tester.enterText(incomingField, incomingNumber);
  final saveButton = find.byTooltip('تسجيل التبديل وحفظ التشكيل');
  await tester.ensureVisible(saveButton);
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}
