part of '../scouting_home_page.dart';

extension _PitchTabSection on _ScoutingHomePageState {
  Widget _buildPitchTab() {
    final lineup = _pitchDisplayLineup;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'اختيار الفريق',
          dotColor: kGold,
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text('الفريق أ\n$_teamName'),
                  selected: _pitchTeam == 'A',
                  onSelected: (_) => _update(() => _pitchTeam = 'A'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text('الفريق ب\n$_opponentName'),
                  selected: _pitchTeam == 'B',
                  onSelected: (_) => _update(() => _pitchTeam = 'B'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'الملعب — $_activeTeamName',
          dotColor: kGold,
          trailing: DropdownButton<String>(
            value: _formation,
            dropdownColor: kCard,
            underline: const SizedBox.shrink(),
            items:
                kFormations.keys
                    .map(
                      (formation) => DropdownMenuItem(
                        value: formation,
                        child: Text(
                          formation,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (formation) {
              if (formation == null) return;
              _update(() {
                _formation = formation;
                _lineup = _buildLineup(formation, prev: _lineup);
                if (_hasSavedAfterLineup) _storeAfterLineup();
              });
            },
          ),
          child: Column(
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'starting',
                    label: Text('التشكيل الأساسي'),
                  ),
                  ButtonSegment(value: 'after', label: Text('بعد التبديلات')),
                ],
                selected: {_pitchMode},
                onSelectionChanged:
                    (values) => _update(() => _pitchMode = values.first),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _update(_storeAfterLineup);
                    _toast('تم حفظ تشكيل $_activeTeamName بعد التبديلات');
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ شكل ما بعد التبديلات'),
                ),
              ),
              if (_hasSavedAfterLineup)
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'تم حفظ شكل ما بعد التبديلات',
                    style: TextStyle(color: kGreen, fontSize: 11),
                  ),
                ),
              const SizedBox(height: 10),
              AspectRatio(
                aspectRatio: 68 / 92,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF0D221D),
                        Color(0xFF102B24),
                        Color(0xFF0D221D),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    border: Border.all(
                      color: const Color(0xFF2A4B44),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: LayoutBuilder(
                    builder:
                        (context, constraints) => Stack(
                          children: [
                            CustomPaint(
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                              painter: PitchPainter(),
                            ),
                            ...lineup.map((player) {
                              final isSubstitute =
                                  _pitchMode == 'after' &&
                                  _bench.any(
                                    (benchPlayer) =>
                                        benchPlayer.id == player.id,
                                  );
                              return Positioned(
                                left: player.x * constraints.maxWidth - 36,
                                top: player.y * constraints.maxHeight - 26,
                                width: 72,
                                child: GestureDetector(
                                  onTap: () {
                                    final benchPlayer =
                                        _bench
                                            .where(
                                              (item) => item.id == player.id,
                                            )
                                            .firstOrNull;
                                    if (benchPlayer != null) {
                                      _openBenchPlayerDialog(benchPlayer);
                                    } else {
                                      _openPlayerDialog(player);
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: kCard,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color:
                                                isSubstitute
                                                    ? kRed
                                                    : (player.dangerous
                                                        ? kGold
                                                        : kBlue),
                                            width: 2.2,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          player.num,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.only(top: 2),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kBg.withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          player.name,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (isSubstitute)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: kRed,
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                          ),
                                          child: Text(
                                            'بديلة • ${player.rating}/4',
                                            style: const TextStyle(
                                              fontSize: 8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'اضغطي على لاعبة لتعديل بياناتها وتقييمها.',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'التبديلات — $_activeTeamName',
          dotColor: kBlue,
          child: _inlineSubRow(),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'دكة $_activeTeamName (${_bench.length})',
          dotColor: kRed,
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: TextField(
                      controller: _benchNumCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'رقم'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  SizedBox(
                    width: 68,
                    child: TextField(
                      controller: _benchPosCtrl,
                      decoration: const InputDecoration(hintText: 'مركز'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextField(
                      controller: _benchNameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'اسم البديلة',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: 'إضافة للدكة',
                    style: IconButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kBg,
                    ),
                    onPressed: _addBenchPlayer,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_bench.isEmpty)
                const Text(
                  'الدكة فارغة. أضيفي اللاعبات هنا لتسجيل التبديلات.',
                  style: TextStyle(color: kMuted, fontSize: 12),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      _bench
                          .map(
                            (player) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Chip(
                                  backgroundColor:
                                      player.entered
                                          ? kRed.withValues(alpha: 0.2)
                                          : kBgElevated,
                                  label: Text(
                                    '#${player.num} ${player.name}'
                                    '${player.entered ? ' • شاركت ${player.enteredMin}' : ''}'
                                    ' • ${player.rating}/4',
                                  ),
                                  onDeleted:
                                      () => _update(
                                        () => _bench.removeWhere(
                                          (item) => item.id == player.id,
                                        ),
                                      ),
                                ),
                                IconButton(
                                  tooltip: 'تعديل ${player.name}',
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  onPressed:
                                      () => _openBenchPlayerDialog(player),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _inlineSubRow() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _inSubOutCtrl,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'رقم الخارجة',
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _inSubInCtrl,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'رقم الداخلة',
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          tooltip: 'تسجيل التبديل وحفظ التشكيل',
          style: IconButton.styleFrom(
            backgroundColor: kGold,
            foregroundColor: kBg,
          ),
          onPressed: _recordSubstitution,
          icon: const Icon(Icons.save_outlined),
        ),
      ],
    );
  }

  void _recordSubstitution() {
    final outNum = _inSubOutCtrl.text.trim().replaceAll('#', '');
    final inNum = _inSubInCtrl.text.trim().replaceAll('#', '');
    if (outNum.isEmpty || inNum.isEmpty) {
      _toast('اكتبي رقم اللاعبة الخارجة والداخلة');
      return;
    }

    final slot = _lineup.where(
      (player) => player.num == outNum || player.subInNum == outNum,
    );
    if (slot.isEmpty) {
      _toast('رقم اللاعبة الخارجة غير موجود في الملعب');
      return;
    }
    final incoming = _bench.where((player) => player.num == inNum);
    if (incoming.isEmpty) {
      _toast('أضيفي اللاعبة الداخلة إلى الدكة أولًا');
      return;
    }

    final outPlayer = _resolveByNum(outNum);
    final inPlayer = _resolveByNum(inNum);
    final minute = _currentMinStr;
    final substitute = incoming.first;
    _update(() {
      _subs.insert(
        0,
        SubRecord(
          id: _uid(),
          minute: minute,
          outPlayer: outPlayer,
          inPlayer: inPlayer,
          team: _pitchTeam,
        ),
      );
      final currentSlot = slot.first;
      currentSlot.subbed = true;
      currentSlot.subMin = minute;
      currentSlot.subOutLabel = '#$outNum';
      currentSlot.subInNum = substitute.num;
      currentSlot.subInName = substitute.name;
      currentSlot.subInId = substitute.id;
      substitute.entered = true;
      substitute.enteredMin = minute;
      _pitchMode = 'after';
      _storeAfterLineup();
    });
    _logQuickEvent(
      'sub',
      'تبديل — $_activeTeamName',
      player: '$outPlayer ← $inPlayer',
      fromTab: true,
    );
    _inSubOutCtrl.clear();
    _inSubInCtrl.clear();
    _toast('تم حفظ شكل $_activeTeamName بعد التبديل');
  }

  void _addBenchPlayer() {
    final num = _benchNumCtrl.text.trim();
    final name = _benchNameCtrl.text.trim();
    if (num.isEmpty || name.isEmpty) {
      _toast('أدخلي رقم واسم اللاعبة');
      return;
    }
    _update(() {
      _bench.add(
        BenchPlayer(
          id: _uid(),
          num: num,
          pos:
              _benchPosCtrl.text.trim().isEmpty
                  ? 'SUB'
                  : _benchPosCtrl.text.trim(),
          name: name,
        ),
      );
    });
    _benchNumCtrl.clear();
    _benchPosCtrl.clear();
    _benchNameCtrl.clear();
  }
}
