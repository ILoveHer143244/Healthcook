/// The user's health choices, in the same words as the app's options
/// ("Diabetes", "Shellfish", "Low Sodium"). The backend turns them into codes for the rules.
class HealthProfile {
  final List<String> conditions;
  final List<String> allergies;
  final List<String> preferences;

  const HealthProfile({this.conditions = const [], this.allergies = const [], this.preferences = const []});

  factory HealthProfile.fromJson(Map<String, dynamic> j) => HealthProfile(
        conditions: _strings(j['conditions']),
        allergies: _strings(j['allergies']),
        preferences: _strings(j['preferences']),
      );

  bool get isEmpty => conditions.isEmpty && allergies.isEmpty && preferences.isEmpty;
}

/// GET /api/profile
class UserProfile {
  final int id;
  final String fullName;
  final String email;
  final String role; // user | admin | super_admin | reviewer
  final int? birthYear;
  final String? sex;
  final bool healthConsent;
  final HealthProfile health;

  /// Profile photo: null = none; goes up on every new photo (GET /api/profile/photo).
  final int? photoVersion;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.role = 'user',
    this.birthYear,
    this.sex,
    this.healthConsent = false,
    this.health = const HealthProfile(),
    this.photoVersion,
  });

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as int,
        fullName: j['fullName'] as String? ?? '',
        email: j['email'] as String? ?? '',
        role: j['role'] as String? ?? 'user',
        birthYear: (j['birthYear'] as num?)?.toInt(),
        sex: j['sex'] as String?,
        healthConsent: j['healthConsent'] as bool? ?? false,
        health: j['health'] is Map ? HealthProfile.fromJson((j['health'] as Map).cast<String, dynamic>()) : const HealthProfile(),
        photoVersion: (j['photoVersion'] as num?)?.toInt(),
      );

  UserProfile copyWith({String? fullName, String? email, int? birthYear, String? sex, bool? healthConsent, HealthProfile? health}) =>
      UserProfile(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        role: role,
        birthYear: birthYear ?? this.birthYear,
        sex: sex ?? this.sex,
        healthConsent: healthConsent ?? this.healthConsent,
        health: health ?? this.health,
        photoVersion: photoVersion,
      );

  /// The same profile with a new photo version (null = the photo was removed).
  UserProfile withPhotoVersion(int? version) => UserProfile(
        id: id,
        fullName: fullName,
        email: email,
        role: role,
        birthYear: birthYear,
        sex: sex,
        healthConsent: healthConsent,
        health: health,
        photoVersion: version,
      );

  /// "Cris Banquil" -> first "Cris", last "Banquil" (the Profile screen has two fields).
  String get firstName => fullName.contains(' ') ? fullName.substring(0, fullName.lastIndexOf(' ')) : fullName;
  String get lastName => fullName.contains(' ') ? fullName.substring(fullName.lastIndexOf(' ') + 1) : '';

  int? get age => birthYear == null ? null : DateTime.now().year - birthYear!;
}

List<String> _strings(Object? list) => [for (final s in (list as List? ?? const [])) s.toString()];
