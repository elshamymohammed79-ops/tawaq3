import '../../domain/entities/team.dart';

class TeamModel extends Team {
  const TeamModel({
    required super.id,
    required super.name,
    required super.shortName,
  });

  factory TeamModel.fromJson(Map<String, Object?> json) {
    return TeamModel(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      shortName: _string(json, 'short_name'),
    );
  }

  static String _string(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Expected non-empty "$key" in team response.');
    }
    return value;
  }
}
