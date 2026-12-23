import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const LiveScoutingApp());
}

class LiveScoutingApp extends StatelessWidget {
  const LiveScoutingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Scouting',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          secondary: Color(0xFFEF4444),
          surface: Color(0xFF131D31),
        ),
        cardColor: const Color(0xFF131D31),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0F182A),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF22304C)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF22304C)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFF59E0B)),
          ),
        ),
      ),
      builder:
          (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
      home: const ScoutingHomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Colors & Constants
// ---------------------------------------------------------------------------
const Color kBg = Color(0xFF0B1220);
const Color kBgElevated = Color(0xFF0F182A);
const Color kCard = Color(0xFF131D31);
const Color kBorder = Color(0xFF22304C);
const Color kGold = Color(0xFFF59E0B);
const Color kRed = Color(0xFFEF4444);
const Color kGreen = Color(0xFF10B981);
const Color kBlue = Color(0xFF38BDF8);
const Color kPurple = Color(0xFFA78BFA);
const Color kMuted = Color(0xFF94A3B8);

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------
class PitchPlayer {
  String id;
  String num;
  String pos;
  String name;
  double x; // 0..1
  double y; // 0..1
  bool dangerous;
  bool subbed;
  String reason;
  String? subMin;
  String? subOutLabel;
  String? subInNum;
  String? subInName;

  PitchPlayer({
    required this.id,
    required this.num,
    required this.pos,
    required this.name,
    required this.x,
    required this.y,
    this.dangerous = false,
    this.subbed = false,
    this.reason = '',
    this.subMin,
    this.subOutLabel,
    this.subInNum,
    this.subInName,
  });
}

class BenchPlayer {
  String id;
  String num;
  String pos;
  String name;
  bool entered;
  String enteredMin;

  BenchPlayer({
    required this.id,
    required this.num,
    required this.pos,
    required this.name,
    this.entered = false,
    this.enteredMin = '',
  });
}

class ScoutEvent {
  String id;
  String cat; // attack, defense, transition, setpiece, goal, sub, alert
  String label;
  String minute;
  String player;
  String note;
  bool fromTab;

  ScoutEvent({
    required this.id,
    required this.cat,
    required this.label,
    required this.minute,
    this.player = '',
    this.note = '',
    this.fromTab = false,
  });
}

class GoalRecord {
  String id;
  bool forUs; // true = scouted team scored, false = opponent scored
  String minute;
  String scorer;
  String type;
  String note;

  GoalRecord({
    required this.id,
    required this.forUs,
    required this.minute,
    required this.scorer,
    required this.type,
    this.note = '',
  });
}

class SubRecord {
  String id;
  String minute;
  String outPlayer;
  String inPlayer;
  String shift;

  SubRecord({
    required this.id,
    required this.minute,
    required this.outPlayer,
    required this.inPlayer,
    this.shift = '',
  });
}

class SetPieceRecord {
  String id;
  String minute;
  String type;
  String delivery;
  String zone;
  String taker;
  String marking;
  String restDef;
  String outcome;
  String note;
  bool threat;

  SetPieceRecord({
    required this.id,
    required this.minute,
    required this.type,
    required this.delivery,
    required this.zone,
    required this.taker,
    required this.marking,
    required this.restDef,
    required this.outcome,
    this.note = '',
    this.threat = false,
  });
}

class ChanceRecord {
  String id;
  String minute;
  String shooter;
  String assist;
  String type;
  String body;
  String quality;
  String outcome;
  String note;
  double xg;
  double x; // 0..1
  double y; // 0..1

  ChanceRecord({
    required this.id,
    required this.minute,
    required this.shooter,
    this.assist = '',
    required this.type,
    required this.body,
    required this.quality,
    required this.outcome,
    this.note = '',
    required this.xg,
    required this.x,
    required this.y,
  });
}

class DangerousExtra {
  String id;
  String name;
  String pos;
  String reason;

  DangerousExtra({
    required this.id,
    required this.name,
    required this.pos,
    this.reason = '',
  });
}

// ---------------------------------------------------------------------------
// Formation Presets
// ---------------------------------------------------------------------------
final Map<String, List<Map<String, dynamic>>> kFormations = {
  '4-3-3': [
    {'id': 'p1', 'num': '1', 'pos': 'GK', 'name': 'حارس', 'x': 0.50, 'y': 0.90},
    {
      'id': 'p2',
      'num': '2',
      'pos': 'RB',
      'name': 'ظهير أيمن',
      'x': 0.82,
      'y': 0.72,
    },
    {
      'id': 'p3',
      'num': '4',
      'pos': 'RCB',
      'name': 'قلب دفاع',
      'x': 0.61,
      'y': 0.75,
    },
    {
      'id': 'p4',
      'num': '5',
      'pos': 'LCB',
      'name': 'قلب دفاع',
      'x': 0.39,
      'y': 0.75,
    },
    {
      'id': 'p5',
      'num': '3',
      'pos': 'LB',
      'name': 'ظهير أيسر',
      'x': 0.18,
      'y': 0.72,
    },
    {
      'id': 'p6',
      'num': '6',
      'pos': 'CDM',
      'name': 'ارتكاز',
      'x': 0.50,
      'y': 0.55,
    },
    {
      'id': 'p7',
      'num': '8',
      'pos': 'RCM',
      'name': 'وسط أيمن',
      'x': 0.69,
      'y': 0.44,
    },
    {
      'id': 'p8',
      'num': '10',
      'pos': 'LCM',
      'name': 'وسط أيسر',
      'x': 0.31,
      'y': 0.44,
    },
    {
      'id': 'p9',
      'num': '7',
      'pos': 'RW',
      'name': 'جناح أيمن',
      'x': 0.78,
      'y': 0.24,
    },
    {
      'id': 'p10',
      'num': '9',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.50,
      'y': 0.17,
    },
    {
      'id': 'p11',
      'num': '11',
      'pos': 'LW',
      'name': 'جناح أيسر',
      'x': 0.22,
      'y': 0.24,
    },
  ],
  '4-2-3-1': [
    {'id': 'p1', 'num': '1', 'pos': 'GK', 'name': 'حارس', 'x': 0.50, 'y': 0.90},
    {
      'id': 'p2',
      'num': '2',
      'pos': 'RB',
      'name': 'ظهير أيمن',
      'x': 0.82,
      'y': 0.72,
    },
    {
      'id': 'p3',
      'num': '4',
      'pos': 'RCB',
      'name': 'قلب دفاع',
      'x': 0.61,
      'y': 0.75,
    },
    {
      'id': 'p4',
      'num': '5',
      'pos': 'LCB',
      'name': 'قلب دفاع',
      'x': 0.39,
      'y': 0.75,
    },
    {
      'id': 'p5',
      'num': '3',
      'pos': 'LB',
      'name': 'ظهير أيسر',
      'x': 0.18,
      'y': 0.72,
    },
    {
      'id': 'p6',
      'num': '6',
      'pos': 'RDM',
      'name': 'ارتكاز',
      'x': 0.62,
      'y': 0.56,
    },
    {
      'id': 'p7',
      'num': '8',
      'pos': 'LDM',
      'name': 'ارتكاز',
      'x': 0.38,
      'y': 0.56,
    },
    {
      'id': 'p8',
      'num': '7',
      'pos': 'RW',
      'name': 'جناح أيمن',
      'x': 0.78,
      'y': 0.34,
    },
    {
      'id': 'p9',
      'num': '10',
      'pos': 'CAM',
      'name': 'صانع ألعاب',
      'x': 0.50,
      'y': 0.34,
    },
    {
      'id': 'p10',
      'num': '11',
      'pos': 'LW',
      'name': 'جناح أيسر',
      'x': 0.22,
      'y': 0.34,
    },
    {
      'id': 'p11',
      'num': '9',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.50,
      'y': 0.16,
    },
  ],
  '4-4-2': [
    {'id': 'p1', 'num': '1', 'pos': 'GK', 'name': 'حارس', 'x': 0.50, 'y': 0.90},
    {
      'id': 'p2',
      'num': '2',
      'pos': 'RB',
      'name': 'ظهير أيمن',
      'x': 0.82,
      'y': 0.72,
    },
    {
      'id': 'p3',
      'num': '4',
      'pos': 'RCB',
      'name': 'قلب دفاع',
      'x': 0.61,
      'y': 0.75,
    },
    {
      'id': 'p4',
      'num': '5',
      'pos': 'LCB',
      'name': 'قلب دفاع',
      'x': 0.39,
      'y': 0.75,
    },
    {
      'id': 'p5',
      'num': '3',
      'pos': 'LB',
      'name': 'ظهير أيسر',
      'x': 0.18,
      'y': 0.72,
    },
    {
      'id': 'p6',
      'num': '7',
      'pos': 'RM',
      'name': 'وسط أيمن',
      'x': 0.80,
      'y': 0.46,
    },
    {'id': 'p7', 'num': '6', 'pos': 'RCM', 'name': 'وسط', 'x': 0.60, 'y': 0.49},
    {'id': 'p8', 'num': '8', 'pos': 'LCM', 'name': 'وسط', 'x': 0.40, 'y': 0.49},
    {
      'id': 'p9',
      'num': '11',
      'pos': 'LM',
      'name': 'وسط أيسر',
      'x': 0.20,
      'y': 0.46,
    },
    {
      'id': 'p10',
      'num': '9',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.61,
      'y': 0.20,
    },
    {
      'id': 'p11',
      'num': '10',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.39,
      'y': 0.20,
    },
  ],
  '3-5-2': [
    {'id': 'p1', 'num': '1', 'pos': 'GK', 'name': 'حارس', 'x': 0.50, 'y': 0.90},
    {
      'id': 'p2',
      'num': '4',
      'pos': 'RCB',
      'name': 'قلب دفاع',
      'x': 0.70,
      'y': 0.74,
    },
    {
      'id': 'p3',
      'num': '5',
      'pos': 'CB',
      'name': 'قلب دفاع',
      'x': 0.50,
      'y': 0.76,
    },
    {
      'id': 'p4',
      'num': '6',
      'pos': 'LCB',
      'name': 'قلب دفاع',
      'x': 0.30,
      'y': 0.74,
    },
    {
      'id': 'p5',
      'num': '2',
      'pos': 'RWB',
      'name': 'وينج باك',
      'x': 0.86,
      'y': 0.50,
    },
    {'id': 'p6', 'num': '8', 'pos': 'RCM', 'name': 'وسط', 'x': 0.65, 'y': 0.48},
    {
      'id': 'p7',
      'num': '14',
      'pos': 'CDM',
      'name': 'ارتكاز',
      'x': 0.50,
      'y': 0.57,
    },
    {
      'id': 'p8',
      'num': '10',
      'pos': 'LCM',
      'name': 'وسط',
      'x': 0.35,
      'y': 0.48,
    },
    {
      'id': 'p9',
      'num': '3',
      'pos': 'LWB',
      'name': 'وينج باك',
      'x': 0.14,
      'y': 0.50,
    },
    {
      'id': 'p10',
      'num': '9',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.61,
      'y': 0.20,
    },
    {
      'id': 'p11',
      'num': '11',
      'pos': 'ST',
      'name': 'مهاجم',
      'x': 0.39,
      'y': 0.20,
    },
  ],
};

const List<String> kSpZones = [
  'القائم القريب',
  'العمق / 6 ياردة',
  'القائم البعيد',
  'قصيرة يمين',
  'قوس الجزاء / ثانية',
  'قصيرة شمال',
];

// ---------------------------------------------------------------------------
// Main Screen
// ---------------------------------------------------------------------------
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
  String _formation = '4-3-3';
  String _pitchMode = 'after'; // 'after' or 'starting'
  String _shapeInPoss = '';
  String _shapeOutPoss = '';
  String _shapeAfterSubs = '';
  String _proStrengths = '';
  String _proWeaknesses = '';

  // Data Lists
  List<PitchPlayer> _lineup = [];
  final List<BenchPlayer> _bench = [];
  final List<ScoutEvent> _events = [];
  final List<GoalRecord> _goals = [];
  final List<SubRecord> _subs = [];
  final List<SetPieceRecord> _setPieces = [];
  final List<ChanceRecord> _chances = [];
  final List<DangerousExtra> _dangerousExtra = [];

  // Live Tab UI state
  String _timelineFilter = 'all';
  final TextEditingController _quickNoteCtrl = TextEditingController();
  final TextEditingController _inGoalNumCtrl = TextEditingController();
  final TextEditingController _inSubOutCtrl = TextEditingController();
  final TextEditingController _inSubInCtrl = TextEditingController();
  final Map<String, TextEditingController> _indivCtrls = {
    'chance': TextEditingController(),
    'shot': TextEditingController(),
    'star': TextEditingController(),
    'yellow': TextEditingController(),
    'red': TextEditingController(),
    'err': TextEditingController(),
  };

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
  final String _chType = 'لعب مفتوح';
  final String _chBody = 'قدم يمنى';
  String _chQuality = 'متوسطة';
  String _chOutcome = 'على المرمى (تصدي)';
  final TextEditingController _chShooterCtrl = TextEditingController();
  final TextEditingController _chAssistCtrl = TextEditingController();
  final TextEditingController _chNoteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 6, vsync: this);
    _lineup = _buildLineup(_formation);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabCtrl.dispose();
    _quickNoteCtrl.dispose();
    _inGoalNumCtrl.dispose();
    _inSubOutCtrl.dispose();
    _inSubInCtrl.dispose();
    for (final c in _indivCtrls.values) {
      c.dispose();
    }
    _benchNumCtrl.dispose();
    _benchPosCtrl.dispose();
    _benchNameCtrl.dispose();
    _spTakerCtrl.dispose();
    _spRestDefCtrl.dispose();
    _spNoteCtrl.dispose();
    _chShooterCtrl.dispose();
    _chAssistCtrl.dispose();
    _chNoteCtrl.dispose();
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
      );
    });
  }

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
                    '$_teamName $_scoreUs - $_scoreOpp $_opponentName',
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
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildLiveTab(),
          _buildPitchTab(),
          _buildSetPiecesTab(),
          _buildChancesTab(),
          _buildSubsAndDangerTab(),
          _buildReportTab(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Tab 1: Live Logging
  // -------------------------------------------------------------------------
  Widget _buildLiveTab() {
    final filtered =
        _events
            .where((e) => _timelineFilter == 'all' || e.cat == _timelineFilter)
            .toList();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // Shortcut buttons to detailed tabs
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kGreen,
                  side: BorderSide(color: kGreen.withValues(alpha: 0.5)),
                ),
                onPressed: () => _tabCtrl.animateTo(3),
                icon: const Icon(Icons.sports_soccer, size: 16),
                label: const Text(
                  'تسجيل فرصة على الخريطة',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kGold,
                  side: BorderSide(color: kGold.withValues(alpha: 0.5)),
                ),
                onPressed: () => _tabCtrl.animateTo(2),
                icon: const Icon(Icons.flag, size: 16),
                label: const Text(
                  'تحليل ركنية / فاول',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Quick Team-level Tactical Tags
        _card(
          title: 'لقطات جماعية وتكتيكية — $_teamName',
          dotColor: kGreen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _quickNoteCtrl,
                decoration: const InputDecoration(
                  hintText: 'ملاحظة سريعة تُرفق بالضغطة القادمة (اختياري)...',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _tagBtn('بناء من الخلف', 'attack', kGreen),
                  _tagBtn('تدرج من العمق', 'attack', kGreen),
                  _tagBtn('تدرج من الطرف', 'attack', kGreen),
                  _tagBtn('كرة طويلة', 'attack', kGreen),
                  _tagBtn('ضغط عالي', 'defense', kBlue),
                  _tagBtn('بلوك دفاعي', 'defense', kBlue),
                  _tagBtn('فراغ بين الخطوط', 'defense', kBlue),
                  _tagBtn('مساحة خلف الظهير', 'defense', kBlue),
                  _tagBtn('تحول هجومي', 'transition', kPurple),
                  _tagBtn('ضعف تحول دفاعي', 'transition', kPurple),
                  _tagBtn('خلل كرة ثابتة', 'setpiece', kGold),
                  _tagBtn('رمية تماس خطيرة', 'setpiece', kGold),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Inline Player-Number Rows
        _card(
          title: 'أحداث فردية مباشرة (برقم اللاعبة)',
          dotColor: kRed,
          child: Column(
            children: [
              _inlineGoalRow(),
              const SizedBox(height: 6),
              _inlineSubRow(),
              const SizedBox(height: 6),
              _inlineEventRow('chance', 'فرصة خطيرة', 'attack', kGreen),
              const SizedBox(height: 6),
              _inlineEventRow('shot', 'تسديدة على المرمى', 'attack', kGreen),
              const SizedBox(height: 6),
              _inlineEventRow('star', '⭐ لقطة خطورة', 'alert', kGold),
              const SizedBox(height: 6),
              _inlineEventRow('yellow', 'بطاقة صفراء', 'alert', kRed),
              const SizedBox(height: 6),
              _inlineEventRow('red', 'بطاقة حمراء', 'alert', kRed),
              const SizedBox(height: 6),
              _inlineEventRow('err', 'خطأ فردي مكلف', 'alert', kRed),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Timeline
        _card(
          title: 'شريط الأحداث المباشر',
          dotColor: kGold,
          trailing: TextButton.icon(
            onPressed:
                _events.isEmpty
                    ? null
                    : () {
                      final removed = _events.first;
                      setState(() => _events.removeAt(0));
                      _toast('تم التراجع عن: ${removed.label}');
                    },
            icon: const Icon(Icons.undo, size: 16, color: kRed),
            label: const Text(
              'تراجع',
              style: TextStyle(color: kRed, fontSize: 12),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in const [
                      ['all', 'الكل'],
                      ['attack', 'هجوم'],
                      ['defense', 'دفاع'],
                      ['transition', 'تحولات'],
                      ['setpiece', 'ثابتة'],
                      ['goal', 'أهداف'],
                      ['sub', 'تبديلات'],
                    ])
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: Text(
                            entry[1],
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: _timelineFilter == entry[0],
                          selectedColor: kGold.withValues(alpha: 0.25),
                          onSelected:
                              (_) => setState(() => _timelineFilter = entry[0]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'مفيش أحداث مسجلة هنا لسه.',
                      style: TextStyle(color: kMuted, fontSize: 12),
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (e) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kBgElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: kCard,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            e.minute,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: kGold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.player.isNotEmpty
                                    ? '${e.label} — ${e.player}'
                                    : e.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              if (e.note.isNotEmpty)
                                Text(
                                  e.note,
                                  style: const TextStyle(
                                    color: kMuted,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            size: 16,
                            color: kMuted,
                          ),
                          onPressed:
                              () => setState(
                                () => _events.removeWhere((x) => x.id == e.id),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tagBtn(String label, String cat, Color color) {
    return InkWell(
      onTap: () => _logQuickEvent(cat, label),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _inlineGoalRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: kRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              '⚽ هدف',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: _openGoalDialog,
            child: const Text(
              '+هدف علينا/تفاصيل',
              style: TextStyle(fontSize: 10, color: kGold),
            ),
          ),
          SizedBox(
            width: 68,
            child: TextField(
              controller: _inGoalNumCtrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'رقم #',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              foregroundColor: kBg,
            ),
            onPressed: () {
              final player = _resolveByNum(_inGoalNumCtrl.text);
              setState(() {
                _goals.insert(
                  0,
                  GoalRecord(
                    id: _uid(),
                    forUs: true,
                    minute: _currentMinStr,
                    scorer: player.isEmpty ? 'غير محدد' : player,
                    type: 'لعب مفتوح',
                    note: _quickNoteCtrl.text.trim(),
                  ),
                );
              });
              _logQuickEvent('goal', '⚽ هدف', player: player);
              _inGoalNumCtrl.clear();
            },
            child: const Text(
              'تسجيل',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inlineSubRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: kRed.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kRed.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Text(
            '⇄ تبديل',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const Spacer(),
          SizedBox(
            width: 62,
            child: TextField(
              controller: _inSubOutCtrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'خارج',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            width: 62,
            child: TextField(
              controller: _inSubInCtrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'داخل',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              foregroundColor: kBg,
            ),
            onPressed: () {
              final outClean = _inSubOutCtrl.text.trim().replaceAll('#', '');
              final inClean = _inSubInCtrl.text.trim().replaceAll('#', '');
              if (outClean.isEmpty && inClean.isEmpty) {
                _toast('اكتب رقم الخارجة أو الداخلة');
                return;
              }
              final outP = _resolveByNum(outClean);
              final inP = _resolveByNum(inClean);
              final min = _currentMinStr;
              setState(() {
                _subs.insert(
                  0,
                  SubRecord(
                    id: _uid(),
                    minute: min,
                    outPlayer: outP.isEmpty ? '-' : outP,
                    inPlayer: inP.isEmpty ? '-' : inP,
                    shift: _quickNoteCtrl.text.trim(),
                  ),
                );
                for (final p in _lineup) {
                  if (p.num == outClean && inClean.isNotEmpty) {
                    p.subbed = true;
                    p.subMin = min;
                    p.subOutLabel = '#${p.num}';
                    p.subInNum = inClean;
                    BenchPlayer? bm;
                    for (final b in _bench) {
                      if (b.num == inClean) {
                        bm = b;
                        break;
                      }
                    }
                    p.subInName = bm?.name ?? '#$inClean';
                    if (bm != null) {
                      bm.entered = true;
                      bm.enteredMin = min;
                    }
                  }
                }
              });
              _logQuickEvent(
                'sub',
                '⇄ تبديل',
                player:
                    '${outP.isEmpty ? '-' : outP} ← ${inP.isEmpty ? '-' : inP}',
                fromTab: true,
              );
              _inSubOutCtrl.clear();
              _inSubInCtrl.clear();
            },
            child: const Text(
              'تسجيل',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inlineEventRow(String key, String label, String cat, Color color) {
    final ctrl = _indivCtrls[key]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
          SizedBox(
            width: 68,
            child: TextField(
              controller: ctrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'رقم #',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          const SizedBox(width: 6),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGold,
              foregroundColor: kBg,
            ),
            onPressed: () {
              final player = _resolveByNum(ctrl.text);
              _logQuickEvent(cat, label, player: player);
              ctrl.clear();
            },
            child: const Text(
              'تسجيل',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Tab 2: Pitch Board & Bench
  // -------------------------------------------------------------------------
  Widget _buildPitchTab() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'اللوحة التكتيكية — $_teamName',
          dotColor: kGold,
          trailing: DropdownButton<String>(
            value: _formation,
            dropdownColor: kCard,
            underline: const SizedBox.shrink(),
            items:
                kFormations.keys
                    .map(
                      (f) => DropdownMenuItem(
                        value: f,
                        child: Text(
                          f,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _formation = val;
                _lineup = _buildLineup(val, prev: _lineup);
              });
            },
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text(
                      'بعد التبديلات',
                      style: TextStyle(fontSize: 11),
                    ),
                    selected: _pitchMode == 'after',
                    selectedColor: kGold.withValues(alpha: 0.25),
                    onSelected: (_) => setState(() => _pitchMode = 'after'),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text(
                      'التشكيل الأساسي',
                      style: TextStyle(fontSize: 11),
                    ),
                    selected: _pitchMode == 'starting',
                    selectedColor: kGold.withValues(alpha: 0.25),
                    onSelected: (_) => setState(() => _pitchMode = 'starting'),
                  ),
                ],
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
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          CustomPaint(
                            size: Size(
                              constraints.maxWidth,
                              constraints.maxHeight,
                            ),
                            painter: _PitchPainter(),
                          ),
                          ..._lineup.map((p) {
                            final showSub = _pitchMode == 'after' && p.subbed;
                            final dispNum =
                                (showSub && p.subInNum != null)
                                    ? p.subInNum!
                                    : p.num;
                            final dispName =
                                (showSub && p.subInName != null)
                                    ? p.subInName!
                                    : p.name;
                            return Positioned(
                              left: p.x * constraints.maxWidth - 36,
                              top: p.y * constraints.maxHeight - 26,
                              width: 72,
                              child: GestureDetector(
                                onTap: () => _openPlayerDialog(p),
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
                                              showSub
                                                  ? kRed
                                                  : (p.dangerous
                                                      ? kGold
                                                      : kBlue),
                                          width: 2.2,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        dispNum,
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
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        dispName,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (showSub && p.subMin != null)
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
                                          '⇄ ${p.subMin}',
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
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'اضغط على أي لاعب لتعديل الرقم/الاسم أو تمييزه كـ ⭐ لاعب خطير',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'دكة البدلاء (${_bench.length})',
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
                        hintText: 'الاسم / الوصف',
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: kGold,
                      foregroundColor: kBg,
                    ),
                    onPressed: () {
                      final num = _benchNumCtrl.text.trim();
                      final name = _benchNameCtrl.text.trim();
                      setState(() {
                        _bench.add(
                          BenchPlayer(
                            id: _uid(),
                            num: num.isEmpty ? '-' : num,
                            pos:
                                _benchPosCtrl.text.trim().isEmpty
                                    ? 'SUB'
                                    : _benchPosCtrl.text.trim(),
                            name: name.isEmpty ? 'بديل' : name,
                          ),
                        );
                      });
                      _benchNumCtrl.clear();
                      _benchPosCtrl.clear();
                      _benchNameCtrl.clear();
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_bench.isEmpty)
                const Text(
                  'مفيش بدلاء مضافين لسه.',
                  style: TextStyle(color: kMuted, fontSize: 12),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children:
                      _bench
                          .map(
                            (b) => Chip(
                              backgroundColor:
                                  b.entered
                                      ? kRed.withValues(alpha: 0.2)
                                      : kBgElevated,
                              label: Text(
                                '#${b.num} (${b.pos}) ${b.name}${b.entered ? ' • شارك ${b.enteredMin}' : ''}',
                              ),
                              onDeleted:
                                  () => setState(
                                    () =>
                                        _bench.removeWhere((x) => x.id == b.id),
                                  ),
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

  // -------------------------------------------------------------------------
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
                      onChanged: (v) => setState(() => _spType = v ?? _spType),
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
                          (v) => setState(() => _spDelivery = v ?? _spDelivery),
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
                        onTap: () => setState(() => _spZone = z),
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
                          (v) => setState(() => _spMarking = v ?? _spMarking),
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
                          (v) => setState(() => _spOutcome = v ?? _spOutcome),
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
                onChanged: (v) => setState(() => _spThreat = v ?? false),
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
                    setState(() {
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
                      () => setState(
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
                        setState(() {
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
                              painter: _ShotMapPainter(),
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
                    child: TextField(
                      controller: _chShooterCtrl,
                      decoration: const InputDecoration(
                        hintText: 'المسدّد (# / وصف)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _chAssistCtrl,
                      decoration: const InputDecoration(
                        hintText: 'الصانع (اختياري)',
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
                          (v) => setState(() => _chQuality = v ?? _chQuality),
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
                          (v) => setState(() => _chOutcome = v ?? _chOutcome),
                    ),
                  ),
                ],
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
                    final shooter =
                        _chShooterCtrl.text.trim().isEmpty
                            ? 'غير محدد'
                            : _chShooterCtrl.text.trim();
                    final min = _currentMinStr;
                    setState(() {
                      _chances.insert(
                        0,
                        ChanceRecord(
                          id: _uid(),
                          minute: min,
                          shooter: shooter,
                          assist: _chAssistCtrl.text.trim(),
                          type: _chType,
                          body: _chBody,
                          quality: _chQuality,
                          outcome: _chOutcome,
                          note: _chNoteCtrl.text.trim(),
                          xg: xg,
                          x: _shotPos.dx,
                          y: _shotPos.dy,
                        ),
                      );
                      if (_chOutcome.contains('هدف')) {
                        _goals.insert(
                          0,
                          GoalRecord(
                            id: _uid(),
                            forUs: true,
                            minute: min,
                            scorer: shooter,
                            type: _chType,
                            note: _chNoteCtrl.text.trim(),
                          ),
                        );
                      }
                      _chShooterCtrl.clear();
                      _chAssistCtrl.clear();
                      _chNoteCtrl.clear();
                    });
                    _logQuickEvent(
                      _chOutcome.contains('هدف') ? 'goal' : 'attack',
                      'فرصة $_chQuality (xG ${xg.toStringAsFixed(2)})',
                      player: shooter,
                      fromTab: true,
                    );
                  },
                  child: const Text(
                    'حفظ الفرصة',
                    style: TextStyle(fontWeight: FontWeight.bold),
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
  // Tab 5: Subs, Dangerous Players & Goals
  // -------------------------------------------------------------------------
  Widget _buildSubsAndDangerTab() {
    final starred = _lineup.where((p) => p.dangerous).toList();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'أخطر اللاعبات (${starred.length + _dangerousExtra.length})',
          dotColor: kGold,
          trailing: TextButton(
            onPressed: _openAddDangerDialog,
            child: const Text('+ إضافة', style: TextStyle(color: kGold)),
          ),
          child: Column(
            children: [
              if (starred.isEmpty && _dangerousExtra.isEmpty)
                const Text(
                  'ميّز أي لاعبة بـ ⭐ من الملعب أو اضغط "+ إضافة".',
                  style: TextStyle(color: kMuted, fontSize: 12),
                ),
              ...starred.map(
                (p) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.star, color: kGold),
                  title: Text(
                    '#${p.num} (${p.pos}) ${p.name}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    p.reason.isEmpty ? 'عنصر خطير' : p.reason,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              ..._dangerousExtra.map(
                (d) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.star, color: kGold),
                  title: Text(
                    '${d.name} (${d.pos})',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    d.reason,
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed:
                        () => setState(
                          () =>
                              _dangerousExtra.removeWhere((x) => x.id == d.id),
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'سجل التبديلات (${_subs.length})',
          dotColor: kRed,
          child:
              _subs.isEmpty
                  ? const Text(
                    'لا توجد تبديلات بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _subs
                            .map(
                              (s) => ListTile(
                                dense: true,
                                leading: Text(
                                  s.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '▼ ${s.outPlayer} ⇄ ▲ ${s.inPlayer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                subtitle:
                                    s.shift.isNotEmpty ? Text(s.shift) : null,
                              ),
                            )
                            .toList(),
                  ),
        ),
        const SizedBox(height: 10),
        _card(
          title: 'الأهداف (${_goals.length})',
          dotColor: kGreen,
          child:
              _goals.isEmpty
                  ? const Text(
                    'لا توجد أهداف بعد.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  )
                  : Column(
                    children:
                        _goals
                            .map(
                              (g) => ListTile(
                                dense: true,
                                leading: Text(
                                  g.minute,
                                  style: const TextStyle(
                                    color: kGold,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                title: Text(
                                  '⚽ ${g.forUs ? _teamName : _opponentName} — ${g.scorer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${g.type}${g.note.isNotEmpty ? ' • ${g.note}' : ''}',
                                ),
                              ),
                            )
                            .toList(),
                  ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Tab 6: Report Preview & Export
  // -------------------------------------------------------------------------
  String _buildReportText() {
    final xgTotal = _chances
        .fold<double>(0, (s, c) => s + c.xg)
        .toStringAsFixed(2);
    final lines = <String>[
      'تقرير سكاوتينج: $_teamName ($_scoreUs - $_scoreOpp) $_opponentName',
      [_comp, _date, _venue, _weather].where((e) => e.isNotEmpty).join(' | '),
      '',
      '## التشكيل والشكل التكتيكي',
      '- الخطة الأساسية: $_formation',
      if (_shapeInPoss.isNotEmpty) '- بالكرة: $_shapeInPoss',
      if (_shapeOutPoss.isNotEmpty) '- بدون كرة: $_shapeOutPoss',
      if (_shapeAfterSubs.isNotEmpty) '- بعد التبديلات: $_shapeAfterSubs',
      '',
      '## نقاط القوة وضعف الفريق',
      if (_proStrengths.isNotEmpty) '- نقاط القوة: $_proStrengths',
      if (_proWeaknesses.isNotEmpty) '- نقاط الضعف: $_proWeaknesses',
      '',
      '## ملخص البيانات',
      '- عدد الكرات الثابتة: ${_setPieces.length}',
      '- عدد الفرص: ${_chances.length}',
      '- مجموع xG: $xgTotal',
      '- التبديلات: ${_subs.length}',
      '- الأخطر: ${_lineup.where((p) => p.dangerous).length + _dangerousExtra.length}',
      '',
      '## الأخطر',
      for (final p in _lineup.where((p) => p.dangerous))
        '- #${p.num} ${p.name} (${p.pos})${p.reason.isNotEmpty ? ': ${p.reason}' : ''}',
      for (final d in _dangerousExtra)
        '- ${d.name} (${d.pos})${d.reason.isNotEmpty ? ': ${d.reason}' : ''}',
      '',
      '## التبديلات',
      for (final s in _subs)
        '- ${s.minute}: ${s.outPlayer} ← ${s.inPlayer}${s.shift.isNotEmpty ? ' (${s.shift})' : ''}',
      '',
      '## الكرات الثابتة',
      for (final sp in _setPieces)
        '- ${sp.minute}: ${sp.type}، ${sp.delivery}، ${sp.zone}، ${sp.outcome}${sp.note.isNotEmpty ? ' — ${sp.note}' : ''}',
      '',
      '## الفرص',
      for (final c in _chances)
        '- ${c.minute}: ${c.shooter} — ${c.quality}، xG ${c.xg.toStringAsFixed(2)}، ${c.outcome}${c.note.isNotEmpty ? ' — ${c.note}' : ''}',
      '',
      '## الأحداث',
      for (final e in _events)
        '- ${e.minute} ${e.label}${e.player.isNotEmpty ? ' — ${e.player}' : ''}${e.note.isNotEmpty ? ' — ${e.note}' : ''}',
    ];
    return lines.join('\n');
  }

  Widget _buildReportTab() {
    final report = _buildReportText();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _card(
          title: 'التقرير الجاهز',
          dotColor: kGold,
          trailing: TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report));
              _toast('تم نسخ التقرير');
            },
            icon: const Icon(Icons.copy, size: 16, color: kGold),
            label: const Text('نسخ', style: TextStyle(color: kGold)),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kBgElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: SelectableText(
              report,
              style: const TextStyle(fontSize: 12, height: 1.45),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required Color dotColor,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  void _openMatchDialog() {
    final team = TextEditingController(text: _teamName);
    final opponent = TextEditingController(text: _opponentName);
    final comp = TextEditingController(text: _comp);
    final venue = TextEditingController(text: _venue);
    final date = TextEditingController(text: _date);
    final weather = TextEditingController(text: _weather);
    final inPoss = TextEditingController(text: _shapeInPoss);
    final outPoss = TextEditingController(text: _shapeOutPoss);
    final afterSubs = TextEditingController(text: _shapeAfterSubs);
    final strengths = TextEditingController(text: _proStrengths);
    final weaknesses = TextEditingController(text: _proWeaknesses);

    showDialog<void>(
      context: context,

      builder:
          (dialogContext) => AlertDialog(
            title: const Text('بيانات المباراة'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: team,
                      decoration: const InputDecoration(
                        labelText: 'اسم الفريق',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: opponent,
                      decoration: const InputDecoration(
                        labelText: 'اسم المنافس',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: comp,
                      decoration: const InputDecoration(labelText: 'البطولة'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: venue,
                      decoration: const InputDecoration(
                        labelText: 'الملعب / المكان',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: date,
                      decoration: const InputDecoration(labelText: 'التاريخ'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: weather,
                      decoration: const InputDecoration(labelText: 'الطقس'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: inPoss,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بالكرة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: outPoss,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بدون كرة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: afterSubs,
                      decoration: const InputDecoration(
                        labelText: 'الشكل بعد التبديلات',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: strengths,
                      decoration: const InputDecoration(
                        labelText: 'نقاط القوة',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: weaknesses,
                      decoration: const InputDecoration(
                        labelText: 'نقاط الضعف',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  setState(() {
                    _teamName =
                        team.text.trim().isEmpty ? 'الفريق' : team.text.trim();
                    _opponentName =
                        opponent.text.trim().isEmpty
                            ? 'المنافس'
                            : opponent.text.trim();
                    _comp = comp.text.trim();
                    _venue = venue.text.trim();
                    _date = date.text.trim();
                    _weather = weather.text.trim();
                    _shapeInPoss = inPoss.text.trim();
                    _shapeOutPoss = outPoss.text.trim();
                    _shapeAfterSubs = afterSubs.text.trim();
                    _proStrengths = strengths.text.trim();
                    _proWeaknesses = weaknesses.text.trim();
                  });
                  Navigator.pop(dialogContext);
                },
                child: const Text('حفظ'),
              ),
            ],
          ),
    );
  }

  void _openGoalDialog() {
    final minute = TextEditingController(text: _currentMinStr);
    final scorer = TextEditingController();
    final note = TextEditingController();
    bool forUs = true;
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: const Text('تسجيل هدف'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: true, label: Text('علينا')),
                          ButtonSegment(
                            value: false,
                            label: Text('على المنافس'),
                          ),
                        ],
                        selected: {forUs},
                        onSelectionChanged:
                            (values) =>
                                setDialogState(() => forUs = values.first),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: minute,
                        decoration: const InputDecoration(labelText: 'الدقيقة'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: scorer,
                        decoration: const InputDecoration(
                          labelText: 'اللاعبة / الهداف',
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: note,
                        decoration: const InputDecoration(labelText: 'ملاحظة'),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _goals.insert(
                            0,
                            GoalRecord(
                              id: _uid(),
                              forUs: forUs,
                              minute:
                                  minute.text.trim().isEmpty
                                      ? _currentMinStr
                                      : minute.text.trim(),
                              scorer:
                                  scorer.text.trim().isEmpty
                                      ? 'غير محدد'
                                      : scorer.text.trim(),
                              type: 'لعب مفتوح',
                              note: note.text.trim(),
                            ),
                          );
                        });
                        _logQuickEvent(
                          'goal',
                          forUs ? '⚽ هدف لنا' : '⚽ هدف في مرمانا',
                          player: scorer.text.trim(),
                        );
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('تسجيل'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _openPlayerDialog(PitchPlayer player) {
    final num = TextEditingController(text: player.num);
    final name = TextEditingController(text: player.name);
    final reason = TextEditingController(text: player.reason);
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  title: Text('تعديل ${player.pos}'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: num,
                        decoration: const InputDecoration(labelText: 'الرقم'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: name,
                        decoration: const InputDecoration(labelText: 'الاسم'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: reason,
                        decoration: const InputDecoration(
                          labelText: 'سبب الخطورة (اختياري)',
                        ),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: player.dangerous,
                        title: const Text('لاعب خطير ⭐'),
                        onChanged:
                            (value) => setDialogState(
                              () => player.dangerous = value ?? false,
                            ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          player.num =
                              num.text.trim().isEmpty ? '-' : num.text.trim();
                          player.name =
                              name.text.trim().isEmpty
                                  ? 'لاعب'
                                  : name.text.trim();
                          player.reason = reason.text.trim();
                        });
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('حفظ'),
                    ),
                  ],
                ),
          ),
    );
  }

  void _openAddDangerDialog() {
    final name = TextEditingController();
    final pos = TextEditingController();
    final reason = TextEditingController();
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('إضافة لاعبة خطيرة'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pos,
                  decoration: const InputDecoration(labelText: 'المركز'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: reason,
                  decoration: const InputDecoration(labelText: 'سبب الخطورة'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  if (name.text.trim().isEmpty) return;
                  setState(
                    () => _dangerousExtra.insert(
                      0,
                      DangerousExtra(
                        id: _uid(),
                        name: name.text.trim(),
                        pos:
                            pos.text.trim().isEmpty
                                ? 'غير محدد'
                                : pos.text.trim(),
                        reason: reason.text.trim(),
                      ),
                    ),
                  );
                  Navigator.pop(dialogContext);
                },
                child: const Text('إضافة'),
              ),
            ],
          ),
    );
  }
}

class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      line,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.09,
      line,
    );
    final boxW = size.width * 0.56;
    final boxH = size.height * 0.16;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height),
        width: boxW,
        height: boxH,
      ),
      line,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, 0),
        width: boxW,
        height: boxH,
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShotMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.31,
        0,
        size.width * 0.38,
        size.height * 0.16,
      ),
      line,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.16),
        width: size.width * 0.34,
        height: size.height * 0.24,
      ),
      math.pi,
      math.pi,
      false,
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
