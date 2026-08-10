class CommunityPost {
  final String postId;
  final String authorId;
  final String title;
  final String content;
  final List<String> imageUrls;
  final int rewardPoints;
  final bool isResolved;
  final DateTime createdAt;
  final int answerCount; // 홈 화면 요약 표시용 (view/join 결과)

  CommunityPost({
    required this.postId,
    required this.authorId,
    required this.title,
    required this.content,
    required this.imageUrls,
    required this.rewardPoints,
    required this.isResolved,
    required this.createdAt,
    this.answerCount = 0,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) => CommunityPost(
        postId: json['post_id'] as String,
        authorId: json['author_id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        imageUrls: List<String>.from(json['image_urls'] ?? []),
        rewardPoints: json['reward_points'] as int? ?? 0,
        isResolved: json['is_resolved'] as bool? ?? false,
        createdAt: DateTime.parse(json['created_at'] as String),
        answerCount: json['answer_count'] as int? ?? 0,
      );
}
