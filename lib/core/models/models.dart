import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

// ─────────────────────────────────────────
// USER
// ─────────────────────────────────────────
@JsonSerializable()
class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}

// ─────────────────────────────────────────
// PARTICIPANT
// ─────────────────────────────────────────
@JsonSerializable()
class Participant {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final DateTime? joinedAt;

  const Participant({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.joinedAt,
  });

  String get fullName => '$firstName $lastName';

  factory Participant.fromJson(Map<String, dynamic> json) =>
      _$ParticipantFromJson(json);
  Map<String, dynamic> toJson() => _$ParticipantToJson(this);
}

// ─────────────────────────────────────────
// EVENT
// ─────────────────────────────────────────
@JsonSerializable()
class Event {
  final String id;
  final String title;
  final String description;
  final DateTime? date;
  final User creator;
  final List<Participant> participants;
  final int participantsCount;
  final bool isParticipating;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    this.date,
    required this.creator,
    required this.participants,
    required this.participantsCount,
    required this.isParticipating,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);
  Map<String, dynamic> toJson() => _$EventToJson(this);
}

// ─────────────────────────────────────────
// AUTH RESPONSE
// ─────────────────────────────────────────
@JsonSerializable()
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User user;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}