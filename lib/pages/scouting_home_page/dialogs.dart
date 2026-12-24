part of '../scouting_home_page.dart';

extension _DialogsSection on _ScoutingHomePageState {
  void _openMatchDialog() {
    final team = TextEditingController(text: _teamName);
    final opponent = TextEditingController(text: _opponentName);
    final comp = TextEditingController(text: _comp);
    final venue = TextEditingController(text: _venue);
    final date = TextEditingController(text: _date);
    final weather = TextEditingController(text: _weather);
    final inPoss = TextEditingController(text: _shapeInPoss);
    final outPoss = TextEditingController(text: _shapeOutPoss);
    final afterSubs = TextEditingController(text: _shapeAfterSubs);
    final strengths = TextEditingController(text: _proStrengths);
    final weaknesses = TextEditingController(text: _proWeaknesses);

    showDialog<void>(
      context: context,

      builder:
          (dialogContext) => AlertDialog(
            title: const Text('بيانات المباراة'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: team,
                      decoration: const InputDecoration(
                        labelText: 'اسم الفريق',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: opponent,
                      decoration: const InputDecoration(
                        labelText: 'اسم المنافس',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: comp,
                      decoration: const InputDecoration(labelText: 'البطولة'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: venue,
                      decoration: const InputDecoration(
                        labelText: 'الملعب / المكان',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: date,
                      decoration: const InputDecoration(labelText: 'التاريخ'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: weather,
                      decoration: const InputDecoration(labelText: 'الطقس'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: inPoss,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بالكرة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: outPoss,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بدون كرة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: afterSubs,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بعد التبديلات',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: strengths,
                      decoration: const InputDecoration(
                        labelText: 'نقاط القوة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: weaknesses,
                      decoration: const InputDecoration(
                        labelText: 'نقاط الضعف',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  _update(() {
                    _teamName =
                        team.text.trim().isEmpty ? 'الفريق' : team.text.trim();
                    _opponentName =
                        opponent.text.trim().isEmpty
                            ? 'المنافس'
                            : opponent.text.trim();
                    _comp = comp.text.trim();
                    _venue = venue.text.trim();
                    _date = date.text.trim();
                    _weather = weather.text.trim();
                    _shapeInPoss = inPoss.text.trim();
                    _shapeOutPoss = outPoss.text.trim();
                    _shapeAfterSubs = afterSubs.text.trim();
                    _proStrengths = strengths.text.trim();
                    _proWeaknesses = weaknesses.text.trim();
                  });
                  Navigator.pop(dialogContext);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
    );
  }

  void _openGoalDialog() {
    final minute = TextEditingController(text: _currentMinStr);
    final scorer = TextEditingController();
    final note = TextEditingController();
    bool forUs = true;
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('تسجيل هدف'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedButton<bool>(
                        segments: [
                          ButtonSegment(
                            value: true,
                            label: Text('الفريق أ — $_teamName'),
                          ),
                          ButtonSegment(
                            value: false,
                            label: Text('الفريق ب — $_opponentName'),
                          ),
                        ],
                        selected: {forUs},
                        onSelectionChanged:
                            (values) =>
                                setDialogState(() => forUs = values.first),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: minute,
                        decoration: const InputDecoration(labelText: 'الدقيقة'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: scorer,
                        decoration: const InputDecoration(
                          labelText: 'اللاعبة / الهداف',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: note,
                        decoration: const InputDecoration(labelText: 'ملاحظة'),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        _update(() {
                          _goals.insert(
                            0,
                            GoalRecord(
                              id: _uid(),
                              forUs: forUs,
                              minute:
                                  minute.text.trim().isEmpty
                                      ? _currentMinStr
                                      : minute.text.trim(),
                              scorer:
                                  scorer.text.trim().isEmpty
                                      ? 'غير محدد'
                                      : scorer.text.trim(),
                              type: 'لعب مفتوح',
                              note: note.text.trim(),
                            ),
                          );
                        });
                        _logQuickEvent(
                          'goal',
                          '⚽ هدف — ${forUs ? _teamName : _opponentName}',
                          player: scorer.text.trim(),
                        );
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('تسجيل'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _openPlayerDialog(PitchPlayer player) {
    final num = TextEditingController(text: player.num);
    final name = TextEditingController(text: player.name);
    final reason = TextEditingController(text: player.reason);
    final strengths = TextEditingController(text: player.strengths);
    final weaknesses = TextEditingController(text: player.weaknesses);
    var rating = player.rating;
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text('تعديل ${player.pos}'),
                  content: SizedBox(
                    width: 420,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: num,
                            decoration: const InputDecoration(
                              labelText: 'الرقم',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: name,
                            decoration: const InputDecoration(
                              labelText: 'الاسم',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: reason,
                            decoration: const InputDecoration(
                              labelText: 'سبب الخطورة (اختياري)',
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: rating,
                            decoration: const InputDecoration(
                              labelText: 'التقييم العام من 1 إلى 4',
                            ),
                            items:
                                [1, 2, 3, 4]
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text('$value / 4'),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (value) => setDialogState(
                                  () => rating = value ?? rating,
                                ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: strengths,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'نقاط القوة',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: weaknesses,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'نقاط الضعف',
                            ),
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: player.dangerous,
                            title: const Text('لاعبة خطيرة ⭐'),
                            onChanged:
                                (value) => setDialogState(
                                  () => player.dangerous = value ?? false,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        _update(() {
                          player.num =
                              num.text.trim().isEmpty ? '-' : num.text.trim();
                          player.name =
                              name.text.trim().isEmpty
                                  ? 'لاعب'
                                  : name.text.trim();
                          player.reason = reason.text.trim();
                          player.rating = rating;
                          player.strengths = strengths.text.trim();
                          player.weaknesses = weaknesses.text.trim();
                        });
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
          ),
    ).whenComplete(() {
      num.dispose();
      name.dispose();
      reason.dispose();
      strengths.dispose();
      weaknesses.dispose();
    });
  }

  void _openBenchPlayerDialog(BenchPlayer player) {
    final name = TextEditingController(text: player.name);
    final strengths = TextEditingController(text: player.strengths);
    final weaknesses = TextEditingController(text: player.weaknesses);
    var rating = player.rating;
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text('تقييم ${player.name}'),
                  content: SizedBox(
                    width: 420,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: name,
                            decoration: const InputDecoration(
                              labelText: 'الاسم',
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: rating,
                            decoration: const InputDecoration(
                              labelText: 'التقييم العام من 1 إلى 4',
                            ),
                            items:
                                [1, 2, 3, 4]
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text('$value / 4'),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (value) => setDialogState(
                                  () => rating = value ?? rating,
                                ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: strengths,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'نقاط القوة',
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: weaknesses,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'نقاط الضعف',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        _update(() {
                          player.name =
                              name.text.trim().isEmpty
                                  ? player.name
                                  : name.text.trim();
                          player.rating = rating;
                          player.strengths = strengths.text.trim();
                          player.weaknesses = weaknesses.text.trim();
                        });
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('حفظ التقييم'),
                    ),
                  ],
                ),
          ),
    ).whenComplete(() {
      name.dispose();
      strengths.dispose();
      weaknesses.dispose();
    });
  }

  void _openAddDangerDialog() {
    final name = TextEditingController();
    final pos = TextEditingController();
    final reason = TextEditingController();
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('إضافة لاعبة خطيرة'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pos,
                  decoration: const InputDecoration(labelText: 'المركز'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reason,
                  decoration: const InputDecoration(labelText: 'سبب الخطورة'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (name.text.trim().isEmpty) return;
                  _update(
                    () => _dangerousExtra.insert(
                      0,
                      DangerousExtra(
                        id: _uid(),
                        name: name.text.trim(),
                        pos:
                            pos.text.trim().isEmpty
                                ? 'غير محدد'
                                : pos.text.trim(),
                        reason: reason.text.trim(),
                      ),
                    ),
                  );
                  Navigator.pop(dialogContext);
                },
                child: const Text('إضافة'),
              ),
            ],
          ),
    );
  }
}
