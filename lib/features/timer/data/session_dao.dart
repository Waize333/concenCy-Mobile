import 'database.dart';

class SessionDao {
  SessionDao(this.db);

  final AppDatabase db;

  Future<int> insertSession({
    required String type,
    required int durationMinutes,
    required int timestamp,
  }) async {
    final database = await db.database;
    return await database.insert('sessions', {
      'type': type,
      'duration': durationMinutes,
      'timestamp': timestamp,
    });
  }

  Future<List<Map<String, dynamic>>> getAllSessions() async {
    final database = await db.database;
    return await database.query('sessions', orderBy: 'timestamp DESC');
  }

  Future<List<Map<String, dynamic>>> getSessionsBetween(int start, int end) async {
    final database = await db.database;
    return await database.query(
      'sessions',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [start, end],
      orderBy: 'timestamp DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSessionsForDay(int dayStart, int dayEnd) async {
    final database = await db.database;
    return await database.query(
      'sessions',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [dayStart, dayEnd],
      orderBy: 'timestamp DESC',
    );
  }
}
