part of '../scouting_home_page.dart';

extension _ReportTabSection on _ScoutingHomePageState {
  // Tab 5: Subs, Dangerous Players & Goals
  // -------------------------------------------------------------------------
  Widget _buildSubsAndDangerTab() {
    final starred = _lineup.where((p) => p.dangerous).toList();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'أخطر اللاعبات (${starred.length + _dangerousExtra.length})',
          dotColor: kGold,
          trailing: TextButton(
            onPressed: _openAddDangerDialog,
            child: const Text('+ إضافة', style: TextStyle(color: kGold)),
          ),
          child: Column(
            children: [
              if (starred.isEmpty && _dangerousExtra.isEmpty)
                const Text(
                  'ميّز أي لاعبة بـ ⭐ من الملعب أو اضغط "+ إضافة".',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
              ...starred.map(
                (p) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.star, color: kGold),
                  title: Text(
                    '#${p.num} (${p.pos}) ${p.name}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    p.reason.isEmpty ? 'عنصر خطير' : p.reason,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              ..._dangerousExtra.map(
                (d) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.star, color: kGold),
                  title: Text(
                    '${d.name} (${d.pos})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    d.reason,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed:
                        () => _update(
                          () =>
                              _dangerousExtra.removeWhere((x) => x.id == d.id),
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'سجل التبديلات (${_subs.length})',
          dotColor: kRed,
          child:
              _subs.isEmpty
                  ? const Text(
                    'لا توجد تبديلات بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _subs
                            .map(
                              (s) => ListTile(
                                dense: true,
                                leading: Text(
                                  s.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '▼ ${s.outPlayer} ⇄ ▲ ${s.inPlayer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle:
                                    s.shift.isNotEmpty ? Text(s.shift) : null,
                              ),
                            )
                            .toList(),
                  ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'الأهداف (${_goals.length})',
          dotColor: kGreen,
          child:
              _goals.isEmpty
                  ? const Text(
                    'لا توجد أهداف بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _goals
                            .map(
                              (g) => ListTile(
                                dense: true,
                                leading: Text(
                                  g.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '⚽ ${g.forUs ? _teamName : _opponentName} — ${g.scorer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${g.type}${g.note.isNotEmpty ? ' • ${g.note}' : ''}',
                                ),
                              ),
                            )
                            .toList(),
                  ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Tab 6: Report Preview & Export
  // -------------------------------------------------------------------------
  MatchReportDocument _buildReportDocument() {
    final xgTotal = _chances
        .fold<double>(0, (total, chance) => total + chance.xg)
        .toStringAsFixed(2);
    final reportSections = <MatchReportSection>[
      MatchReportSection(
        title: 'ملخص المباراة والخطة',
        columns: const ['البيان', 'التفاصيل'],
        rows: [
          [
            'الفريقان والنتيجة',
            '$_teamName $_scoreUs - $_scoreOpp $_opponentName',
          ],
          ['المسابقة والتاريخ', '$_comp • $_date'],
          ['الملعب والطقس', '$_venue • $_weather'],
          ['الوقت', '$_half • $_clockText'],
          ['تشكيل الفريق أ', _teamAFormation],
          ['تشكيل الفريق ب', _teamBFormation],
          ['الشكل بالكرة', _shapeInPoss],
          ['الشكل بدون كرة', _shapeOutPoss],
          ['الشكل بعد التبديلات', _shapeAfterSubs],
          ['نقاط قوة الفريق', _proStrengths],
          ['نقاط ضعف الفريق', _proWeaknesses],
          ['إجمالي xG', xgTotal],
        ],
        columnWeights: const [0.8, 2.2],
      ),
      MatchReportSection(
        title: 'الأهداف — منفصلة عن جدول الفرص',
        columns: const ['الدقيقة', 'الفريق', 'المسجلة', 'النوع', 'ملاحظة'],
        rows:
            _goals
                .map(
                  (goal) => [
                    goal.minute,
                    goal.forUs ? _teamName : _opponentName,
                    goal.scorer,
                    goal.type,
                    goal.note,
                  ],
                )
                .toList(),
        columnWeights: const [0.55, 1, 1.2, 0.9, 1.4],
      ),
      MatchReportSection(
        title: 'جدول الفرص والتسديدات',
        columns: const [
          'الدقيقة',
          'المسدد',
          'صانع الفرصة',
          'L/C/R',
          'IN/OUT',
          'المنطقة',
          'الجودة',
          'النوع',
          'النتيجة',
          'البداية التكتيكية',
          'xG',
        ],
        rows:
            _chances
                .map(
                  (chance) => [
                    chance.minute,
                    chance.shooter,
                    chance.assist.isEmpty ? '—' : chance.assist,
                    chance.lane,
                    chance.finish,
                    chance.zone,
                    chance.quality,
                    '${chance.type} • ${chance.body}',
                    chance.outcome,
                    chance.tacticalStarts.join('، '),
                    chance.xg.toStringAsFixed(2),
                  ],
                )
                .toList(),
        columnWeights: const [
          0.55,
          0.9,
          0.9,
          0.45,
          0.5,
          1,
          0.65,
          0.85,
          0.9,
          1.35,
          0.5,
        ],
      ),
      MatchReportSection(
        title: 'التحولات الهجومية والدفاعية',
        columns: const ['النوع', 'العدد'],
        rows: [
          ['بناء من الخلف', '$_offBuildUp'],
          ['ضغط عالٍ', '$_offHighPress'],
          ['هجمات مرتدة', '$_offFastBreak'],
          ['استعادة الكرة', '$_defRecovery'],
          ['انكشاف بعد فقد الكرة', '$_defExposed'],
        ],
        columnWeights: const [2, 1],
      ),
      MatchReportSection(
        title: 'الأخطاء والبطاقات',
        columns: const [
          'الدقيقة',
          'الفريق المتضرر',
          'المتضررة',
          'المرتكبة',
          'النوع',
          'البطاقة',
          'المنطقة',
          'ملاحظة',
        ],
        rows:
            _fouls
                .map(
                  (foul) => [
                    foul.minute,
                    foul.forUs ? _teamName : _opponentName,
                    foul.fouledPlayer,
                    foul.foulingPlayer,
                    foul.type,
                    foul.card,
                    foul.location,
                    foul.note,
                  ],
                )
                .toList(),
      ),
      MatchReportSection(
        title: 'الكرات الثابتة',
        columns: const [
          'الدقيقة',
          'النوع',
          'التنفيذ',
          'المنطقة',
          'المنفذ',
          'الرقابة',
          'تأمين المرتدة',
          'النتيجة',
          'ملاحظة',
          'تهديد',
        ],
        rows:
            _setPieces
                .map(
                  (piece) => [
                    piece.minute,
                    piece.type,
                    piece.delivery,
                    piece.zone,
                    piece.taker,
                    piece.marking,
                    piece.restDef,
                    piece.outcome,
                    piece.note,
                    piece.threat ? 'نعم' : 'لا',
                  ],
                )
                .toList(),
        columnWeights: const [0.55, 0.8, 1.1, 0.9, 0.9, 0.8, 1, 1, 1.2, 0.5],
      ),
      MatchReportSection(
        title: 'ضربات الجزاء',
        columns: const [
          'الدقيقة',
          'الفريق',
          'المنفذة',
          'النتيجة',
          'الاتجاه',
          'ملاحظة',
        ],
        rows:
            _penalties
                .map(
                  (penalty) => [
                    penalty.minute,
                    penalty.forUs ? _teamName : _opponentName,
                    penalty.taker,
                    penalty.outcome,
                    penalty.direction,
                    penalty.note,
                  ],
                )
                .toList(),
      ),
      MatchReportSection(
        title: 'أخطر لاعبات المنافس',
        columns: const ['اللاعبة', 'المركز', 'سبب الخطورة'],
        rows: [
          for (final player in _teamALineup.where((player) => player.dangerous))
            [player.name, player.pos, player.reason],
          for (final player in _teamBLineup.where((player) => player.dangerous))
            [player.name, player.pos, player.reason],
          for (final player in _dangerousExtra)
            [player.name, player.pos, player.reason],
        ],
      ),
      MatchReportSection(
        title: 'التبديلات',
        columns: const [
          'الدقيقة',
          'الفريق',
          'الخارجة',
          'الداخلة',
          'التغيير التكتيكي',
        ],
        rows:
            _subs
                .map(
                  (sub) => [
                    sub.minute,
                    sub.team == 'A' ? _teamName : _opponentName,
                    sub.outPlayer,
                    sub.inPlayer,
                    sub.shift,
                  ],
                )
                .toList(),
      ),
      MatchReportSection(
        title: 'تقييم اللاعبات ونقاط القوة والضعف',
        columns: const [
          'الفريق',
          'الرقم',
          'اللاعبة',
          'المركز',
          'التقييم / 4',
          'نقاط القوة',
          'نقاط الضعف',
          'الأخطر',
        ],
        rows: [
          for (final player in _teamALineup)
            [
              'أ',
              '#${player.num}',
              player.name,
              player.pos,
              '${player.rating} / 4',
              player.strengths,
              player.weaknesses,
              player.dangerous ? 'نعم' : 'لا',
            ],
          for (final player in _teamBLineup)
            [
              'ب',
              '#${player.num}',
              player.name,
              player.pos,
              '${player.rating} / 4',
              player.strengths,
              player.weaknesses,
              player.dangerous ? 'نعم' : 'لا',
            ],
          for (final player in _teamABench)
            [
              'أ - دكة',
              '#${player.num}',
              player.name,
              player.pos,
              '${player.rating} / 4',
              player.strengths,
              player.weaknesses,
              'لا',
            ],
          for (final player in _teamBBench)
            [
              'ب - دكة',
              '#${player.num}',
              player.name,
              player.pos,
              '${player.rating} / 4',
              player.strengths,
              player.weaknesses,
              'لا',
            ],
        ],
      ),
      MatchReportSection(
        title: 'الأحداث التكتيكية المسجلة',
        columns: const ['الدقيقة', 'النوع', 'الحدث', 'اللاعبة', 'ملاحظة'],
        rows:
            _events
                .map(
                  (event) => [
                    event.minute,
                    event.cat,
                    event.label,
                    event.player,
                    event.note,
                  ],
                )
                .toList(),
      ),
    ];

    return MatchReportDocument(
      title:
          'تقرير سكاوتينج: $_teamName ($_scoreUs - $_scoreOpp) $_opponentName',
      subtitle: [
        _comp,
        _date,
        _venue,
        '$_half $_clockText',
      ].where((value) => value.isNotEmpty).join(' | '),
      sections: reportSections,
    );
  }

  String _buildReportText() {
    final document = _buildReportDocument();
    return [
      document.title,
      document.subtitle,
      for (final section in document.sections) ...[
        '',
        section.title,
        section.columns.join(' | '),
        for (final row in section.rows) row.join(' | '),
      ],
    ].join('\n');
  }

  Future<void> _sharePdfReport() async {
    try {
      await PdfReportService().share(_buildReportDocument());
      if (mounted) _toast('تم تجهيز التقرير للمشاركة');
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not share scouting report PDF: $error\n$stackTrace');
      if (mounted) _toast('تعذر تجهيز التقرير PDF: $error');
    }
  }

  Widget _buildReportTab() {
    final report = _buildReportText();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'التقرير الجاهز',
          dotColor: kGold,
          trailing: Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'مشاركة أو حفظ تقرير PDF',
                onPressed: _sharePdfReport,
                icon: const Icon(Icons.picture_as_pdf, color: kRed),
              ),
              IconButton(
                tooltip: 'نسخ التقرير النصي',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: report));
                  _toast('تم نسخ التقرير');
                },
                icon: const Icon(Icons.copy, size: 18, color: kGold),
              ),
            ],
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kBgElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SelectableText(
              report,
              style: const TextStyle(fontSize: 12, height: 1.45),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required Color dotColor,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
