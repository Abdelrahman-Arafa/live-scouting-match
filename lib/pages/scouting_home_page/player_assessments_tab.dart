part of '../scouting_home_page.dart';

extension _PlayerAssessmentsTabSection on _ScoutingHomePageState {
  Widget _buildPlayerAssessmentsTab() {
    final starters = _lineup;
    final substitutes = _bench;
    final squadSize = starters.length + substitutes.length;
    final playerRows = <DataRow>[
      ...starters.map(
        (player) => _assessmentRow(
          num: player.num,
          name: player.name,
          pos: player.pos,
          rating: player.rating,
          strengths: player.strengths,
          weaknesses: player.weaknesses,
          onEdit: () => _openPlayerDialog(player),
        ),
      ),
      ...substitutes.map(
        (player) => _assessmentRow(
          num: player.num,
          name: player.name,
          pos: player.pos,
          rating: player.rating,
          strengths: player.strengths,
          weaknesses: player.weaknesses,
          onEdit: () => _openBenchPlayerDialog(player),
          onDelete:
              () => _update(
                () => _bench.removeWhere((item) => item.id == player.id),
              ),
        ),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'تقييم جميع اللاعبات ($squadSize/20)',
          dotColor: kGold,
          child: const Text(
            'التقييم يشمل الأساسي والبديلات لكل فريق، بحد أقصى 20 لاعبة.',
            style: TextStyle(color: kMuted, fontSize: 12),
          ),
        ),
        const SizedBox(height: 10),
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
          title: 'إضافة لاعبات للقائمة (${substitutes.length})',
          dotColor: kBlue,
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
                        hintText: 'اسم اللاعبة',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: 'إضافة لاعبة للتقييم',
                    style: IconButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kBg,
                    ),
                    onPressed: squadSize >= 20 ? null : _addBenchPlayer,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              if (squadSize >= 20)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'اكتمل الحد الأقصى للفريق: 20 لاعبة.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'تقييم الفريق ($squadSize/20)',
          dotColor: kGold,
          child:
              playerRows.isEmpty
                  ? const Text(
                    'أضيفي التشكيل من صفحة الملعب لإضافة اللاعبات للتقييم.',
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
                      rows: playerRows,
                    ),
                  ),
        ),
      ],
    );
  }

  DataRow _assessmentRow({
    required String num,
    required String name,
    required String pos,
    required int rating,
    required String strengths,
    required String weaknesses,
    required VoidCallback onEdit,
    VoidCallback? onDelete,
  }) {
    return DataRow(
      cells: [
        DataCell(Text('#$num')),
        DataCell(Text(name)),
        DataCell(Text(pos)),
        DataCell(Text('$rating / 4')),
        DataCell(Text(strengths.isEmpty ? '—' : strengths)),
        DataCell(Text(weaknesses.isEmpty ? '—' : weaknesses)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'تعديل تقييم $name',
                icon: const Icon(Icons.edit_outlined),
                onPressed: onEdit,
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'حذف $name من التقييم',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _addBenchPlayer() {
    final num = _benchNumCtrl.text.trim();
    final name = _benchNameCtrl.text.trim();
    if (num.isEmpty || name.isEmpty) {
      _toast('أدخلي رقم واسم اللاعبة');
      return;
    }
    if (_lineup.length + _bench.length >= 20) {
      _toast('لا يمكن إضافة أكثر من 20 لاعبة للفريق');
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
