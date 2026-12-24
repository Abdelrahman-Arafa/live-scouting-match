part of '../scouting_home_page.dart';

extension _MatchDetailsTabSection on _ScoutingHomePageState {
  Widget _buildGoalsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'الأهداف (${_goals.length})',
          dotColor: kGreen,
          trailing: FilledButton.icon(
            onPressed: _openGoalDialog,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('تسجيل هدف'),
          ),
          child:
              _goals.isEmpty
                  ? const Text(
                    'لا توجد أهداف مسجلة بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _goals
                            .map(
                              (goal) => ListTile(
                                dense: true,
                                leading: Text(
                                  goal.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '${goal.forUs ? _teamName : _opponentName} — ${goal.scorer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${goal.type}${goal.note.isNotEmpty ? ' • ${goal.note}' : ''}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'حذف الهدف',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: kMuted,
                                    size: 18,
                                  ),
                                  onPressed:
                                      () => _update(
                                        () => _goals.removeWhere(
                                          (item) => item.id == goal.id,
                                        ),
                                      ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
        ),
      ],
    );
  }

  Widget _buildPenaltiesTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'تسجيل ضربة جزاء',
          dotColor: kGold,
          child: Column(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('لنا')),
                  ButtonSegment(value: false, label: Text('للمنافس')),
                ],
                selected: {_penForUs},
                onSelectionChanged:
                    (values) => _update(() => _penForUs = values.first),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _penTakerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'منفذ / لاعبة',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: TextField(
                      controller: _penMinuteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'الدقيقة'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _penOutcome,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'النتيجة'),
                      items:
                          const [
                                'سُجّلت',
                                'تصدى لها الحارس',
                                'خارج المرمى',
                                'ارتطمت بالقائم',
                              ]
                              .map(
                                (outcome) => DropdownMenuItem(
                                  value: outcome,
                                  child: Text(outcome),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) =>
                              _update(() => _penOutcome = value ?? _penOutcome),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _penDirection,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'الاتجاه'),
                      items:
                          const ['يمين', 'وسط', 'يسار']
                              .map(
                                (direction) => DropdownMenuItem(
                                  value: direction,
                                  child: Text(direction),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => _update(
                            () => _penDirection = value ?? _penDirection,
                          ),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _penNoteCtrl,
                decoration: const InputDecoration(labelText: 'ملاحظة'),
              ),
              if (_penOutcome == 'سُجّلت')
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _penAutoGoal,
                  onChanged:
                      (value) => _update(() => _penAutoGoal = value ?? false),
                  title: const Text('إضافة الهدف تلقائيًا إلى سجل الأهداف'),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _recordPenalty,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ ضربة الجزاء'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'سجل ضربات الجزاء (${_penalties.length})',
          dotColor: kRed,
          child:
              _penalties.isEmpty
                  ? const Text(
                    'لا توجد ضربات جزاء مسجلة بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _penalties
                            .map(
                              (penalty) => ListTile(
                                dense: true,
                                leading: Text(
                                  penalty.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '${penalty.forUs ? _teamName : _opponentName} — ${penalty.taker}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${penalty.outcome} • ${penalty.direction}'
                                  '${penalty.note.isNotEmpty ? ' • ${penalty.note}' : ''}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'حذف ضربة الجزاء',
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: kMuted,
                                    size: 18,
                                  ),
                                  onPressed:
                                      () => _update(
                                        () => _penalties.removeWhere(
                                          (item) => item.id == penalty.id,
                                        ),
                                      ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
        ),
      ],
    );
  }

  void _recordPenalty() {
    final minute =
        _penMinuteCtrl.text.trim().isEmpty
            ? _currentMinStr
            : _penMinuteCtrl.text.trim();
    final taker =
        _penTakerCtrl.text.trim().isEmpty
            ? 'غير محدد'
            : _penTakerCtrl.text.trim();
    final note = _penNoteCtrl.text.trim();
    final scored = _penOutcome == 'سُجّلت';

    _update(() {
      _penalties.insert(
        0,
        PenaltyRecord(
          id: _uid(),
          forUs: _penForUs,
          minute: minute,
          taker: taker,
          outcome: _penOutcome,
          direction: _penDirection,
          note: note,
        ),
      );
      if (scored && _penAutoGoal) {
        _goals.insert(
          0,
          GoalRecord(
            id: _uid(),
            forUs: _penForUs,
            minute: minute,
            scorer: taker,
            type: 'ركلة جزاء',
            note: note,
          ),
        );
      }
    });

    _logQuickEvent(
      scored ? 'goal' : 'alert',
      scored
          ? (_penForUs ? '⚽ هدف من ركلة جزاء' : '⚽ هدف منافس من ركلة جزاء')
          : 'ركلة جزاء: $_penOutcome',
      player: taker,
      note: 'الاتجاه: $_penDirection${note.isNotEmpty ? ' • $note' : ''}',
      fromTab: true,
    );
    _penTakerCtrl.clear();
    _penMinuteCtrl.clear();
    _penNoteCtrl.clear();
  }

  Widget _buildTransitionsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'التحولات الهجومية',
          dotColor: kGreen,
          child: Column(
            children: [
              _transitionCounter(
                label: 'بناء من الخلف',
                count: _offBuildUp,
                color: kGreen,
                onPressed:
                    () => _recordTransition(
                      'attack',
                      'بناء من الخلف',
                      () => _offBuildUp++,
                    ),
              ),
              _transitionCounter(
                label: 'ضغط عالٍ',
                count: _offHighPress,
                color: kBlue,
                onPressed:
                    () => _recordTransition(
                      'transition',
                      'ضغط عالٍ',
                      () => _offHighPress++,
                    ),
              ),
              _transitionCounter(
                label: 'هجمة مرتدة سريعة',
                count: _offFastBreak,
                color: kPurple,
                onPressed:
                    () => _recordTransition(
                      'transition',
                      'هجمة مرتدة سريعة',
                      () => _offFastBreak++,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'التحولات الدفاعية',
          dotColor: kRed,
          child: Column(
            children: [
              _transitionCounter(
                label: 'استعادة سريعة للكرة',
                count: _defRecovery,
                color: kGreen,
                onPressed:
                    () => _recordTransition(
                      'defense',
                      'استعادة سريعة للكرة',
                      () => _defRecovery++,
                    ),
              ),
              _transitionCounter(
                label: 'انكشاف بعد فقد الكرة',
                count: _defExposed,
                color: kRed,
                onPressed:
                    () => _recordTransition(
                      'defense',
                      'انكشاف بعد فقد الكرة',
                      () => _defExposed++,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _transitionCounter({
    required String label,
    required int count,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.18),
        child: Text(
          '$count',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
      trailing: IconButton.filledTonal(
        tooltip: 'تسجيل $label',
        onPressed: onPressed,
        icon: const Icon(Icons.add),
      ),
    );
  }

  void _recordTransition(String category, String label, VoidCallback update) {
    _update(update);
    _logQuickEvent(category, label, fromTab: true);
  }
}
