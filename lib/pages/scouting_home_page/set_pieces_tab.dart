part of '../scouting_home_page.dart';

extension _SetPiecesTabSection on _ScoutingHomePageState {
  // Tab 3: Set Pieces (Corners & Free Kicks)
  // -------------------------------------------------------------------------
  Widget _buildSetPiecesTab() {
    final zoneCounts = <String, int>{for (final z in kSpZones) z: 0};
    for (final sp in _setPieces) {
      zoneCounts[sp.zone] = (zoneCounts[sp.zone] ?? 0) + 1;
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'تحليل ركنية / ضربة حرة',
          dotColor: kGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _spType,
                      dropdownColor: kCard,
                      items:
                          const [
                                'ركنية يمين',
                                'ركنية شمال',
                                'ضربة حرة عرضية',
                                'ضربة حرة مباشرة',
                                'رمية تماس طويلة',
                              ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => _update(() => _spType = v ?? _spType),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _spDelivery,
                      dropdownColor: kCard,
                      items:
                          const [
                                'داخلية (In-swing)',
                                'خارجية (Out-swing)',
                                'قصيرة / تكتيكية',
                                'أرضية (Cut-back)',
                                'تسديدة مباشرة',
                              ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (v) => _update(() => _spDelivery = v ?? _spDelivery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'اضغط على منطقة سقوط الكرة:',
                style: TextStyle(
                  fontSize: 12,
                  color: kMuted,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 2.0,
                children:
                    kSpZones.map((z) {
                      final active = _spZone == z;
                      return InkWell(
                        onTap: () => _update(() => _spZone = z),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                active
                                    ? kGold.withValues(alpha: 0.22)
                                    : kBgElevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: active ? kGold : kBorder,
                              width: active ? 1.8 : 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                z,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: active ? kGold : Colors.white,
                                ),
                              ),
                              Text(
                                '${zoneCounts[z] ?? 0}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _spTakerCtrl,
                      decoration: const InputDecoration(
                        hintText: 'المنفّذ (# / وصف)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _spMarking,
                      dropdownColor: kCard,
                      items:
                          const [
                                'مختلط (Mixed)',
                                'منطقة (Zonal)',
                                'رجل لرجل (Man)',
                              ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (v) => _update(() => _spMarking = v ?? _spMarking),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _spRestDefCtrl,
                      decoration: const InputDecoration(
                        hintText: 'تغطية المرتدة',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _spOutcome,
                      dropdownColor: kCard,
                      items:
                          const [
                                'تشتيت دفاعي',
                                'فرصة / تسديدة خطيرة',
                                'هدف ⚽',
                                'تصدي الحارس',
                                'ارتداد وتحول عكسي',
                              ]
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (v) => _update(() => _spOutcome = v ?? _spOutcome),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _spNoteCtrl,
                decoration: const InputDecoration(
                  hintText: 'ملاحظة تكتيكية (حجز، تحرك، ثغرة...)',
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _spThreat,
                onChanged: (v) => _update(() => _spThreat = v ?? false),
                title: const Text(
                  'تمييز كـ ثغرة خطيرة',
                  style: TextStyle(
                    fontSize: 12,
                    color: kRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    foregroundColor: kBg,
                  ),
                  onPressed: () {
                    _update(() {
                      _setPieces.insert(
                        0,
                        SetPieceRecord(
                          id: _uid(),
                          minute: _currentMinStr,
                          type: _spType,
                          delivery: _spDelivery,
                          zone: _spZone,
                          taker: _spTakerCtrl.text.trim(),
                          marking: _spMarking,
                          restDef: _spRestDefCtrl.text.trim(),
                          outcome: _spOutcome,
                          note: _spNoteCtrl.text.trim(),
                          threat: _spThreat,
                        ),
                      );
                      _spNoteCtrl.clear();
                      _spThreat = false;
                    });
                    _logQuickEvent(
                      'setpiece',
                      '$_spType ($_spDelivery)',
                      player: _spTakerCtrl.text.trim(),
                      note: 'المنطقة: $_spZone | $_spOutcome',
                      fromTab: true,
                    );
                  },
                  child: const Text(
                    'حفظ الكرة الثابتة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ..._setPieces.map(
          (sp) => Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: sp.threat ? kRed : kBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${sp.minute} • ${sp.type} (${sp.delivery}) → ${sp.zone} | ${sp.outcome}${sp.note.isNotEmpty ? '\n${sp.note}' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: kMuted,
                    size: 18,
                  ),
                  onPressed:
                      () => _update(
                        () => _setPieces.removeWhere((x) => x.id == sp.id),
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
}
