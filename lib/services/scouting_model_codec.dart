import '../models/scouting_models.dart';

Map<String, dynamic> _map(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const FormatException('بيانات اللاعب أو الحدث غير صالحة.');
}

String _string(Map<String, dynamic> data, String key, [String fallback = '']) {
  final value = data[key];
  return value is String ? value : fallback;
}

String? _nullableString(Map<String, dynamic> data, String key) {
  final value = data[key];
  return value is String ? value : null;
}

int _int(Map<String, dynamic> data, String key, [int fallback = 0]) {
  final value = data[key];
  return value is num ? value.toInt() : fallback;
}

double _double(Map<String, dynamic> data, String key, [double fallback = 0]) {
  final value = data[key];
  return value is num ? value.toDouble() : fallback;
}

bool _bool(Map<String, dynamic> data, String key, [bool fallback = false]) {
  final value = data[key];
  return value is bool ? value : fallback;
}

List<String> _strings(Object? value) {
  if (value is! List) return [];
  return value.whereType<String>().toList();
}

Map<String, dynamic> pitchPlayerToJson(PitchPlayer player) => {
  'id': player.id,
  'num': player.num,
  'pos': player.pos,
  'name': player.name,
  'x': player.x,
  'y': player.y,
  'dangerous': player.dangerous,
  'subbed': player.subbed,
  'reason': player.reason,
  'subMin': player.subMin,
  'subOutLabel': player.subOutLabel,
  'subInNum': player.subInNum,
  'subInName': player.subInName,
  'subInId': player.subInId,
  'rating': player.rating,
  'strengths': player.strengths,
  'weaknesses': player.weaknesses,
};

PitchPlayer pitchPlayerFromJson(Object? value) {
  final data = _map(value);
  return PitchPlayer(
    id: _string(data, 'id'),
    num: _string(data, 'num'),
    pos: _string(data, 'pos'),
    name: _string(data, 'name'),
    x: _double(data, 'x'),
    y: _double(data, 'y'),
    dangerous: _bool(data, 'dangerous'),
    subbed: _bool(data, 'subbed'),
    reason: _string(data, 'reason'),
    subMin: _nullableString(data, 'subMin'),
    subOutLabel: _nullableString(data, 'subOutLabel'),
    subInNum: _nullableString(data, 'subInNum'),
    subInName: _nullableString(data, 'subInName'),
    subInId: _nullableString(data, 'subInId'),
    rating: _int(data, 'rating', 2),
    strengths: _string(data, 'strengths'),
    weaknesses: _string(data, 'weaknesses'),
  );
}

Map<String, dynamic> benchPlayerToJson(BenchPlayer player) => {
  'id': player.id,
  'num': player.num,
  'pos': player.pos,
  'name': player.name,
  'entered': player.entered,
  'enteredMin': player.enteredMin,
  'rating': player.rating,
  'strengths': player.strengths,
  'weaknesses': player.weaknesses,
};

BenchPlayer benchPlayerFromJson(Object? value) {
  final data = _map(value);
  return BenchPlayer(
    id: _string(data, 'id'),
    num: _string(data, 'num'),
    pos: _string(data, 'pos'),
    name: _string(data, 'name'),
    entered: _bool(data, 'entered'),
    enteredMin: _string(data, 'enteredMin'),
    rating: _int(data, 'rating', 2),
    strengths: _string(data, 'strengths'),
    weaknesses: _string(data, 'weaknesses'),
  );
}

Map<String, dynamic> scoutEventToJson(ScoutEvent event) => {
  'id': event.id,
  'cat': event.cat,
  'label': event.label,
  'minute': event.minute,
  'player': event.player,
  'note': event.note,
  'fromTab': event.fromTab,
};

ScoutEvent scoutEventFromJson(Object? value) {
  final data = _map(value);
  return ScoutEvent(
    id: _string(data, 'id'),
    cat: _string(data, 'cat'),
    label: _string(data, 'label'),
    minute: _string(data, 'minute'),
    player: _string(data, 'player'),
    note: _string(data, 'note'),
    fromTab: _bool(data, 'fromTab'),
  );
}

Map<String, dynamic> goalRecordToJson(GoalRecord record) => {
  'id': record.id,
  'forUs': record.forUs,
  'minute': record.minute,
  'scorer': record.scorer,
  'type': record.type,
  'note': record.note,
};

GoalRecord goalRecordFromJson(Object? value) {
  final data = _map(value);
  return GoalRecord(
    id: _string(data, 'id'),
    forUs: _bool(data, 'forUs'),
    minute: _string(data, 'minute'),
    scorer: _string(data, 'scorer'),
    type: _string(data, 'type'),
    note: _string(data, 'note'),
  );
}

Map<String, dynamic> subRecordToJson(SubRecord record) => {
  'id': record.id,
  'minute': record.minute,
  'outPlayer': record.outPlayer,
  'inPlayer': record.inPlayer,
  'shift': record.shift,
  'team': record.team,
};

SubRecord subRecordFromJson(Object? value) {
  final data = _map(value);
  return SubRecord(
    id: _string(data, 'id'),
    minute: _string(data, 'minute'),
    outPlayer: _string(data, 'outPlayer'),
    inPlayer: _string(data, 'inPlayer'),
    shift: _string(data, 'shift'),
    team: _string(data, 'team', 'A'),
  );
}

Map<String, dynamic> penaltyRecordToJson(PenaltyRecord record) => {
  'id': record.id,
  'forUs': record.forUs,
  'minute': record.minute,
  'taker': record.taker,
  'outcome': record.outcome,
  'direction': record.direction,
  'note': record.note,
};

PenaltyRecord penaltyRecordFromJson(Object? value) {
  final data = _map(value);
  return PenaltyRecord(
    id: _string(data, 'id'),
    forUs: _bool(data, 'forUs'),
    minute: _string(data, 'minute'),
    taker: _string(data, 'taker'),
    outcome: _string(data, 'outcome'),
    direction: _string(data, 'direction'),
    note: _string(data, 'note'),
  );
}

Map<String, dynamic> foulRecordToJson(FoulRecord record) => {
  'id': record.id,
  'minute': record.minute,
  'forUs': record.forUs,
  'fouledPlayer': record.fouledPlayer,
  'foulingPlayer': record.foulingPlayer,
  'type': record.type,
  'card': record.card,
  'location': record.location,
  'note': record.note,
};

FoulRecord foulRecordFromJson(Object? value) {
  final data = _map(value);
  return FoulRecord(
    id: _string(data, 'id'),
    minute: _string(data, 'minute'),
    forUs: _bool(data, 'forUs'),
    fouledPlayer: _string(data, 'fouledPlayer'),
    foulingPlayer: _string(data, 'foulingPlayer'),
    type: _string(data, 'type'),
    card: _string(data, 'card'),
    location: _string(data, 'location'),
    note: _string(data, 'note'),
  );
}

Map<String, dynamic> setPieceRecordToJson(SetPieceRecord record) => {
  'id': record.id,
  'minute': record.minute,
  'type': record.type,
  'delivery': record.delivery,
  'zone': record.zone,
  'taker': record.taker,
  'marking': record.marking,
  'restDef': record.restDef,
  'outcome': record.outcome,
  'note': record.note,
  'threat': record.threat,
};

SetPieceRecord setPieceRecordFromJson(Object? value) {
  final data = _map(value);
  return SetPieceRecord(
    id: _string(data, 'id'),
    minute: _string(data, 'minute'),
    type: _string(data, 'type'),
    delivery: _string(data, 'delivery'),
    zone: _string(data, 'zone'),
    taker: _string(data, 'taker'),
    marking: _string(data, 'marking'),
    restDef: _string(data, 'restDef'),
    outcome: _string(data, 'outcome'),
    note: _string(data, 'note'),
    threat: _bool(data, 'threat'),
  );
}

Map<String, dynamic> chanceRecordToJson(ChanceRecord record) => {
  'id': record.id,
  'minute': record.minute,
  'shooter': record.shooter,
  'assist': record.assist,
  'type': record.type,
  'body': record.body,
  'quality': record.quality,
  'outcome': record.outcome,
  'note': record.note,
  'xg': record.xg,
  'x': record.x,
  'y': record.y,
  'lane': record.lane,
  'finish': record.finish,
  'zone': record.zone,
  'tacticalStarts': record.tacticalStarts,
};

ChanceRecord chanceRecordFromJson(Object? value) {
  final data = _map(value);
  return ChanceRecord(
    id: _string(data, 'id'),
    minute: _string(data, 'minute'),
    shooter: _string(data, 'shooter'),
    assist: _string(data, 'assist'),
    type: _string(data, 'type'),
    body: _string(data, 'body'),
    quality: _string(data, 'quality'),
    outcome: _string(data, 'outcome'),
    note: _string(data, 'note'),
    xg: _double(data, 'xg'),
    x: _double(data, 'x'),
    y: _double(data, 'y'),
    lane: _string(data, 'lane', 'C'),
    finish: _string(data, 'finish', 'IN'),
    zone: _string(data, 'zone', 'منطقة الجزاء'),
    tacticalStarts: _strings(data['tacticalStarts']),
  );
}

Map<String, dynamic> dangerousExtraToJson(DangerousExtra record) => {
  'id': record.id,
  'name': record.name,
  'pos': record.pos,
  'reason': record.reason,
};

DangerousExtra dangerousExtraFromJson(Object? value) {
  final data = _map(value);
  return DangerousExtra(
    id: _string(data, 'id'),
    name: _string(data, 'name'),
    pos: _string(data, 'pos'),
    reason: _string(data, 'reason'),
  );
}
