import "package:cloud_firestore/cloud_firestore.dart";

import "player.dart";
import "question.dart";
import "quiz.dart";
import "room_status.dart";

class RoomDocument {
  const RoomDocument({
    required this.pin,
    required this.hostClientId,
    required this.status,
    required this.quiz,
    required this.currentQuestionIndex,
    required this.questionStartedAtMs,
    required this.secondsForCurrentQuestion,
    required this.players,
    required this.answers,
  });

  final String pin;
  final String hostClientId;
  final RoomStatus status;
  final Quiz quiz;
  final int currentQuestionIndex;
  final int questionStartedAtMs;
  final int secondsForCurrentQuestion;
  final Map<String, Player> players;
  final Map<String, PlayerAnswer> answers;

  Question? get currentQuestion {
    if (currentQuestionIndex < 0 || currentQuestionIndex >= quiz.questions.length) {
      return null;
    }
    return quiz.questions[currentQuestionIndex];
  }

  static RoomDocument parse(String pin, Map<String, dynamic> data) {
    final playersRaw = Map<String, dynamic>.from(data["players"] as Map? ?? {});
    final players = <String, Player>{};
    playersRaw.forEach((key, value) {
      players[key] = Player.fromEntry(key, Map<String, dynamic>.from(value as Map));
    });

    final answersRaw = Map<String, dynamic>.from(data["answers"] as Map? ?? {});
    final answers = <String, PlayerAnswer>{};
    answersRaw.forEach((key, value) {
      answers[key] = PlayerAnswer.fromMap(Map<String, dynamic>.from(value as Map));
    });

    return RoomDocument(
      pin: pin,
      hostClientId: data["hostClientId"]?.toString() ?? "",
      status: RoomStatus.fromString(data["status"]?.toString()),
      quiz: Quiz.fromFirestore(Map<String, dynamic>.from(data["quiz"] as Map? ?? {})),
      currentQuestionIndex: (data["currentQuestionIndex"] as num?)?.toInt() ?? 0,
      questionStartedAtMs: (data["questionStartedAtMs"] as num?)?.toInt() ?? 0,
      secondsForCurrentQuestion:
          (data["secondsForCurrentQuestion"] as num?)?.toInt() ?? 20,
      players: players,
      answers: answers,
    );
  }

  static RoomDocument? fromSnapshot(DocumentSnapshot<Map<String, dynamic>> snap) {
    final data = snap.data();
    if (data == null) return null;
    return RoomDocument.parse(snap.id, data);
  }
}

class PlayerAnswer {
  const PlayerAnswer({required this.choiceIndex, required this.atMs});

  final int choiceIndex;
  final int atMs;

  Map<String, Object?> toMap() => {
        "choiceIndex": choiceIndex,
        "atMs": atMs,
      };

  static PlayerAnswer fromMap(Map<String, dynamic> map) {
    return PlayerAnswer(
      choiceIndex: (map["choiceIndex"] as num?)?.toInt() ?? -1,
      atMs: (map["atMs"] as num?)?.toInt() ?? 0,
    );
  }
}
