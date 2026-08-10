class AppUser {
  final String id;
  final String role; // customer / tech / admin
  final String nickname;
  final int points;
  final double? lat;
  final double? lng;
  final bool appNotiEnabled;
  final String? agreedTermsVersion;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.role,
    required this.nickname,
    required this.points,
    this.lat,
    this.lng,
    required this.appNotiEnabled,
    this.agreedTermsVersion,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      role: json['role'] as String? ?? 'customer',
      nickname: json['nickname'] as String? ?? '익명',
      points: json['points'] as int? ?? 0,
      appNotiEnabled: json['app_noti_enabled'] as bool? ?? false,
      agreedTermsVersion: json['agreed_terms_version'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'nickname': nickname,
        'points': points,
        'app_noti_enabled': appNotiEnabled,
        'agreed_terms_version': agreedTermsVersion,
      };
}
