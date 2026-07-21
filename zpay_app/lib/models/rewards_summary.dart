class RewardChallenge {
  const RewardChallenge({required this.id, required this.title, required this.rewardLabel, required this.progress});

  factory RewardChallenge.fromJson(Map<String, dynamic> json) {
    return RewardChallenge(
      id: json['id'] as String,
      title: json['title'] as String,
      rewardLabel: json['rewardLabel'] as String,
      progress: (json['progress'] as num).toDouble(),
    );
  }

  final String id;
  final String title;
  final String rewardLabel;
  final double progress;
}

class Achievement {
  const Achievement({required this.id, required this.title, required this.subtitle, required this.unlocked});

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      unlocked: json['unlocked'] as bool,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;
}

class RewardsSummary {
  const RewardsSummary({required this.points, required this.challenges, required this.achievements});

  factory RewardsSummary.fromJson(Map<String, dynamic> json) {
    return RewardsSummary(
      points: json['points'] as int,
      challenges: (json['challenges'] as List)
          .map((e) => RewardChallenge.fromJson(e as Map<String, dynamic>))
          .toList(),
      achievements: (json['achievements'] as List)
          .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final int points;
  final List<RewardChallenge> challenges;
  final List<Achievement> achievements;
}
