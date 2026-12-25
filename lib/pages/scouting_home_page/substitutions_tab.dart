part of '../scouting_home_page.dart';

extension _SubstitutionsTabSection on _ScoutingHomePageState {
  Widget _buildSubstitutionsTab() {
    final teamSubs = _subs.where((sub) => sub.team == _pitchTeam).toList();
    final limitReached = teamSubs.length >= 6;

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
          title: 'التبديلات — $_activeTeamName (${teamSubs.length}/6)',
          dotColor: kBlue,
          child: Row(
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
                onPressed: limitReached ? null : _recordSubstitution,
                icon: const Icon(Icons.save_outlined),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const SizedBox(height: 10),
        _card(
          title: 'سجل تبديلات $_activeTeamName (${teamSubs.length})',
          dotColor: kRed,
          child:
              teamSubs.isEmpty
                  ? const Text(
                    'لا توجد تبديلات بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        teamSubs
                            .map(
                              (sub) => ListTile(
                                dense: true,
                                leading: Text(
                                  sub.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '▼ ${sub.outPlayer} ⇄ ▲ ${sub.inPlayer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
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

  void _recordSubstitution() {
    final teamSubs = _subs.where((sub) => sub.team == _pitchTeam);
    if (teamSubs.length >= 6) {
      _toast('وصل الفريق إلى الحد الأقصى: 6 تبديلات');
      return;
    }

    final outNum = _inSubOutCtrl.text.trim().replaceAll('#', '');
    final inNum = _inSubInCtrl.text.trim().replaceAll('#', '');
    if (outNum.isEmpty || inNum.isEmpty) {
      _toast('اكتبي رقم اللاعبة الخارجة والداخلة');
      return;
    }

    final slot =
        _lineup
            .where(
              (player) => player.num == outNum || player.subInNum == outNum,
            )
            .firstOrNull;
    final substitute =
        _bench.where((player) => player.num == inNum).firstOrNull;
    if (substitute?.entered ?? false) {
      _toast('هذه اللاعبة شاركت بالفعل');
      return;
    }

    final outPlayer = _resolveByNum(outNum);
    final inPlayer = _resolveByNum(inNum);
    final minute = _currentMinStr;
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
      if (slot != null && !slot.subbed) {
        slot.subbed = true;
        slot.subMin = minute;
        slot.subOutLabel = '#$outNum';
        slot.subInNum = inNum;
        slot.subInName = substitute?.name ?? '#$inNum';
        slot.subInId = substitute?.id;
        if (substitute != null) {
          substitute.entered = true;
          substitute.enteredMin = minute;
        }
        _pitchMode = 'after';
        _storeAfterLineup();
      }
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
}
