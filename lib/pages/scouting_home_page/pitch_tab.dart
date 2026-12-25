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
        const SizedBox(height: 10),
      ],
    );
  }
}
