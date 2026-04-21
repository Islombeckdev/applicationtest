class Question {
  Question({
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.seconds,
  }) : assert(choices.length == 4);

  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final int seconds;

  Map<String, Object?> toMap() => {
        "prompt": prompt,
        "choices": choices,
        "correctIndex": correctIndex,
        "seconds": seconds,
      };

  static Question fromMap(Map<String, dynamic> map) {
    final choices = (map["choices"] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    while (choices.length < 4) {
      choices.add("");
    }
    return Question(
      prompt: map["prompt"]?.toString() ?? "",
      choices: choices.take(4).toList(),
      correctIndex: (map["correctIndex"] as num?)?.toInt() ?? 0,
      seconds: (map["seconds"] as num?)?.toInt() ?? 20,
    );
  }
}
