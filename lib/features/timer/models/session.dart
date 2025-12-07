import 'package:equatable/equatable.dart';

enum SessionType { work, breakTime }

class Session extends Equatable {
  const Session({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.timestamp,
  });

  final int id;
  final SessionType type;
  final int durationMinutes;
  final DateTime timestamp;

  Session copyWith({
    int? id,
    SessionType? type,
    int? durationMinutes,
    DateTime? timestamp,
  }) {
    return Session(
      id: id ?? this.id,
      type: type ?? this.type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as int,
      type: SessionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SessionType.work,
      ),
      durationMinutes: json['duration'] as int,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'duration': durationMinutes,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  @override
  List<Object?> get props => [id, type, durationMinutes, timestamp];
}

