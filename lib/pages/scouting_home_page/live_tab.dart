part of '../scouting_home_page.dart';

extension _LiveTabSection on _ScoutingHomePageState {
  Widget _buildLiveTab() {
    final recentEvents = _events.take(8).toList();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'تسجيل سريع',
          dotColor: kGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اختاري الحدث، وسجّلي اللقطة التكتيكية من غير نماذج طويلة.',
                style: TextStyle(color: kMuted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _liveAction(
                    label: 'هدف',
                    icon: Icons.sports_soccer,
                    color: kGold,
                    onPressed: _openGoalDialog,
                  ),
                  _liveAction(
                    label: 'فرصة',
                    icon: Icons.track_changes,
                    color: kGreen,
                    onPressed: () => _tabCtrl.animateTo(3),
                  ),
                  _liveAction(
                    label: 'مخالفة / بطاقة',
                    icon: Icons.warning_amber,
                    color: kRed,
                    onPressed: () => _tabCtrl.animateTo(9),
                  ),
                  _liveAction(
                    label: 'تبديل',
                    icon: Icons.sync_alt,
                    color: kBlue,
                    onPressed: () => _tabCtrl.animateTo(11),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'لقطات تكتيكية سريعة',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _quickTag('بناء من الخلف', 'attack', kGreen),
                  _quickTag('ضغط عالٍ', 'defense', kBlue),
                  _quickTag('هجمة مرتدة', 'transition', kPurple),
                  _quickTag('استعادة الكرة', 'defense', kGreen),
                  _quickTag('خلل في التغطية', 'alert', kRed),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _quickNoteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'ملاحظة سريعة (اختياري)',
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _recordQuickNote,
                  icon: const Icon(Icons.note_add_outlined),
                  label: const Text('تسجيل الملاحظة'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'آخر الأحداث (${_events.length})',
          dotColor: kGreen,
          trailing: IconButton(
            tooltip: 'التراجع عن آخر حدث',
            onPressed:
                _events.isEmpty
                    ? null
                    : () {
                      final removed = _events.first;
                      _update(() => _events.removeAt(0));
                      _toast('تم التراجع عن: ${removed.label}');
                    },
            icon: const Icon(Icons.undo, color: kRed),
          ),
          child:
              recentEvents.isEmpty
                  ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Center(
                      child: Text(
                        'ابدئي بتسجيل أول لقطة في المباراة.',
                        style: TextStyle(color: kMuted, fontSize: 12),
                      ),
                    ),
                  )
                  : Column(
                    children:
                        recentEvents
                            .map(
                              (event) => ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Text(
                                  event.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  event.player.isEmpty
                                      ? event.label
                                      : '${event.label} — ${event.player}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                                subtitle:
                                    event.note.isEmpty
                                        ? null
                                        : Text(
                                          event.note,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                trailing: IconButton(
                                  tooltip: 'حذف الحدث',
                                  icon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: kMuted,
                                  ),
                                  onPressed:
                                      () => _update(
                                        () => _events.removeWhere(
                                          (item) => item.id == event.id,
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

  Widget _liveAction({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 150,
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: Icon(icon, color: color),
        label: Text(label),
      ),
    );
  }

  Widget _quickTag(String label, String category, Color color) {
    return ActionChip(
      label: Text(label),
      avatar: Icon(Icons.add, size: 16, color: color),
      onPressed: () => _logQuickEvent(category, label),
    );
  }

  void _recordQuickNote() {
    final note = _quickNoteCtrl.text.trim();
    if (note.isEmpty) {
      _toast('اكتبي الملاحظة أولًا');
      return;
    }
    _logQuickEvent('alert', 'ملاحظة تكتيكية', note: note, fromTab: true);
    _quickNoteCtrl.clear();
  }
}
