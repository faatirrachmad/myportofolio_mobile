import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio experience as returned by the Django REST Framework API.
///
/// Field names follow the Django `Experience` model and are converted to
/// snake_case automatically (`startedAt` <-> `started_at`).
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.id,
    this.category = defaultCategory,
    this.thumbnail,
    this.startedAt,
    this.endedAt,
  });

  static const String defaultCategory = 'full-time';

  /// Category values accepted by Django (`Experience.EXPERIENCE_CHOICES`)
  /// mapped to their display labels.
  static const Map<String, String> categoryLabels = {
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  /// UUID assigned by the server, never sent when creating an entry.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  @JsonKey(defaultValue: defaultCategory)
  final String category;
  final String? thumbnail;

  /// Filled by Django (`auto_now_add`), so it is read-only for the client.
  @JsonKey(includeToJson: false)
  final DateTime? startedAt;
  final DateTime? endedAt;

  bool get isOngoing => endedAt == null;

  String get categoryLabel => categoryLabels[category] ?? category;

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
