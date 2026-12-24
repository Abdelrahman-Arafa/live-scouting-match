part of '../scouting_home_page.dart';

extension _PlayerAssessmentsTabSection on _ScoutingHomePageState {
  Widget _buildPlayerAssessmentsTab() {
    final starters = _lineup;
    final substitutes = _bench;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'الفريق الذي تريدين تقييمه',
          dotColor: kGold,
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text('الفريق أ — $_teamName'),
                  selected: _pitchTeam == 'A',
                  onSelected: (_) => _update(() => _pitchTeam = 'A'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text('الفريق ب — $_opponentName'),
                  selected: _pitchTeam == 'B',
                  onSelected: (_) => _update(() => _pitchTeam = 'B'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'تقييم لاعبات التشكيل الأساسي (${starters.length})',
          dotColor: kGold,
          child:
              starters.isEmpty
                  ? const Text(
                    'أضف التشكيل من صفحة الملعب لتقييم اللاعبات.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('الرقم')),
                        DataColumn(label: Text('اللاعبة')),
                        DataColumn(label: Text('المركز')),
                        DataColumn(label: Text('التقييم / 4')),
                        DataColumn(label: Text('نقاط القوة')),
                        DataColumn(label: Text('نقاط الضعف')),
                        DataColumn(label: Text('تعديل')),
                      ],
                      rows:
                          starters
                              .map(
                                (player) => DataRow(
                                  cells: [
                                    DataCell(Text('#${player.num}')),
                                    DataCell(Text(player.name)),
                                    DataCell(Text(player.pos)),
                                    DataCell(Text('${player.rating} / 4')),
                                    DataCell(
                                      Text(
                                        player.strengths.isEmpty
                                            ? '—'
                                            : player.strengths,
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        player.weaknesses.isEmpty
                                            ? '—'
                                            : player.weaknesses,
                                      ),
                                    ),
                                    DataCell(
                                      IconButton(
                                        tooltip: 'تعديل تقييم ${player.name}',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed:
                                            () => _openPlayerDialog(player),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              .toList(),
                    ),
                  ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'تقييم البديلات (${substitutes.length})',
          dotColor: kBlue,
          child:
              substitutes.isEmpty
                  ? const Text(
                    'لا توجد بديلات مضافة.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('الرقم')),
                        DataColumn(label: Text('اللاعبة')),
                        DataColumn(label: Text('المركز')),
                        DataColumn(label: Text('التقييم / 4')),
                        DataColumn(label: Text('نقاط القوة')),
                        DataColumn(label: Text('نقاط الضعف')),
                        DataColumn(label: Text('تعديل')),
                      ],
                      rows:
                          substitutes
                              .map(
                                (player) => DataRow(
                                  cells: [
                                    DataCell(Text('#${player.num}')),
                                    DataCell(Text(player.name)),
                                    DataCell(Text(player.pos)),
                                    DataCell(Text('${player.rating} / 4')),
                                    DataCell(
                                      Text(
                                        player.strengths.isEmpty
                                            ? '—'
                                            : player.strengths,
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        player.weaknesses.isEmpty
                                            ? '—'
                                            : player.weaknesses,
                                      ),
                                    ),
                                    DataCell(
                                      IconButton(
                                        tooltip: 'تعديل تقييم ${player.name}',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed:
                                            () =>
                                                _openBenchPlayerDialog(player),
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
}
