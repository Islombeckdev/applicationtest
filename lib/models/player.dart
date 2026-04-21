class Player {
  const Player({
    required this.id,
    required this.nickname,
    required this.score,
  });

  final String id;
  final String nickname;
  final int score;

  Map<String, Object?> toMap() => {
        "nickname": nickname,
        "score": score,
      };

  static Player fromEntry(String id, Map<String, dynamic> data) {
    return Player(
      id: id,
      nickname: data["nickname"]?.toString() ?? "Player",
      score: (data["score"] as num?)?.toInt() ?? 0,
    );
  }

  Player copyWith({int? score, String? nickname}) {
    return Player(
      id: id,
      nickname: nickname ?? this.nickname,
      score: score ?? this.score,
    );
  }
}
