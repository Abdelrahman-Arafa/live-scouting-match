part of '../scouting_home_page.dart';

extension _FoulsTabSection on _ScoutingHomePageState {
  Widget _buildFoulsTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'تسجيل مخالفة أو بطاقة',
          dotColor: kRed,
          child: Column(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('لاعبتنا تعرضت للمخالفة'),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('لاعبتنا ارتكبت المخالفة'),
                  ),
                ],
                selected: {_foulForUs},
                onSelectionChanged:
                    (values) => _update(() => _foulForUs = values.first),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fouledPlayerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اللاعبة المتضررة',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _foulingPlayerCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اللاعبة المرتكبة للمخالفة',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _foulType,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'نوع الخطأ'),
                      items:
                          const [
                                'عرقلة',
                                'شد أو دفع',
                                'لمس يد',
                                'تدخل عنيف',
                                'سلوك غير رياضي',
                                'تسلل',
                                'أخرى',
                              ]
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) =>
                              _update(() => _foulType = value ?? _foulType),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _foulCard,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'البطاقة'),
                      items:
                          const ['بدون بطاقة', 'صفراء', 'حمراء', 'صفراء ثانية']
                              .map(
                                (card) => DropdownMenuItem(
                                  value: card,
                                  child: Text(card),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) =>
                              _update(() => _foulCard = value ?? _foulCard),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _foulLocation,
                      dropdownColor: kCard,
                      decoration: const InputDecoration(labelText: 'المنطقة'),
                      items:
                          const [
                                'الثلث الدفاعي',
                                'الثلث الأوسط',
                                'الثلث الهجومي',
                                'منطقة الجزاء',
                                'خارج الملعب',
                              ]
                              .map(
                                (location) => DropdownMenuItem(
                                  value: location,
                                  child: Text(location),
                                ),
                              )
                              .toList(),
                      onChanged:
                          (value) => _update(
                            () => _foulLocation = value ?? _foulLocation,
                          ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _foulMinuteCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'الدقيقة',
                        hintText: _currentMinStr,
                      ),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _foulNoteCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظة أو قرار الحكم',
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _recordFoul,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ المخالفة'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'سجل الأخطاء والبطاقات (${_fouls.length})',
          dotColor: kRed,
          child:
              _fouls.isEmpty
                  ? const Text(
                    'لا توجد مخالفات مسجلة.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('الدقيقة')),
                        DataColumn(label: Text('الفريق')),
                        DataColumn(label: Text('المتضررة')),
                        DataColumn(label: Text('المرتكبة')),
                        DataColumn(label: Text('نوع الخطأ')),
                        DataColumn(label: Text('البطاقة')),
                        DataColumn(label: Text('المنطقة')),
                        DataColumn(label: Text('ملاحظة')),
                        DataColumn(label: Text('حذف')),
                      ],
                      rows:
                          _fouls
                              .map(
                                (foul) => DataRow(
                                  cells: [
                                    DataCell(Text(foul.minute)),
                                    DataCell(
                                      Text(
                                        foul.forUs ? _teamName : _opponentName,
                                      ),
                                    ),
                                    DataCell(Text(foul.fouledPlayer)),
                                    DataCell(Text(foul.foulingPlayer)),
                                    DataCell(Text(foul.type)),
                                    DataCell(Text(foul.card)),
                                    DataCell(Text(foul.location)),
                                    DataCell(Text(foul.note)),
                                    DataCell(
                                      IconButton(
                                        tooltip: 'حذف المخالفة',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed:
                                            () => _update(
                                              () => _fouls.removeWhere(
                                                (item) => item.id == foul.id,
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
    );
  }

  void _recordFoul() {
    final minute =
        _foulMinuteCtrl.text.trim().isEmpty
            ? _currentMinStr
            : _foulMinuteCtrl.text.trim();
    final fouledPlayer =
        _fouledPlayerCtrl.text.trim().isEmpty
            ? 'غير محددة'
            : _fouledPlayerCtrl.text.trim();
    final foulingPlayer =
        _foulingPlayerCtrl.text.trim().isEmpty
            ? 'غير محددة'
            : _foulingPlayerCtrl.text.trim();
    final note = _foulNoteCtrl.text.trim();

    _update(() {
      _fouls.insert(
        0,
        FoulRecord(
          id: _uid(),
          minute: minute,
          forUs: _foulForUs,
          fouledPlayer: fouledPlayer,
          foulingPlayer: foulingPlayer,
          type: _foulType,
          card: _foulCard,
          location: _foulLocation,
          note: note,
        ),
      );
    });
    _logQuickEvent(
      _foulCard == 'بدون بطاقة' ? 'defense' : 'alert',
      'مخالفة $_foulType — $_foulCard',
      player: foulingPlayer,
      note:
          'المتضررة: $fouledPlayer | $_foulLocation'
          '${note.isNotEmpty ? ' | $note' : ''}',
      fromTab: true,
    );
    _foulMinuteCtrl.clear();
    _fouledPlayerCtrl.clear();
    _foulingPlayerCtrl.clear();
    _foulNoteCtrl.clear();
  }
}
