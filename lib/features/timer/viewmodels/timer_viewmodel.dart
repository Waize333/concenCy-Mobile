import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/session.dart';
import '../repository/session_repository.dart';
import '../../../providers.dart';

enum TimerMode { work, breakTime }

class TimerState {
  TimerState({
    required this.mode,
    required this.remaining,
    required this.isRunning,
    required this.presetMinutes,
    required this.isMusicEnabled,
    required this.workDurationPreference,
    required this.breakDurationPreference,
    required this.autoStartEnabled,
  });

  factory TimerState.initial() => TimerState(
        mode: TimerMode.work,
        remaining: const Duration(minutes: 25),
        isRunning: false,
        presetMinutes: 25,
        isMusicEnabled: true,
        workDurationPreference: 25,
        breakDurationPreference: 5,
        autoStartEnabled: true,
      );

  final TimerMode mode;
  final Duration remaining;
  final bool isRunning;
  final int presetMinutes;
  final bool isMusicEnabled;
  final int workDurationPreference;
  final int breakDurationPreference;
  final bool autoStartEnabled;

  TimerState copyWith({
    TimerMode? mode,
    Duration? remaining,
    bool? isRunning,
    int? presetMinutes,
    bool? isMusicEnabled,
    int? workDurationPreference,
    int? breakDurationPreference,
    bool? autoStartEnabled,
  }) {
    return TimerState(
      mode: mode ?? this.mode,
      remaining: remaining ?? this.remaining,
      isRunning: isRunning ?? this.isRunning,
      presetMinutes: presetMinutes ?? this.presetMinutes,
      isMusicEnabled: isMusicEnabled ?? this.isMusicEnabled,
      workDurationPreference: workDurationPreference ?? this.workDurationPreference,
      breakDurationPreference: breakDurationPreference ?? this.breakDurationPreference,
      autoStartEnabled: autoStartEnabled ?? this.autoStartEnabled,
    );
  }
}

class TimerViewModel extends StateNotifier<TimerState> {
  TimerViewModel(this.ref, this.repository) : super(TimerState.initial());

  final Ref ref;
  final SessionRepository repository;
  Timer? _timer;
  DateTime? _endTime;
  final AudioPlayer _notificationPlayer = AudioPlayer();
  Timer? _notificationStopTimer;

  void start({int? minutes}) {
    final newDuration = Duration(minutes: minutes ?? state.presetMinutes);
    _endTime = DateTime.now().add(newDuration);
    state = state.copyWith(
      remaining: newDuration,
      isRunning: true,
      presetMinutes: minutes ?? state.presetMinutes,
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause() {
    _timer?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    if (_endTime == null) return;
    final remaining = _endTime!.difference(DateTime.now());
    state = state.copyWith(remaining: remaining, isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void reset() {
    _timer?.cancel();
    // Reset to current mode's preference
    final duration = state.mode == TimerMode.work 
        ? state.workDurationPreference 
        : state.breakDurationPreference;
        
    state = state.copyWith(
      remaining: Duration(minutes: duration),
      isRunning: false,
      presetMinutes: duration,
    );
  }

  void setDuration(int minutes) {
    if (state.isRunning) return;
    
    if (state.mode == TimerMode.work) {
      state = state.copyWith(
        remaining: Duration(minutes: minutes),
        presetMinutes: minutes,
        workDurationPreference: minutes,
      );
    } else {
      state = state.copyWith(
        remaining: Duration(minutes: minutes),
        presetMinutes: minutes,
        breakDurationPreference: minutes,
      );
    }
  }

  void switchMode() {
    _timer?.cancel();
    final nextMode = state.mode == TimerMode.work ? TimerMode.breakTime : TimerMode.work;
    final nextDuration = nextMode == TimerMode.work 
        ? state.workDurationPreference 
        : state.breakDurationPreference;
        
    state = state.copyWith(
      mode: nextMode,
      remaining: Duration(minutes: nextDuration),
      isRunning: false,
      presetMinutes: nextDuration,
    );
  }

  void toggleMusic(bool enabled) {
    state = state.copyWith(isMusicEnabled: enabled);
    if (!enabled) {
      _notificationStopTimer?.cancel();
      _notificationPlayer.stop();
    }
  }

  void toggleAutoStart(bool enabled) {
    state = state.copyWith(autoStartEnabled: enabled);
  }

  Future<void> _tick() async {
    if (_endTime == null) return;
    final remaining = _endTime!.difference(DateTime.now());
    if (remaining.isNegative || remaining == Duration.zero) {
      await _completeSession();
    } else {
      state = state.copyWith(remaining: remaining);
    }
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    
    // Play notification sound
    if (state.isMusicEnabled) {
      await _playNotification(state.mode);
    }

    final duration = state.presetMinutes;
    final session = Session(
      id: 0,
      type: state.mode == TimerMode.work ? SessionType.work : SessionType.breakTime,
      durationMinutes: duration,
      timestamp: DateTime.now(),
    );
    await repository.addSession(session);
    ref.invalidate(sessionsProvider);

    final nextMode = state.mode == TimerMode.work ? TimerMode.breakTime : TimerMode.work;
    final nextDuration = nextMode == TimerMode.work 
        ? state.workDurationPreference 
        : state.breakDurationPreference;
        
    state = state.copyWith(
      mode: nextMode,
      remaining: Duration(minutes: nextDuration),
      isRunning: false,
      presetMinutes: nextDuration,
    );

    if (state.autoStartEnabled) {
      start(minutes: nextDuration);
    }
  }

  Future<void> _playNotification(TimerMode mode) async {
    final asset = mode == TimerMode.work ? 'music/work_end.mp3' : 'music/break_end.mp3';
    _notificationStopTimer?.cancel();
    await _attemptPlay(_notificationPlayer, loop: true, volume: 1.0, assetPath: asset);
    _notificationStopTimer = Timer(const Duration(seconds: 10), () {
      _notificationPlayer.stop();
    });
  }

  Future<void> _attemptPlay(
    AudioPlayer player, {
    required bool loop,
    double volume = 1.0,
    required String assetPath,
  }) async {
    try {
      player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
      await player.play(AssetSource(assetPath), volume: volume);
    } catch (error, stack) {
      debugPrint('Unexpected audio error: $error\n$stack');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _notificationPlayer.dispose();
    _notificationStopTimer?.cancel();
    super.dispose();
  }
}
