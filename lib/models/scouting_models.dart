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
  String? subInId;
  int rating;
  String strengths;
  String weaknesses;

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
    this.subInId,
    this.rating = 2,
    this.strengths = '',
    this.weaknesses = '',
  });
}

class BenchPlayer {
  String id;
  String num;
  String pos;
  String name;
  bool entered;
  String enteredMin;
  int rating;
  String strengths;
  String weaknesses;

  BenchPlayer({
    required this.id,
    required this.num,
    required this.pos,
    required this.name,
    this.entered = false,
    this.enteredMin = '',
    this.rating = 2,
    this.strengths = '',
    this.weaknesses = '',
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
  String team;

  SubRecord({
    required this.id,
    required this.minute,
    required this.outPlayer,
    required this.inPlayer,
    this.shift = '',
    this.team = 'A',
  });
}

class PenaltyRecord {
  String id;
  bool forUs;
  String minute;
  String taker;
  String outcome;
  String direction;
  String note;
  PenaltyRecord({
    required this.id,
    required this.forUs,
    required this.minute,
    required this.taker,
    required this.outcome,
    required this.direction,
    this.note = '',
  });
}

class FoulRecord {
  String id;
  String minute;
  bool forUs;
  String fouledPlayer;
  String foulingPlayer;
  String type;
  String card;
  String location;
  String note;

  FoulRecord({
    required this.id,
    required this.minute,
    required this.forUs,
    required this.fouledPlayer,
    required this.foulingPlayer,
    required this.type,
    required this.card,
    required this.location,
    this.note = '',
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
  String lane;
  String finish;
  String zone;
  List<String> tacticalStarts;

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
    this.lane = 'C',
    this.finish = 'IN',
    this.zone = 'منطقة الجزاء',
    this.tacticalStarts = const [],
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
