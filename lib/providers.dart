import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common/theme/app_theme.dart';
import 'features/timer/data/database.dart';
import 'features/timer/data/session_dao.dart';
import 'features/timer/repository/session_repository.dart';
import 'features/timer/viewmodels/timer_viewmodel.dart';
import 'features/timer/models/session.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

final sessionDaoProvider = Provider<SessionDao>((ref) {
  final db = ref.read(databaseProvider);
  return SessionDao(db);
});

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final dao = ref.read(sessionDaoProvider);
  return SqfliteSessionRepository(dao);
});

final timerViewModelProvider = StateNotifierProvider<TimerViewModel, TimerState>((ref) {
  final repo = ref.read(sessionRepositoryProvider);
  return TimerViewModel(ref, repo);
});

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

final themeColorProvider = StateProvider<AppColorTheme>((ref) => AppColorTheme.purple);

final sessionsProvider = FutureProvider<List<Session>>((ref) async {
  final repo = ref.read(sessionRepositoryProvider);
  return repo.fetchAllSessions();
});
