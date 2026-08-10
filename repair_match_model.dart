enum MatchStatus { pending, matched, inProgress, completed, canceled }

MatchStatus matchStatusFromString(String v) {
  switch (v) {
    case 'matched':
      return MatchStatus.matched;
    case 'in_progress':
      return MatchStatus.inProgress;
    case 'completed':
      return MatchStatus.completed;
    case 'canceled':
      return MatchStatus.canceled;
    default:
      return MatchStatus.pending;
  }
}

class RepairMatch {
  final String matchId;
  final String customerId;
  final String? techId;
  final List<String> symptomTags;
  final int aiEstimatedPrice;
  final int? finalPrice;
  final MatchStatus status;
  final DateTime createdAt;

  RepairMatch({
    required this.matchId,
    required this.customerId,
    this.techId,
    required this.symptomTags,
    required this.aiEstimatedPrice,
    this.finalPrice,
    required this.status,
    required this.createdAt,
  });

  factory RepairMatch.fromJson(Map<String, dynamic> json) => RepairMatch(
        matchId: json['match_id'] as String,
        customerId: json['customer_id'] as String,
        techId: json['tech_id'] as String?,
        symptomTags: List<String>.from(json['symptom_tags'] ?? []),
        aiEstimatedPrice: json['ai_estimated_price'] as int,
        finalPrice: json['final_price'] as int?,
        status: matchStatusFromString(json['status'] as String),
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
