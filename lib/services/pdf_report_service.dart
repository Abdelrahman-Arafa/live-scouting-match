import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/match_report_document.dart';

class PdfReportService {
  static const double _pageWidth = 595;
  static const double _pageHeight = 842;
  static const double _pageScale = 2;
  static const double _margin = 24;
  static const double _contentWidth = _pageWidth - (_margin * 2);

  Future<void> share(MatchReportDocument report) async {
    final bytes = await buildPdf(report);
    await Printing.sharePdf(bytes: bytes, filename: 'live-scouting-report.pdf');
  }

  Future<Uint8List> buildPdf(MatchReportDocument report) async {
    final renderer = _ReportPageRenderer(report);
    final pageImages = await renderer.render();
    final document = pw.Document();

    for (final imageBytes in pageImages) {
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build:
              (_) => pw.Image(
                pw.MemoryImage(imageBytes),
                width: PdfPageFormat.a4.width,
                height: PdfPageFormat.a4.height,
                fit: pw.BoxFit.fill,
              ),
        ),
      );
    }

    return document.save();
  }
}

class _ReportPageRenderer {
  final MatchReportDocument report;
  final List<Uint8List> _pages = [];
  _ReportCanvasPage? _page;
  double _y = 0;

  _ReportPageRenderer(this.report);

  Future<List<Uint8List>> render() async {
    _startPage();
    for (final section in report.sections) {
      _drawSection(section);
    }
    await _finishPage();
    return _pages;
  }

  void _startPage() {
    _page = _ReportCanvasPage();
    _page!.drawText(
      report.title,
      left: PdfReportService._margin,
      top: 24,
      width: PdfReportService._contentWidth,
      fontSize: 18,
      bold: true,
      color: const Color(0xFF10213D),
      maxLines: 2,
    );
    _page!.drawText(
      report.subtitle,
      left: PdfReportService._margin,
      top: 64,
      width: PdfReportService._contentWidth,
      fontSize: 9,
      color: const Color(0xFF475569),
      maxLines: 2,
    );
    _y = 96;
  }

  void _drawSection(MatchReportSection section) {
    if (_y + 60 > PdfReportService._pageHeight - PdfReportService._margin) {
      _startPage();
    }

    _page!.drawText(
      section.title,
      left: PdfReportService._margin,
      top: _y,
      width: PdfReportService._contentWidth,
      fontSize: 13,
      bold: true,
      color: const Color(0xFFB45309),
      maxLines: 1,
    );
    _y += 23;

    if (section.columns.isNotEmpty) {
      _drawTableRow(section, section.columns, header: true);
      if (section.rows.isEmpty) {
        _drawTableRow(
          section,
          List.generate(
            section.columns.length,
            (index) => index == 0 ? 'لا توجد بيانات مسجلة' : '',
          ),
          shade: true,
        );
      }
      for (var index = 0; index < section.rows.length; index++) {
        final row = section.rows[index];
        final height = _rowHeight(section, row);
        if (_y + height >
            PdfReportService._pageHeight - PdfReportService._margin) {
          _startPage();
          _page!.drawText(
            section.title,
            left: PdfReportService._margin,
            top: _y,
            width: PdfReportService._contentWidth,
            fontSize: 11,
            bold: true,
            color: const Color(0xFFB45309),
            maxLines: 1,
          );
          _y += 20;
          _drawTableRow(section, section.columns, header: true);
        }
        _drawTableRow(section, row, shade: index.isEven);
      }
    }
    _y += 14;
  }

  double _rowHeight(MatchReportSection section, List<String> cells) {
    final widths = _columnWidths(section);
    var maxHeight = 0.0;
    for (var index = 0; index < cells.length; index++) {
      final painter = _cellPainter(
        cells[index],
        width: widths[index] - 8,
        fontSize: 8,
      );
      maxHeight = maxHeight > painter.height ? maxHeight : painter.height;
    }
    return (maxHeight + 10).clamp(24, 52).toDouble();
  }

  void _drawTableRow(
    MatchReportSection section,
    List<String> values, {
    bool header = false,
    bool shade = false,
  }) {
    final widths = _columnWidths(section);
    final height = header ? 28.0 : _rowHeight(section, values);
    var right = PdfReportService._pageWidth - PdfReportService._margin;
    for (var index = 0; index < values.length; index++) {
      final width = widths[index];
      final left = right - width;
      _page!.drawCell(
        values[index],
        left: left,
        top: _y,
        width: width,
        height: height,
        header: header,
        shade: shade,
      );
      right = left;
    }
    _y += height;
  }

  List<double> _columnWidths(MatchReportSection section) {
    final columnCount = section.columns.length;
    final weights =
        section.columnWeights.length == columnCount
            ? section.columnWeights
            : List<double>.filled(columnCount, 1);
    final weightTotal = weights.fold<double>(
      0,
      (total, weight) => total + weight,
    );
    return weights
        .map((weight) => PdfReportService._contentWidth * weight / weightTotal)
        .toList();
  }

  TextPainter _cellPainter(
    String text, {
    required double width,
    required double fontSize,
    bool bold = false,
    Color color = const Color(0xFF1E293B),
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: 3,
      ellipsis: '…',
    )..layout(maxWidth: width);
    return painter;
  }

  Future<void> _finishPage() async {
    final image = await _page!.toPng();
    _pages.add(image);
  }
}

class _ReportCanvasPage {
  final ui.PictureRecorder _recorder = ui.PictureRecorder();
  late final ui.Canvas _canvas;

  _ReportCanvasPage() {
    _canvas =
        ui.Canvas(_recorder)
          ..scale(PdfReportService._pageScale)
          ..drawColor(const Color(0xFFFFFFFF), ui.BlendMode.src);
  }

  void drawText(
    String text, {
    required double left,
    required double top,
    required double width,
    required double fontSize,
    bool bold = false,
    Color color = const Color(0xFF1E293B),
    int maxLines = 3,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: width);
    painter.paint(_canvas, Offset(left, top));
  }

  void drawCell(
    String text, {
    required double left,
    required double top,
    required double width,
    required double height,
    required bool header,
    required bool shade,
  }) {
    final background =
        header
            ? const Color(0xFF1E3A5F)
            : (shade ? const Color(0xFFF1F5F9) : const Color(0xFFFFFFFF));
    _canvas.drawRect(
      Rect.fromLTWH(left, top, width, height),
      Paint()..color = background,
    );
    _canvas.drawRect(
      Rect.fromLTWH(left, top, width, height),
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: header ? const Color(0xFFFFFFFF) : const Color(0xFF1E293B),
          fontSize: header ? 7.5 : 8,
          fontWeight: header ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      maxLines: 3,
      ellipsis: '…',
    )..layout(maxWidth: width - 8);
    painter.paint(
      _canvas,
      Offset(left + 4, top + (height - painter.height) / 2),
    );
  }

  Future<Uint8List> toPng() async {
    final picture = _recorder.endRecording();
    final image = await picture.toImage(
      (PdfReportService._pageWidth * PdfReportService._pageScale).round(),
      (PdfReportService._pageHeight * PdfReportService._pageScale).round(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) {
      throw StateError('Could not encode the PDF report page.');
    }
    return byteData.buffer.asUint8List();
  }
}
