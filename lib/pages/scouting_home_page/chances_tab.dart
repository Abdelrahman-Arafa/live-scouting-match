part of '../scouting_home_page.dart';

extension _ChancesTabSection on _ScoutingHomePageState {
  // Tab 4: Chances & Shot Map
  // -------------------------------------------------------------------------
  Widget _buildChancesTab() {
    final totalXg = _chances.fold<double>(0, (s, c) => s + c.xg);
    final previewXg = _estimateXg(_shotPos, _chQuality, _chType);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title:
              'خريطة التسديدات والفرص (xG الإجمالي: ${totalXg.toStringAsFixed(2)})',
          dotColor: kGreen,
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 68 / 50,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      onTapDown: (d) {
                        _update(() {
                          _shotPos = Offset(
                            (d.localPosition.dx / constraints.maxWidth).clamp(
                              0.04,
                              0.96,
                            ),
                            (d.localPosition.dy / constraints.maxHeight).clamp(
                              0.04,
                              0.96,
                            ),
                          );
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0D221D),
                          border: Border.all(
                            color: const Color(0xFF2A4B44),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            CustomPaint(
                              size: Size(
                                constraints.maxWidth,
                                constraints.maxHeight,
                              ),
                              painter: ShotMapPainter(),
                            ),
                            ..._chances.map((c) {
                              Color col = kBlue;
                              if (c.outcome.contains('هدف')) {
                                col = kGold;
                              } else if (c.outcome.contains('على المرمى')) {
                                col = kGreen;
                              } else if (c.outcome.contains('بلوك')) {
                                col = kRed;
                              }
                              return Positioned(
                                left: c.x * constraints.maxWidth - 7,
                                top: c.y * constraints.maxHeight - 7,
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: col,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              );
                            }),
                            Positioned(
                              left: _shotPos.dx * constraints.maxWidth - 10,
                              top: _shotPos.dy * constraints.maxHeight - 10,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: kGold, width: 2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'xG التقديري لهذه الفرصة: ${previewXg.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: kGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chShooter,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'المسدّد'),
                      items:
                          _playerOptions
                              .map(
                                (player) => DropdownMenuItem(
                                  value: player,
                                  child: Text(
                                    player,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) =>
                              _update(() => _chShooter = value ?? _chShooter),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chAssist,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(
                        labelText: 'صانع الفرصة',
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: 'بدون صانع',
                          child: Text('بدون صانع'),
                        ),
                        ..._playerOptions.map(
                          (player) => DropdownMenuItem(
                            value: player,
                            child: Text(
                              player,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged:
                          (value) =>
                              _update(() => _chAssist = value ?? _chAssist),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chMinuteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'الدقيقة',
                        hintText: _currentMinStr,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chType,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(
                        labelText: 'نوع الفرصة',
                      ),
                      items:
                          const [
                                'لعب مفتوح',
                                'كرة ثابتة',
                                'ركلة جزاء',
                                'هجمة مرتدة',
                              ]
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => _update(() => _chType = value ?? _chType),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chBody,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(
                        labelText: 'طريقة التسديد',
                      ),
                      items:
                          const ['قدم يمنى', 'قدم يسرى', 'رأس', 'أخرى']
                              .map(
                                (body) => DropdownMenuItem(
                                  value: body,
                                  child: Text(body),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => _update(() => _chBody = value ?? _chBody),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chZone,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'المنطقة'),
                      items:
                          const [
                                'منطقة الست ياردات',
                                'داخل منطقة الجزاء',
                                'خارج منطقة الجزاء',
                                'الطرف الأيمن',
                                'الطرف الأيسر',
                                'قوس الجزاء',
                              ]
                              .map(
                                (zone) => DropdownMenuItem(
                                  value: zone,
                                  child: Text(zone),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => _update(() => _chZone = value ?? _chZone),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'مكان التسديد والاتجاه',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
              ),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'L', label: Text('L')),
                  ButtonSegment(value: 'C', label: Text('C')),
                  ButtonSegment(value: 'R', label: Text('R')),
                ],
                selected: {_chLane},
                onSelectionChanged:
                    (values) => _update(() => _chLane = values.first),
              ),
              const SizedBox(height: 6),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'IN', label: Text('IN')),
                  ButtonSegment(value: 'OUT', label: Text('OUT')),
                ],
                selected: {_chFinish},
                onSelectionChanged:
                    (values) => _update(() => _chFinish = values.first),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chQuality,
                      dropdownColor: kCard,
                      items:
                          const ['متوسطة', 'محققة', 'منخفضة']
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    'جودة: $e',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (v) => _update(() => _chQuality = v ?? _chQuality),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _chOutcome,
                      dropdownColor: kCard,
                      items:
                          const [
                                'على المرمى (تصدي)',
                                'خارج المرمى',
                                'مقطوعة / بلوك',
                                'في العارضة / القائم',
                                'هدف ⚽',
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
                          (v) => _update(() => _chOutcome = v ?? _chOutcome),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'بداية الهجمة التكتيكية (اختيارات متعددة)',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children:
                    const [
                          'بناء من الخلف',
                          'استعادة من ضغط عالٍ',
                          'هجمة مرتدة',
                          'لعب على الطرف',
                          'لعب مباشر',
                          'كرة ثابتة',
                          'خطأ من المنافس',
                        ]
                        .map(
                          (start) => FilterChip(
                            label: Text(start),
                            selected: _chTacticalStarts.contains(start),
                            onSelected:
                                (selected) => _update(() {
                                  if (selected) {
                                    _chTacticalStarts.add(start);
                                  } else {
                                    _chTacticalStarts.remove(start);
                                  }
                                }),
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _chNoteCtrl,
                decoration: const InputDecoration(
                  hintText: 'ملاحظة تكتيكية عن الفرصة...',
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kGold,
                    foregroundColor: kBg,
                  ),
                  onPressed: () {
                    final xg = _estimateXg(_shotPos, _chQuality, _chType);
                    final shooter = _chShooter;
                    final min =
                        _chMinuteCtrl.text.trim().isEmpty
                            ? _currentMinStr
                            : _chMinuteCtrl.text.trim();
                    _update(() {
                      _chances.insert(
                        0,
                        ChanceRecord(
                          id: _uid(),
                          minute: min,
                          shooter: shooter,
                          assist: _chAssist == 'بدون صانع' ? '' : _chAssist,
                          type: _chType,
                          body: _chBody,
                          quality: _chQuality,
                          outcome: _chOutcome,
                          note: _chNoteCtrl.text.trim(),
                          xg: xg,
                          x: _shotPos.dx,
                          y: _shotPos.dy,
                          lane: _chLane,
                          finish: _chFinish,
                          zone: _chZone,
                          tacticalStarts: _chTacticalStarts.toList(),
                        ),
                      );
                      _chMinuteCtrl.clear();
                      _chNoteCtrl.clear();
                    });
                    _logQuickEvent(
                      'attack',
                      'فرصة $_chQuality — $_chOutcome',
                      player: shooter,
                      note: 'xG ${xg.toStringAsFixed(2)}',
                      fromTab: true,
                    );
                  },
                  child: const Text(
                    'حفظ الفرصة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              _card(
                title: 'جدول الفرص المسجلة (${_chances.length})',
                dotColor: kBlue,
                child:
                    _chances.isEmpty
                        ? const Text(
                          'سجّل فرصة لعرض تفاصيلها هنا.',
                          style: TextStyle(color: kMuted, fontSize: 12),
                        )
                        : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('الدقيقة')),
                              DataColumn(label: Text('المسدّد')),
                              DataColumn(label: Text('الصانع')),
                              DataColumn(label: Text('L/C/R')),
                              DataColumn(label: Text('IN/OUT')),
                              DataColumn(label: Text('المنطقة')),
                              DataColumn(label: Text('الجودة')),
                              DataColumn(label: Text('النوع')),
                              DataColumn(label: Text('النتيجة')),
                              DataColumn(label: Text('بداية الهجمة')),
                              DataColumn(label: Text('xG')),
                              DataColumn(label: Text('حذف')),
                            ],
                            rows:
                                _chances
                                    .map(
                                      (chance) => DataRow(
                                        cells: [
                                          DataCell(Text(chance.minute)),
                                          DataCell(Text(chance.shooter)),
                                          DataCell(
                                            Text(
                                              chance.assist.isEmpty
                                                  ? '—'
                                                  : chance.assist,
                                            ),
                                          ),
                                          DataCell(Text(chance.lane)),
                                          DataCell(Text(chance.finish)),
                                          DataCell(Text(chance.zone)),
                                          DataCell(Text(chance.quality)),
                                          DataCell(
                                            Text(
                                              '${chance.type}، ${chance.body}',
                                            ),
                                          ),
                                          DataCell(Text(chance.outcome)),
                                          DataCell(
                                            Text(
                                              chance.tacticalStarts
                                                      .join('، ')
                                                      .isEmpty
                                                  ? '—'
                                                  : chance.tacticalStarts.join(
                                                    '، ',
                                                  ),
                                            ),
                                          ),
                                          DataCell(
                                            Text(chance.xg.toStringAsFixed(2)),
                                          ),
                                          DataCell(
                                            IconButton(
                                              tooltip: 'حذف الفرصة',
                                              icon: const Icon(
                                                Icons.delete_outline,
                                              ),
                                              onPressed:
                                                  () => _update(
                                                    () => _chances.removeWhere(
                                                      (item) =>
                                                          item.id == chance.id,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
}
