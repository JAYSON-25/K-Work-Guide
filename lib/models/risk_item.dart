enum RiskLevel { warning, danger }

class RiskItem {
  final String originalText;
  final String translatedText;
  final double riskScore;
  final RiskLevel level;
  final String reason;

  const RiskItem({
    required this.originalText,
    required this.translatedText,
    required this.riskScore,
    required this.level,
    required this.reason,
  });

  factory RiskItem.fromJson(Map<String, dynamic> json) {
    return RiskItem(
      originalText: json['original_text'] ?? '',
      translatedText: json['translated_text'] ?? '',
      riskScore: (json['risk_score'] as num?)?.toDouble() ?? 0.0,
      level: json['risk_level'] == 'danger' ? RiskLevel.danger : RiskLevel.warning,
      reason: json['reason'] ?? '',
    );
  }

  int get riskPercent => (riskScore * 100).toInt();
  bool get isDanger => level == RiskLevel.danger;
}