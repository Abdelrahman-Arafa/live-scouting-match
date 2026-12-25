import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../data/formations.dart';
import '../models/match_report_document.dart';
import '../models/scouting_models.dart';
import '../services/pdf_report_service.dart';
import '../services/scouting_model_codec.dart';
import '../services/supabase_match_repository.dart';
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
part 'scouting_home_page/substitutions_tab.dart';

String _snapshotString(
  Map<String, dynamic> data,
  String key, [
  String fallback = '',
]) {
  final value = data[key];
  return value is String ? value : fallback;
}

int _snapshotInt(Map<String, dynamic> data, String key, [int fallback = 0]) {
  final value = data[key];
  return value is num ? value.toInt() : fallback;
}

double _snapshotDouble(
  Map<String, dynamic> data,
  String key, [
  double fallback = 0,
]) {
  final value = data[key];
  return value is num ? value.toDouble() : fallback;
}

bool _snapshotBool(
  Map<String, dynamic> data,
  String key, [
  bool fallback = false,
]) {
  final value = data[key];
  return value is bool ? value : fallback;
}

List<T> _snapshotList<T>(Object? value, T Function(Object?) decode) {
  if (value == null) return [];
  if (value is! List) {
    throw const FormatException('قائمة بيانات المباراة المحفوظة غير صالحة.');
  }
  return value.map(decode).toList();
}

List<T>? _snapshotNullableList<T>(Object? value, T Function(Object?) decode) {
  if (value == null) return null;
  return _snapshotList(value, decode);
}

class ScoutingHomePage extends StatefulWidget {
  const ScoutingHomePage({super.key, this.matchRepository});

  final MatchRepository? matchRepository;

  @override
  State<ScoutingHomePage> createState() => _ScoutingHomePageState();
}

class _ScoutingHomePageState extends State<ScoutingHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  Timer? _timer;
  Timer? _saveDebounce;
  Completer<void>? _saveCompleter;
  String _matchId = DateTime.now().microsecondsSinceEpoch.toString();
  bool _isRestoringMatch = false;
  bool _isSavingMatch = false;
  bool _saveAgain = false;
  bool _hasMatchData = false;
  String? _saveError;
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

  void _update(VoidCallback callback) {
    setState(callback);
    _hasMatchData = true;
    _scheduleAutoSave();
  }

  void _scheduleAutoSave() {
    if (widget.matchRepository == null || _isRestoringMatch || !_hasMatchData) {
      return;
    }
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 700), () {
      _saveCurrentMatch(silent: true);
    });
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 12, vsync: this);
    _teamALineup = _buildLineup(_teamAFormation);
    _teamBLineup = _buildLineup(_teamBFormation);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveDebounce?.cancel();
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

  Map<String, dynamic> _buildMatchData() => {
    'version': 1,
    'seconds': _seconds,
    'half': _half,
    'teamName': _teamName,
    'opponentName': _opponentName,
    'competition': _comp,
    'venue': _venue,
    'date': _date,
    'weather': _weather,
    'teamAFormation': _teamAFormation,
    'teamBFormation': _teamBFormation,
    'pitchTeam': _pitchTeam,
    'pitchMode': _pitchMode,
    'shapeInPoss': _shapeInPoss,
    'shapeOutPoss': _shapeOutPoss,
    'shapeAfterSubs': _shapeAfterSubs,
    'proStrengths': _proStrengths,
    'proWeaknesses': _proWeaknesses,
    'teamALineup': _teamALineup.map(pitchPlayerToJson).toList(),
    'teamBLineup': _teamBLineup.map(pitchPlayerToJson).toList(),
    'teamAAfterLineup': _teamAAfterLineup?.map(pitchPlayerToJson).toList(),
    'teamBAfterLineup': _teamBAfterLineup?.map(pitchPlayerToJson).toList(),
    'teamABench': _teamABench.map(benchPlayerToJson).toList(),
    'teamBBench': _teamBBench.map(benchPlayerToJson).toList(),
    'events': _events.map(scoutEventToJson).toList(),
    'goals': _goals.map(goalRecordToJson).toList(),
    'subs': _subs.map(subRecordToJson).toList(),
    'penalties': _penalties.map(penaltyRecordToJson).toList(),
    'fouls': _fouls.map(foulRecordToJson).toList(),
    'setPieces': _setPieces.map(setPieceRecordToJson).toList(),
    'chances': _chances.map(chanceRecordToJson).toList(),
    'dangerousExtra': _dangerousExtra.map(dangerousExtraToJson).toList(),
    'spType': _spType,
    'spDelivery': _spDelivery,
    'spZone': _spZone,
    'spMarking': _spMarking,
    'spOutcome': _spOutcome,
    'spThreat': _spThreat,
    'shotX': _shotPos.dx,
    'shotY': _shotPos.dy,
    'chType': _chType,
    'chBody': _chBody,
    'chQuality': _chQuality,
    'chOutcome': _chOutcome,
    'chShooter': _chShooter,
    'chAssist': _chAssist,
    'chLane': _chLane,
    'chFinish': _chFinish,
    'chZone': _chZone,
    'chTacticalStarts': _chTacticalStarts.toList(),
    'foulForUs': _foulForUs,
    'foulType': _foulType,
    'foulCard': _foulCard,
    'foulLocation': _foulLocation,
    'penForUs': _penForUs,
    'penAutoGoal': _penAutoGoal,
    'penOutcome': _penOutcome,
    'penDirection': _penDirection,
    'offBuildUp': _offBuildUp,
    'offHighPress': _offHighPress,
    'offFastBreak': _offFastBreak,
    'defRecovery': _defRecovery,
    'defExposed': _defExposed,
  };

  void _restoreMatchData(Map<String, dynamic> data, String id) {
    if (_snapshotInt(data, 'version') != 1) {
      throw const FormatException('إصدار بيانات المباراة غير مدعوم.');
    }

    final teamALineup = _snapshotList(data['teamALineup'], pitchPlayerFromJson);
    final teamBLineup = _snapshotList(data['teamBLineup'], pitchPlayerFromJson);
    final teamAAfterLineup = _snapshotNullableList(
      data['teamAAfterLineup'],
      pitchPlayerFromJson,
    );
    final teamBAfterLineup = _snapshotNullableList(
      data['teamBAfterLineup'],
      pitchPlayerFromJson,
    );
    final teamABench = _snapshotList(data['teamABench'], benchPlayerFromJson);
    final teamBBench = _snapshotList(data['teamBBench'], benchPlayerFromJson);
    final events = _snapshotList(data['events'], scoutEventFromJson);
    final goals = _snapshotList(data['goals'], goalRecordFromJson);
    final subs = _snapshotList(data['subs'], subRecordFromJson);
    final penalties = _snapshotList(data['penalties'], penaltyRecordFromJson);
    final fouls = _snapshotList(data['fouls'], foulRecordFromJson);
    final setPieces = _snapshotList(data['setPieces'], setPieceRecordFromJson);
    final chances = _snapshotList(data['chances'], chanceRecordFromJson);
    final dangerousExtra = _snapshotList(
      data['dangerousExtra'],
      dangerousExtraFromJson,
    );
    final tacticalStarts =
        (data['chTacticalStarts'] as List? ?? []).whereType<String>().toSet();

    _timer?.cancel();
    _saveDebounce?.cancel();
    _isRestoringMatch = true;
    setState(() {
      _matchId = id;
      _seconds = math.max(0, _snapshotInt(data, 'seconds')).toInt();
      _running = false;
      _half = _snapshotString(data, 'half', '1H');
      _teamName = _snapshotString(data, 'teamName', 'الفريق');
      _opponentName = _snapshotString(data, 'opponentName', 'المنافس');
      _comp = _snapshotString(data, 'competition');
      _venue = _snapshotString(data, 'venue');
      _date = _snapshotString(data, 'date', '2026-12-23');
      _weather = _snapshotString(data, 'weather');
      _teamAFormation = _snapshotString(data, 'teamAFormation', '4-3-3');
      _teamBFormation = _snapshotString(data, 'teamBFormation', '4-3-3');
      _pitchTeam = _snapshotString(data, 'pitchTeam', 'A') == 'B' ? 'B' : 'A';
      _pitchMode =
          _snapshotString(data, 'pitchMode', 'after') == 'starting'
              ? 'starting'
              : 'after';
      _shapeInPoss = _snapshotString(data, 'shapeInPoss');
      _shapeOutPoss = _snapshotString(data, 'shapeOutPoss');
      _shapeAfterSubs = _snapshotString(data, 'shapeAfterSubs');
      _proStrengths = _snapshotString(data, 'proStrengths');
      _proWeaknesses = _snapshotString(data, 'proWeaknesses');
      _teamALineup = teamALineup;
      _teamBLineup = teamBLineup;
      _teamAAfterLineup = teamAAfterLineup;
      _teamBAfterLineup = teamBAfterLineup;
      _teamABench
        ..clear()
        ..addAll(teamABench);
      _teamBBench
        ..clear()
        ..addAll(teamBBench);
      _events
        ..clear()
        ..addAll(events);
      _goals
        ..clear()
        ..addAll(goals);
      _subs
        ..clear()
        ..addAll(subs);
      _penalties
        ..clear()
        ..addAll(penalties);
      _fouls
        ..clear()
        ..addAll(fouls);
      _setPieces
        ..clear()
        ..addAll(setPieces);
      _chances
        ..clear()
        ..addAll(chances);
      _dangerousExtra
        ..clear()
        ..addAll(dangerousExtra);
      _spType = _snapshotString(data, 'spType', 'ركنية يمين');
      _spDelivery = _snapshotString(data, 'spDelivery', 'داخلية (In-swing)');
      _spZone = _snapshotString(data, 'spZone', 'العمق / 6 ياردة');
      _spMarking = _snapshotString(data, 'spMarking', 'مختلط (Mixed)');
      _spOutcome = _snapshotString(data, 'spOutcome', 'تشتيت دفاعي');
      _spThreat = _snapshotBool(data, 'spThreat');
      _shotPos = Offset(
        _snapshotDouble(data, 'shotX', 0.5),
        _snapshotDouble(data, 'shotY', 0.28),
      );
      _chType = _snapshotString(data, 'chType', 'لعب مفتوح');
      _chBody = _snapshotString(data, 'chBody', 'قدم يمنى');
      _chQuality = _snapshotString(data, 'chQuality', 'متوسطة');
      _chOutcome = _snapshotString(data, 'chOutcome', 'على المرمى (تصدي)');
      _chShooter = _snapshotString(data, 'chShooter', 'غير محدد');
      _chAssist = _snapshotString(data, 'chAssist', 'بدون صانع');
      _chLane = _snapshotString(data, 'chLane', 'C');
      _chFinish = _snapshotString(data, 'chFinish', 'IN');
      _chZone = _snapshotString(data, 'chZone', 'داخل منطقة الجزاء');
      _chTacticalStarts
        ..clear()
        ..addAll(tacticalStarts);
      _foulForUs = _snapshotBool(data, 'foulForUs', true);
      _foulType = _snapshotString(data, 'foulType', 'عرقلة');
      _foulCard = _snapshotString(data, 'foulCard', 'بدون بطاقة');
      _foulLocation = _snapshotString(data, 'foulLocation', 'الثلث الأوسط');
      _penForUs = _snapshotBool(data, 'penForUs', true);
      _penAutoGoal = _snapshotBool(data, 'penAutoGoal', true);
      _penOutcome = _snapshotString(data, 'penOutcome', 'سُجّلت');
      _penDirection = _snapshotString(data, 'penDirection', 'يمين');
      _offBuildUp = _snapshotInt(data, 'offBuildUp');
      _offHighPress = _snapshotInt(data, 'offHighPress');
      _offFastBreak = _snapshotInt(data, 'offFastBreak');
      _defRecovery = _snapshotInt(data, 'defRecovery');
      _defExposed = _snapshotInt(data, 'defExposed');
    });
    _clearFormControllers();
    _tabCtrl.animateTo(0);
    _isRestoringMatch = false;
  }

  void _clearFormControllers() {
    for (final controller in [
      _quickNoteCtrl,
      _inSubOutCtrl,
      _inSubInCtrl,
      _benchNumCtrl,
      _benchPosCtrl,
      _benchNameCtrl,
      _spTakerCtrl,
      _spRestDefCtrl,
      _spNoteCtrl,
      _chMinuteCtrl,
      _chNoteCtrl,
      _foulMinuteCtrl,
      _fouledPlayerCtrl,
      _foulingPlayerCtrl,
      _foulNoteCtrl,
      _penTakerCtrl,
      _penMinuteCtrl,
      _penNoteCtrl,
    ]) {
      controller.clear();
    }
  }

  String get _matchTitle {
    final team = _teamName.trim().isEmpty ? 'الفريق' : _teamName.trim();
    final opponent =
        _opponentName.trim().isEmpty ? 'المنافس' : _opponentName.trim();
    return '$team × $opponent • $_date';
  }

  Future<void> _saveCurrentMatch({bool silent = false}) async {
    final repository = widget.matchRepository;
    if (repository == null) {
      if (!silent) await _showBackendSetupDialog();
      return;
    }
    if (_isSavingMatch) {
      _saveAgain = true;
      final activeSave = _saveCompleter;
      if (activeSave != null) await activeSave.future;
      return;
    }

    _saveDebounce?.cancel();
    final saveCompleter = Completer<void>();
    _saveCompleter = saveCompleter;
    setState(() {
      _isSavingMatch = true;
      _saveError = null;
    });
    try {
      await repository.saveMatch(
        id: _matchId,
        title: _matchTitle,
        data: _buildMatchData(),
      );
      if (!mounted) return;
      if (!silent) _toast('تم حفظ المباراة على السحابة');
    } on PostgrestException catch (error) {
      _showPersistenceError('تعذر حفظ المباراة: ${error.message}');
    } on ClientException catch (error) {
      _showPersistenceError('تعذر الاتصال بالخادم: ${error.message}');
    } on TimeoutException catch (error) {
      _showPersistenceError('انتهت مهلة الاتصال بالخادم: $error');
    } finally {
      if (mounted) {
        setState(() => _isSavingMatch = false);
      }
      saveCompleter.complete();
      if (identical(_saveCompleter, saveCompleter)) _saveCompleter = null;
      if (_saveAgain) {
        _saveAgain = false;
        _scheduleAutoSave();
      }
    }
  }

  void _showPersistenceError(String message) {
    if (!mounted) return;
    setState(() => _saveError = message);
    _toast(message);
  }

  Future<void> _showBackendSetupDialog() {
    return showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('التخزين السحابي غير مُعد'),
            content: const Text(
              'أضف SUPABASE_URL وSUPABASE_PUBLISHABLE_KEY لإعدادات البناء، ثم أنشئ '
              'جدول المباريات باستخدام ملف migration في مجلد supabase. '
              'إعداد الوصول العام يعني أن أي شخص يستطيع مشاهدة المباريات '
              'وتعديلها؛ لا تحفظ بيانات سرية هنا.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('حسنًا'),
              ),
            ],
          ),
    );
  }

  Future<void> _openSavedMatches() async {
    final repository = widget.matchRepository;
    if (repository == null) {
      await _showBackendSetupDialog();
      return;
    }
    if (_hasMatchData) await _saveCurrentMatch(silent: true);

    late final List<SavedMatchSummary> matches;
    try {
      matches = await repository.listMatches();
    } on PostgrestException catch (error) {
      _showPersistenceError('تعذر تحميل قائمة المباريات: ${error.message}');
      return;
    } on ClientException catch (error) {
      _showPersistenceError('تعذر الاتصال بالخادم: ${error.message}');
      return;
    } on TimeoutException catch (error) {
      _showPersistenceError('انتهت مهلة الاتصال بالخادم: $error');
      return;
    } on FormatException catch (error) {
      _showPersistenceError(
        'بيانات قائمة المباريات غير صالحة: ${error.message}',
      );
      return;
    }
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('المباريات المحفوظة'),
            content: SizedBox(
              width: 520,
              height: 420,
              child: Column(
                children: [
                  const Text(
                    'المباريات محفوظة بشكل عام؛ أي شخص لديه رابط التطبيق '
                    'يمكنه رؤيتها وتعديلها.',
                    style: TextStyle(color: kMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child:
                        matches.isEmpty
                            ? const Center(
                              child: Text('لا توجد مباريات محفوظة بعد.'),
                            )
                            : ListView.separated(
                              itemCount: matches.length,
                              separatorBuilder:
                                  (_, _) => const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final match = matches[index];
                                return ListTile(
                                  title: Text(match.title),
                                  subtitle: Text(
                                    'آخر تحديث: ${match.updatedAt.toLocal()}',
                                  ),
                                  onTap: () {
                                    Navigator.pop(dialogContext);
                                    _loadSavedMatch(match);
                                  },
                                );
                              },
                            ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _startNewMatch();
                },
                icon: const Icon(Icons.add),
                label: const Text('مباراة جديدة'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إغلاق'),
              ),
            ],
          ),
    );
  }

  Future<void> _loadSavedMatch(SavedMatchSummary match) async {
    final repository = widget.matchRepository;
    if (repository == null) return;
    if (_hasMatchData) await _saveCurrentMatch(silent: true);
    try {
      final data = await repository.loadMatch(match.id);
      if (!mounted) return;
      _restoreMatchData(data, match.id);
      _hasMatchData = true;
      _toast('تم تحميل ${match.title}');
    } on PostgrestException catch (error) {
      _showPersistenceError('تعذر تحميل المباراة: ${error.message}');
    } on ClientException catch (error) {
      _showPersistenceError('تعذر الاتصال بالخادم: ${error.message}');
    } on TimeoutException catch (error) {
      _showPersistenceError('انتهت مهلة الاتصال بالخادم: $error');
    } on FormatException catch (error) {
      _showPersistenceError('بيانات المباراة غير صالحة: ${error.message}');
    }
  }

  Future<void> _startNewMatch() async {
    if (_hasMatchData) await _saveCurrentMatch(silent: true);
    _timer?.cancel();
    _saveDebounce?.cancel();
    setState(() {
      _matchId = _uid();
      _seconds = 0;
      _running = false;
      _half = '1H';
      _teamName = 'الفريق';
      _opponentName = 'المنافس';
      _comp = '';
      _venue = '';
      _date = '2026-12-23';
      _weather = '';
      _teamAFormation = '4-3-3';
      _teamBFormation = '4-3-3';
      _pitchTeam = 'A';
      _pitchMode = 'after';
      _shapeInPoss = '';
      _shapeOutPoss = '';
      _shapeAfterSubs = '';
      _proStrengths = '';
      _proWeaknesses = '';
      _teamALineup = _buildLineup(_teamAFormation);
      _teamBLineup = _buildLineup(_teamBFormation);
      _teamAAfterLineup = null;
      _teamBAfterLineup = null;
      _teamABench.clear();
      _teamBBench.clear();
      _events.clear();
      _goals.clear();
      _subs.clear();
      _penalties.clear();
      _fouls.clear();
      _setPieces.clear();
      _chances.clear();
      _dangerousExtra.clear();
      _spType = 'ركنية يمين';
      _spDelivery = 'داخلية (In-swing)';
      _spZone = 'العمق / 6 ياردة';
      _spMarking = 'مختلط (Mixed)';
      _spOutcome = 'تشتيت دفاعي';
      _spThreat = false;
      _shotPos = const Offset(0.50, 0.28);
      _chType = 'لعب مفتوح';
      _chBody = 'قدم يمنى';
      _chQuality = 'متوسطة';
      _chOutcome = 'على المرمى (تصدي)';
      _chShooter = 'غير محدد';
      _chAssist = 'بدون صانع';
      _chLane = 'C';
      _chFinish = 'IN';
      _chZone = 'داخل منطقة الجزاء';
      _chTacticalStarts.clear();
      _foulForUs = true;
      _foulType = 'عرقلة';
      _foulCard = 'بدون بطاقة';
      _foulLocation = 'الثلث الأوسط';
      _penForUs = true;
      _penAutoGoal = true;
      _penOutcome = 'سُجّلت';
      _penDirection = 'يمين';
      _offBuildUp = 0;
      _offHighPress = 0;
      _offFastBreak = 0;
      _defRecovery = 0;
      _defExposed = 0;
      _saveError = null;
    });
    _hasMatchData = false;
    _clearFormControllers();
    _tabCtrl.animateTo(0);
  }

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
      if (!starter.subbed) {
        return _copyPlayerAtPosition(starter, starter.x, starter.y);
      }
      if (substitute != null) {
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
      }

      final incomingNum = starter.subInNum;
      if (incomingNum == null) {
        return _copyPlayerAtPosition(starter, starter.x, starter.y);
      }
      return PitchPlayer(
        id: starter.subInId ?? '${starter.id}-sub-${starter.subMin ?? 'new'}',
        num: incomingNum,
        pos: starter.pos,
        name: starter.subInName ?? '#$incomingNum',
        x: starter.x,
        y: starter.y,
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
          if (mounted) {
            setState(() => _seconds++);
            if (_seconds % 15 == 0) _scheduleAutoSave();
          }
        });
      }
    });
    _hasMatchData = true;
    _scheduleAutoSave();
  }

  void _cycleHalf() {
    const order = ['1H', 'HT', '2H', 'ET', 'FT'];
    final next = order[(order.indexOf(_half) + 1) % order.length];
    setState(() => _half = next);
    _hasMatchData = true;
    _scheduleAutoSave();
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
    _hasMatchData = true;
    _scheduleAutoSave();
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
            tooltip:
                _saveError ??
                (widget.matchRepository == null
                    ? 'إعداد التخزين السحابي'
                    : 'المباريات المحفوظة'),
            onPressed: _openSavedMatches,
            icon: Icon(
              widget.matchRepository == null
                  ? Icons.cloud_off_outlined
                  : Icons.folder_open_outlined,
              color: widget.matchRepository == null ? kMuted : kBlue,
            ),
          ),
          IconButton(
            tooltip: _isSavingMatch ? 'جارٍ حفظ المباراة' : 'حفظ المباراة',
            onPressed: _isSavingMatch ? null : _saveCurrentMatch,
            icon: Icon(
              _isSavingMatch ? Icons.cloud_sync_outlined : Icons.save_outlined,
              color: kGold,
            ),
          ),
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
            const Tab(text: 'الملعب'),
            Tab(text: 'الكرات الثابتة (${_setPieces.length})'),
            Tab(text: 'الفرص (${_chances.length})'),
            Tab(text: 'الخطورة والأهداف'),
            const Tab(text: 'التقرير الجاهز'),
            Tab(text: 'الأهداف (${_goals.length})'),
            Tab(text: 'ضربات الجزاء (${_penalties.length})'),
            const Tab(text: 'التحولات'),
            Tab(text: 'الأخطاء (${_fouls.length})'),
            const Tab(text: 'تقييم اللاعبات'),
            Tab(text: 'التبديلات (${_subs.length})'),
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
          _ReportTabSection(this)._buildDangerAndGoalsTab(),
          _ReportTabSection(this)._buildReportTab(),
          _MatchDetailsTabSection(this)._buildGoalsTab(),
          _MatchDetailsTabSection(this)._buildPenaltiesTab(),
          _MatchDetailsTabSection(this)._buildTransitionsTab(),
          _FoulsTabSection(this)._buildFoulsTab(),
          _PlayerAssessmentsTabSection(this)._buildPlayerAssessmentsTab(),
          _SubstitutionsTabSection(this)._buildSubstitutionsTab(),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
}
