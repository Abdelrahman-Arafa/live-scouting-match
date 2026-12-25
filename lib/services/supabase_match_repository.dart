import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class MatchRepository {
  Future<List<SavedMatchSummary>> listMatches();
  Future<Map<String, dynamic>> loadMatch(String id);
  Future<void> saveMatch({
    required String id,
    required String title,
    required Map<String, dynamic> data,
  });
}

class SupabaseMatchRepository implements MatchRepository {
  final SupabaseClient _client;

  const SupabaseMatchRepository(this._client);

  @override
  Future<List<SavedMatchSummary>> listMatches() async {
    final rows = await _client
        .from('scouting_matches')
        .select('id,title,updated_at')
        .order('updated_at', ascending: false);

    return rows
        .map(
          (row) => SavedMatchSummary(
            id: row['id'] as String,
            title: row['title'] as String,
            updatedAt: DateTime.parse(row['updated_at'] as String),
          ),
        )
        .toList();
  }

  @override
  Future<Map<String, dynamic>> loadMatch(String id) async {
    final row =
        await _client
            .from('scouting_matches')
            .select('data')
            .eq('id', id)
            .maybeSingle();

    if (row == null) {
      throw const FormatException('المباراة المحفوظة غير موجودة.');
    }

    final data = row['data'];
    if (data is! Map) {
      throw const FormatException('بيانات المباراة المحفوظة غير صالحة.');
    }
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<void> saveMatch({
    required String id,
    required String title,
    required Map<String, dynamic> data,
  }) async {
    await _client.from('scouting_matches').upsert({
      'id': id,
      'title': title,
      'data': data,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

}

class SavedMatchSummary {
  final String id;
  final String title;
  final DateTime updatedAt;

  const SavedMatchSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
  });
}
