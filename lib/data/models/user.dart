class UserStats {
  const UserStats({
    this.ratingAvg,
    this.reviewCount = 0,
    this.completedCount = 0,
    this.postedCount = 0,
  });

  final double? ratingAvg;
  final int reviewCount;
  final int completedCount;
  final int postedCount;

  factory UserStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserStats();
    return UserStats(
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
      completedCount: json['completedCount'] as int? ?? 0,
      postedCount: json['postedCount'] as int? ?? 0,
    );
  }
}

/// 공개 프로필 (목록/상세에 노출되는 유저)
class UserSummary {
  const UserSummary({
    required this.id,
    required this.nickname,
    this.profileImage,
    this.role,
    this.bio,
    this.skills = const [],
    this.joinedAt,
    this.ratingAvg,
    this.reviewCount,
  });

  final String id;
  final String nickname;
  final String? profileImage;
  final String? role;
  final String? bio;
  final List<String> skills;
  final DateTime? joinedAt;
  final double? ratingAvg;
  final int? reviewCount;

  bool get isFreelancer => role == 'freelancer';
  String get roleLabel => isFreelancer ? '프리랜서' : '의뢰인';

  factory UserSummary.fromJson(Map<String, dynamic> json) => UserSummary(
        id: json['id'] as String,
        nickname: json['nickname'] as String? ?? '알 수 없음',
        profileImage: json['profileImage'] as String?,
        role: json['role'] as String?,
        bio: json['bio'] as String?,
        skills: (json['skills'] as List?)?.cast<String>() ?? const [],
        joinedAt: json['joinedAt'] == null ? null : DateTime.parse(json['joinedAt'] as String).toLocal(),
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
        reviewCount: json['reviewCount'] as int?,
      );
}

/// 로그인한 내 정보
class Me extends UserSummary {
  const Me({
    required super.id,
    required super.nickname,
    super.profileImage,
    super.role,
    super.bio,
    super.skills,
    super.joinedAt,
    required this.email,
    required this.provider,
    required this.stats,
  });

  final String email;
  final String provider;
  final UserStats stats;

  factory Me.fromJson(Map<String, dynamic> json) {
    final base = UserSummary.fromJson(json);
    return Me(
      id: base.id,
      nickname: base.nickname,
      profileImage: base.profileImage,
      role: base.role,
      bio: base.bio,
      skills: base.skills,
      joinedAt: base.joinedAt,
      email: json['email'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>?),
    );
  }
}

class Review {
  const Review({
    required this.id,
    required this.rating,
    required this.content,
    required this.createdAt,
    required this.author,
    this.projectTitle,
  });

  final String id;
  final int rating;
  final String content;
  final DateTime createdAt;
  final UserSummary author;
  final String? projectTitle;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        rating: json['rating'] as int,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        author: UserSummary.fromJson(json['author'] as Map<String, dynamic>),
        projectTitle: (json['project'] as Map<String, dynamic>?)?['title'] as String?,
      );
}

class UserProfile {
  const UserProfile({required this.user, required this.stats, required this.reviews});

  final UserSummary user;
  final UserStats stats;
  final List<Review> reviews;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        user: UserSummary.fromJson(json),
        stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>?),
        reviews: (json['reviews'] as List? ?? [])
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
