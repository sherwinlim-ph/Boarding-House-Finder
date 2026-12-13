/// Student user profile stored in Cloud Firestore (`students/{uid}`).
class StudentProfile {
  const StudentProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    this.schoolName = '',
    this.preferredCity = '',
    this.photoUrl = '',
    this.notificationsEnabled = true,
    this.priceAlertsEnabled = true,
    this.createdAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String schoolName;
  final String preferredCity;
  final String photoUrl;
  final bool notificationsEnabled;
  final bool priceAlertsEnabled;
  final DateTime? createdAt;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'S';
    }
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  StudentProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? schoolName,
    String? preferredCity,
    String? photoUrl,
    bool? notificationsEnabled,
    bool? priceAlertsEnabled,
    DateTime? createdAt,
  }) {
    return StudentProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      schoolName: schoolName ?? this.schoolName,
      preferredCity: preferredCity ?? this.preferredCity,
      photoUrl: photoUrl ?? this.photoUrl,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      priceAlertsEnabled: priceAlertsEnabled ?? this.priceAlertsEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory StudentProfile.fromMap(Map<String, dynamic> map, {String? uid}) {
    DateTime? parsedCreated;
    final rawCreated = map['createdAt'];
    if (rawCreated is String) {
      parsedCreated = DateTime.tryParse(rawCreated);
    }
    return StudentProfile(
      uid: uid ?? (map['uid'] as String? ?? ''),
      fullName: (map['fullName'] as String?) ?? 'Student',
      email: (map['email'] as String?) ?? '',
      schoolName: (map['schoolName'] as String?) ?? '',
      preferredCity: (map['preferredCity'] as String?) ?? '',
      photoUrl: (map['photoUrl'] as String?) ?? '',
      notificationsEnabled: (map['notificationsEnabled'] as bool?) ?? true,
      priceAlertsEnabled: (map['priceAlertsEnabled'] as bool?) ?? true,
      createdAt: parsedCreated,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'fullName': fullName,
    'email': email,
    'schoolName': schoolName,
    'preferredCity': preferredCity,
    'photoUrl': photoUrl,
    'notificationsEnabled': notificationsEnabled,
    'priceAlertsEnabled': priceAlertsEnabled,
    'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
  };
}
