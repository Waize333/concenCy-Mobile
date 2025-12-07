import 'package:collection/collection.dart';

import '../data/database.dart';
import '../data/session_dao.dart';
import '../models/session.dart';

abstract class SessionRepository {
  Future<void> addSession(Session session);

  Future<List<Session>> fetchAllSessions();

  Future<List<Session>> fetchSessionsBetween(DateTime start, DateTime end);

  Future<List<Session>> fetchSessionsForDay(DateTime day);

  Future<int> getAggregatedTotals(DateTime start, DateTime end);
}

class SqfliteSessionRepository implements SessionRepository {
  SqfliteSessionRepository(this.dao);

  final SessionDao dao;

  @override
  Future<void> addSession(Session session) async {
    await dao.insertSession(
      type: session.type.name,
      durationMinutes: session.durationMinutes,
      timestamp: session.timestamp.millisecondsSinceEpoch,
    );
  }

  @override
  Future<List<Session>> fetchAllSessions() async {
    final rows = await dao.getAllSessions();
    return rows.map(_mapRow).toList();
  }

  @override
  Future<List<Session>> fetchSessionsBetween(DateTime start, DateTime end) async {
    final rows = await dao.getSessionsBetween(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);
    return rows.map(_mapRow).toList();
  }

  @override
  Future<List<Session>> fetchSessionsForDay(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1)).subtract(const Duration(milliseconds: 1));
    final rows = await dao.getSessionsForDay(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);
    return rows.map(_mapRow).toList();
  }

  @override
  Future<int> getAggregatedTotals(DateTime start, DateTime end) async {
    final rows = await dao.getSessionsBetween(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);
    return rows.fold<int>(
      0,
      (sum, row) => sum + (row['duration'] as int),
    );
  }

  Session _mapRow(Map<String, dynamic> row) {
    final type = SessionType.values.firstWhereOrNull((e) => e.name == row['type']) ?? SessionType.work;
    return Session(
      id: row['id'] as int,
      type: type,
      durationMinutes: row['duration'] as int,
      timestamp: DateTime.fromMillisecondsSinceEpoch(row['timestamp'] as int),
    );
  }
}
