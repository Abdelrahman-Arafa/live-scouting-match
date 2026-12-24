import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_scouting_match/models/match_report_document.dart';
import 'package:live_scouting_match/services/pdf_report_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a PDF containing a report page for Arabic match data', () async {
    final bytes = await PdfReportService().buildPdf(
      const MatchReportDocument(
        title: 'تقرير سكاوتينج',
        subtitle: 'الفريق 1 - 0 المنافس',
        sections: [
          MatchReportSection(
            title: 'الأهداف',
            columns: ['الدقيقة', 'اللاعبة'],
            rows: [
              ['35', 'لاعبة الفريق'],
            ],
          ),
        ],
      ),
    );

    expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('splits long report tables across PDF pages', () async {
    final rows = List.generate(
      45,
      (index) => ['$index', 'لاعبة رقم $index', 'تحليل تكتيكي للمباراة'],
    );
    final service = PdfReportService();
    final singlePageBytes = await service.buildPdf(
      const MatchReportDocument(
        title: 'تقرير المباراة',
        subtitle: 'اختبار تقرير متعدد الصفحات',
        sections: [
          MatchReportSection(
            title: 'سجل الفرص',
            columns: ['الدقيقة', 'اللاعبة', 'التفاصيل'],
            rows: [
              ['1', 'لاعبة', 'تحليل تكتيكي'],
            ],
          ),
        ],
      ),
    );
    final bytes = await service.buildPdf(
      MatchReportDocument(
        title: 'تقرير المباراة',
        subtitle: 'اختبار تقرير متعدد الصفحات',
        sections: [
          MatchReportSection(
            title: 'سجل الفرص',
            columns: const ['الدقيقة', 'اللاعبة', 'التفاصيل'],
            rows: rows,
          ),
        ],
      ),
    );

    expect(bytes.length, greaterThan(singlePageBytes.length * 2));
  });
}
