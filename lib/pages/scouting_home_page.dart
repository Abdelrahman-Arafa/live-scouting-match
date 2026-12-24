import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/formations.dart';
import '../models/match_report_document.dart';
import '../models/scouting_models.dart';
import '../services/pdf_report_service.dart';
import '../theme/app_colors.dart';
import '../widgets/field_painters.dart';

part 'scouting_home_page/live_tab.dart';
part 'scouting_home_page/pitch_tab.dart';
part 'scouting_home_page/set_pieces_tab.dart';
part 'scouting_home_page/chances_tab.dart';
part 'scouting_home_page/report_tab.dart';
part 'scouting_home_page/dialogs.dart';
part 'scouting_home_page/match_details_tab.dart';
part 'scouting_home_page/fouls_tab.dart';
part 'scouting_home_page/player_assessments_tab.dart';

class ScoutingHomePage extends StatefulWidget {
  const ScoutingHomePage({super.key});

  @override
  State<ScoutingHomePage> createState() => _ScoutingHomePageState();
}

class _ScoutingHomePageState extends State<ScoutingHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  Timer? _timer;
  int _seconds = 0;
  bool _running = false;
  String _half = '1H';

  // Match Meta (Single Team Focus)
  String _teamName = 'الفريق';
  String _opponentName = 'المنافس';
  String _comp = '';
  String _venue = '';
  String _date = '2026-12-23';
  String _weather = '';
  String _teamAFormation = '4-3-3';
  String _teamBFormation = '4-3-3';
  String _pitchTeam = 'A';
  String _pitchMode = 'after'; // 'after' or 'starting'
  String _shapeInPoss = '';
  String _shapeOutPoss = '';
  String _shapeAfterSubs = '';
  String _proStrengths = '';
  String _proWeaknesses = '';

  // Data Lists
  List<PitchPlayer> _teamALineup = [];
  List<PitchPlayer> _teamBLineup = [];
  List<PitchPlayer>? _teamAAfterLineup;
  List<PitchPlayer>? _teamBAfterLineup;
  final List<BenchPlayer> _teamABench = [];
  final List<BenchPlayer> _teamBBench = [];
  final List<ScoutEvent> _events = [];
  final List<GoalRecord> _goals = [];
  final List<SubRecord> _subs = [];
  final List<PenaltyRecord> _penalties = [];
  final List<FoulRecord> _fouls = [];
  final List<SetPieceRecord> _setPieces = [];
  final List<ChanceRecord> _chances = [];
  final List<DangerousExtra> _dangerousExtra = [];

  // Live tab UI state
  final TextEditingController _quickNoteCtrl = TextEditingController();
  final TextEditingController _inSubOutCtrl = TextEditingController();
  final TextEditingController _inSubInCtrl = TextEditingController();

  // Bench Form
  final TextEditingController _benchNumCtrl = TextEditingController();
  final TextEditingController _benchPosCtrl = TextEditingController();
  final TextEditingController _benchNameCtrl = TextEditingController();

  // Set Pieces Form
  String _spType = 'ركنية يمين';
  String _spDelivery = 'داخلية (In-swing)';
  String _spZone = 'العمق / 6 ياردة';
  String _spMarking = 'مختلط (Mixed)';
  String _spOutcome = 'تشتيت دفاعي';
  bool _spThreat = false;
  final TextEditingController _spTakerCtrl = TextEditingController();
  final TextEditingController _spRestDefCtrl = TextEditingController();
  final TextEditingController _spNoteCtrl = TextEditingController();

  // Chances Form
  Offset _shotPos = const Offset(0.50, 0.28);
  String _chType = 'لعب مفتوح';
  String _chBody = 'قدم يمنى';
  String _chQuality = 'متوسطة';
  String _chOutcome = 'على المرمى (تصدي)';
  String _chShooter = 'غير محدد';
  String _chAssist = 'بدون صانع';
  String _chLane = 'C';
  String _chFinish = 'IN';
  String _chZone = 'داخل منطقة الجزاء';
  final Set<String> _chTacticalStarts = {};
  final TextEditingController _chMinuteCtrl = TextEditingController();
  final TextEditingController _chNoteCtrl = TextEditingController();
  bool _foulForUs = true;
  String _foulType = 'عرقلة';
  String _foulCard = 'بدون بطاقة';
  String _foulLocation = 'الثلث الأوسط';
  final TextEditingController _foulMinuteCtrl = TextEditingController();
  final TextEditingController _fouledPlayerCtrl = TextEditingController();
  final TextEditingController _foulingPlayerCtrl = TextEditingController();
  final TextEditingController _foulNoteCtrl = TextEditingController();
  bool _penForUs = true;
  bool _penAutoGoal = true;
  String _penOutcome = 'سُجّلت';
  String _penDirection = 'يمين';
  final TextEditingController _penTakerCtrl = TextEditingController();
  final TextEditingController _penMinuteCtrl = TextEditingController();
  final TextEditingController _penNoteCtrl = TextEditingController();
  int _offBuildUp = 0;
  int _offHighPress = 0;
  int _offFastBreak = 0;
  int _defRecovery = 0;
  int _defExposed = 0;

  void _update(VoidCallback callback) => setState(callback);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 11, vsync: this);
    _teamALineup = _buildLineup(_teamAFormation);
    _teamBLineup = _buildLineup(_teamBFormation);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabCtrl.dispose();
    _quickNoteCtrl.dispose();
    _inSubOutCtrl.dispose();
    _inSubInCtrl.dispose();
    _benchNumCtrl.dispose();
    _benchPosCtrl.dispose();
    _benchNameCtrl.dispose();
    _spTakerCtrl.dispose();
    _spRestDefCtrl.dispose();
    _spNoteCtrl.dispose();
    _chMinuteCtrl.dispose();
    _chNoteCtrl.dispose();
    _penTakerCtrl.dispose();
    _penMinuteCtrl.dispose();
    _penNoteCtrl.dispose();
    _foulMinuteCtrl.dispose();
    _fouledPlayerCtrl.dispose();
    _foulingPlayerCtrl.dispose();
    _foulNoteCtrl.dispose();
    super.dispose();
  }

  String _uid() => '${DateTime.now().microsecondsSinceEpoch}';

  List<PitchPlayer> _buildLineup(String formKey, {List<PitchPlayer>? prev}) {
    final template = kFormations[formKey] ?? kFormations['4-3-3']!;
    return List.generate(template.length, (i) {
      final t = template[i];
      final old = (prev != null && i < prev.length) ? prev[i] : null;
      return PitchPlayer(
        id: t['id'] as String,
        num: old?.num ?? (t['num'] as String),
        pos: t['pos'] as String,
        name: old?.name ?? (t['name'] as String),
        x: (t['x'] as num).toDouble(),
        y: (t['y'] as num).toDouble(),
        dangerous: old?.dangerous ?? false,
        subbed: old?.subbed ?? false,
        reason: old?.reason ?? '',
        subMin: old?.subMin,
        subOutLabel: old?.subOutLabel,
        subInNum: old?.subInNum,
        subInName: old?.subInName,
        subInId: old?.subInId,
        rating: old?.rating ?? 2,
        strengths: old?.strengths ?? '',
        weaknesses: old?.weaknesses ?? '',
      );
    });
  }

  List<PitchPlayer> get _lineup =>
      _pitchTeam == 'A' ? _teamALineup : _teamBLineup;

  set _lineup(List<PitchPlayer> lineup) {
    if (_pitchTeam == 'A') {
      _teamALineup = lineup;
    } else {
      _teamBLineup = lineup;
    }
  }

  List<BenchPlayer> get _bench => _pitchTeam == 'A' ? _teamABench : _teamBBench;

  String get _formation =>
      _pitchTeam == 'A' ? _teamAFormation : _teamBFormation;

  set _formation(String formation) {
    if (_pitchTeam == 'A') {
      _teamAFormation = formation;
    } else {
      _teamBFormation = formation;
    }
  }

  String get _activeTeamName => _pitchTeam == 'A' ? _teamName : _opponentName;

  List<PitchPlayer> get _pitchDisplayLineup {
    if (_pitchMode == 'starting') return _lineup;
    if (_pitchTeam == 'A') return _teamAAfterLineup ?? _lineup;
    return _teamBAfterLineup ?? _lineup;
  }

  List<PitchPlayer> _buildAfterLineup(
    List<PitchPlayer> starters,
    List<BenchPlayer> bench,
  ) {
    return starters.map((starter) {
      BenchPlayer? substitute;
      if (starter.subInId != null) {
        for (final player in bench) {
          if (player.id == starter.subInId) {
            substitute = player;
            break;
          }
        }
      }
      if (substitute == null || !starter.subbed) {
        return _copyPlayerAtPosition(starter, starter.x, starter.y);
      }
      return PitchPlayer(
        id: substitute.id,
        num: substitute.num,
        pos: substitute.pos,
        name: substitute.name,
        x: starter.x,
        y: starter.y,
        rating: substitute.rating,
        strengths: substitute.strengths,
        weaknesses: substitute.weaknesses,
      );
    }).toList();
  }

  PitchPlayer _copyPlayerAtPosition(PitchPlayer player, double x, double y) {
    return PitchPlayer(
      id: player.id,
      num: player.num,
      pos: player.pos,
      name: player.name,
      x: x,
      y: y,
      dangerous: player.dangerous,
      subbed: player.subbed,
      reason: player.reason,
      subMin: player.subMin,
      subOutLabel: player.subOutLabel,
      subInNum: player.subInNum,
      subInName: player.subInName,
      subInId: player.subInId,
      rating: player.rating,
      strengths: player.strengths,
      weaknesses: player.weaknesses,
    );
  }

  void _storeAfterLineup() {
    final snapshot = _buildAfterLineup(_lineup, _bench);
    if (_pitchTeam == 'A') {
      _teamAAfterLineup = snapshot;
    } else {
      _teamBAfterLineup = snapshot;
    }
  }

  bool get _hasSavedAfterLineup =>
      _pitchTeam == 'A' ? _teamAAfterLineup != null : _teamBAfterLineup != null;

  String get _currentMinStr {
    final m = (_seconds ~/ 60) + (_seconds > 0 ? 1 : 0);
    return "$m'";
  }

  String get _clockText {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get _scoreUs => _goals.where((g) => g.forUs).length;
  int get _scoreOpp => _goals.where((g) => !g.forUs).length;
  List<String> get _playerOptions => [
    'غير محدد',
    ...{
      ..._lineup.map((player) => '#${player.num} ${player.name}'),
      ..._bench.map((player) => '#${player.num} ${player.name}'),
    },
  ];

  void _toast(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E293B),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _toggleClock() {
    setState(() {
      if (_running) {
        _timer?.cancel();
        _running = false;
      } else {
        _running = true;
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) setState(() => _seconds++);
        });
      }
    });
  }

  void _cycleHalf() {
    const order = ['1H', 'HT', '2H', 'ET', 'FT'];
    final next = order[(order.indexOf(_half) + 1) % order.length];
    setState(() => _half = next);
  }

  String _resolveByNum(String raw) {
    final clean = raw.trim().replaceAll('#', '');
    if (clean.isEmpty) return '';
    for (final p in _lineup) {
      if (p.num == clean) return '#${p.num} (${p.pos}) ${p.name}';
    }
    for (final b in _bench) {
      if (b.num == clean) return '#${b.num} (${b.pos}) ${b.name}';
    }
    return '#$clean';
  }

  void _logQuickEvent(
    String cat,
    String label, {
    String player = '',
    String? note,
    bool fromTab = false,
  }) {
    final finalNote = (note ?? _quickNoteCtrl.text).trim();
    setState(() {
      _events.insert(
        0,
        ScoutEvent(
          id: _uid(),
          cat: cat,
          label: label,
          minute: _currentMinStr,
          player: player,
          note: finalNote,
          fromTab: fromTab,
        ),
      );
      if (note == null) _quickNoteCtrl.clear();
    });
    _toast('تم تسجيل: $label ($_currentMinStr)');
  }

  double _estimateXg(Offset pos, String quality, String type) {
    if (type == 'ركلة جزاء') return 0.78;
    final dx = (pos.dx - 0.5) * 68;
    final dy = (pos.dy - 0.03) * 50;
    final dist = math.sqrt(dx * dx + dy * dy);
    double base = 0.03;
    if (dist <= 6) {
      base = 0.42;
    } else if (dist <= 11) {
      base = 0.28;
    } else if (dist <= 17) {
      base = 0.14;
    } else if (dist <= 23) {
      base = 0.06;
    }
    if (quality == 'محققة') base = math.max(base + 0.18, 0.34);
    if (quality == 'منخفضة') base = math.min(base, 0.06);
    return math.min(0.92, base);
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kCard,
        elevation: 0,
        titleSpacing: 12,
        title: Row(
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أ: $_teamName  $_scoreUs - $_scoreOpp  ب: $_opponentName',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    [
                      _comp,
                      _venue,
                      _date,
                    ].where((e) => e.isNotEmpty).join(' • '),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _cycleHalf,
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: kBgElevated,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kGold.withValues(alpha: 0.45)),
                ),
                child: Text(
                  _half,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: kGold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              _clockText,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _running ? kGreen : Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _running ? 'إيقاف الساعة' : 'تشغيل الساعة',
            onPressed: _toggleClock,
            icon: Icon(
              _running ? Icons.pause_circle : Icons.play_circle,
              color: kGold,
            ),
          ),
          IconButton(
            tooltip: 'بيانات الماتش',
            onPressed: _openMatchDialog,
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: kGold,
          labelColor: kGold,
          unselectedLabelColor: kMuted,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
          tabs: [
            Tab(text: 'لايف (${_events.length})'),
            const Tab(text: 'الملعب والدكة'),
            Tab(text: 'الكرات الثابتة (${_setPieces.length})'),
            Tab(text: 'الفرص (${_chances.length})'),
            Tab(text: 'الخطورة والتبديلات'),
            const Tab(text: 'التقرير الجاهز'),
            Tab(text: 'الأهداف (${_goals.length})'),
            Tab(text: 'ضربات الجزاء (${_penalties.length})'),
            const Tab(text: 'التحولات'),
            Tab(text: 'الأخطاء (${_fouls.length})'),
            const Tab(text: 'تقييم اللاعبات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _LiveTabSection(this)._buildLiveTab(),
          _PitchTabSection(this)._buildPitchTab(),
          _SetPiecesTabSection(this)._buildSetPiecesTab(),
          _ChancesTabSection(this)._buildChancesTab(),
          _ReportTabSection(this)._buildSubsAndDangerTab(),
          _ReportTabSection(this)._buildReportTab(),
          _MatchDetailsTabSection(this)._buildGoalsTab(),
          _MatchDetailsTabSection(this)._buildPenaltiesTab(),
          _MatchDetailsTabSection(this)._buildTransitionsTab(),
          _FoulsTabSection(this)._buildFoulsTab(),
          _PlayerAssessmentsTabSection(this)._buildPlayerAssessmentsTab(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
}
