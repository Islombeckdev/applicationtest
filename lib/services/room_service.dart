import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";

import "../data/demo_quiz.dart";
import "../models/quiz.dart";
import "../models/room_document.dart";
import "../models/room_status.dart";

class RoomService {
  RoomService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _db.collection("rooms");

  Stream<RoomDocument?> watchRoom(String pin) {
    return _rooms.doc(pin).snapshots().map(RoomDocument.fromSnapshot);
  }

  Future<bool> roomExists(String pin) async {
    final snap = await _rooms.doc(pin).get();
    return snap.exists;
  }

  Future<String> createRoom({
    required String hostClientId,
    Quiz? quiz,
  }) async {
    final q = quiz ?? demoQuiz();
    final pin = await _uniquePin();
    await _rooms.doc(pin).set({
      "hostClientId": hostClientId,
      "status": RoomStatus.lobby.wireName,
      "quiz": q.toMap(),
      "currentQuestionIndex": 0,
      "questionStartedAtMs": 0,
      "secondsForCurrentQuestion": 0,
      "players": <String, dynamic>{},
      "answers": <String, dynamic>{},
      "createdAt": FieldValue.serverTimestamp(),
    });
    return pin;
  }

  Future<void> joinRoom({
    required String pin,
    required String playerId,
    required String nickname,
  }) async {
    final trimmed = nickname.trim();
    if (trimmed.isEmpty) {
      throw StateError("Ism bo‘sh bo‘lmasligi kerak");
    }
    await _rooms.doc(pin).set({
      "players": {
        playerId: {
          "nickname": trimmed,
          "score": 0,
        },
      },
    }, SetOptions(merge: true));
  }

  Future<void> startGame({required String pin, required String hostClientId}) async {
    final ref = _rooms.doc(pin);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError("Xona topilmadi");
      final data = snap.data()!;
      _assertHost(data, hostClientId);
      final quiz = Quiz.fromFirestore(Map<String, dynamic>.from(data["quiz"] as Map));
      if (quiz.questions.isEmpty) throw StateError("Savollar yo‘q");
      final first = quiz.questions.first;
      final started = DateTime.now().millisecondsSinceEpoch;
      tx.update(ref, {
        "status": RoomStatus.question.wireName,
        "currentQuestionIndex": 0,
        "questionStartedAtMs": started,
        "secondsForCurrentQuestion": first.seconds,
        "answers": <String, dynamic>{},
      });
    });
  }

  Future<void> submitAnswer({
    required String pin,
    required String playerId,
    required int choiceIndex,
  }) async {
    if (choiceIndex < 0 || choiceIndex > 3) {
      throw RangeError.range(choiceIndex, 0, 3, "choiceIndex");
    }
    final ref = _rooms.doc(pin);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError("Xona topilmadi");
      final data = snap.data()!;
      if (RoomStatus.fromString(data["status"]?.toString()) != RoomStatus.question) {
        return;
      }
      final answers = Map<String, dynamic>.from(data["answers"] as Map? ?? {});
      if (answers.containsKey(playerId)) return;
      answers[playerId] = {
        "choiceIndex": choiceIndex,
        "atMs": DateTime.now().millisecondsSinceEpoch,
      };
      tx.update(ref, {"answers": answers});
    });
  }

  Future<void> lockAndScore({required String pin, required String hostClientId}) async {
    final ref = _rooms.doc(pin);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError("Xona topilmadi");
      final data = snap.data()!;
      _assertHost(data, hostClientId);
      if (RoomStatus.fromString(data["status"]?.toString()) != RoomStatus.question) {
        return;
      }
      final room = RoomDocument.parse(snap.id, data);
      final q = room.currentQuestion;
      if (q == null) {
        tx.update(ref, {"status": RoomStatus.finished.wireName});
        return;
      }
      final correct = q.correctIndex;
      final windowMs = max(1, room.secondsForCurrentQuestion * 1000);
      final players = Map<String, dynamic>.from(data["players"] as Map? ?? {});
      final answers = Map<String, dynamic>.from(data["answers"] as Map? ?? {});

      answers.forEach((playerId, raw) {
        final a = PlayerAnswer.fromMap(Map<String, dynamic>.from(raw as Map));
        final p = Map<String, dynamic>.from(players[playerId] as Map? ?? {});
        var score = (p["score"] as num?)?.toInt() ?? 0;
        if (a.choiceIndex == correct) {
          final elapsed = max(0, a.atMs - room.questionStartedAtMs);
          final ratio = (elapsed / windowMs).clamp(0.0, 1.0);
          final gained = ((1 - ratio) * 1000).round();
          score += gained;
        }
        p["score"] = score;
        players[playerId] = p;
      });

      tx.update(ref, {
        "players": players,
        "status": RoomStatus.leaderboard.wireName,
      });
    });
  }

  Future<void> nextFromLeaderboard({
    required String pin,
    required String hostClientId,
  }) async {
    final ref = _rooms.doc(pin);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw StateError("Xona topilmadi");
      final data = snap.data()!;
      _assertHost(data, hostClientId);
      if (RoomStatus.fromString(data["status"]?.toString()) != RoomStatus.leaderboard) {
        return;
      }
      final quiz = Quiz.fromFirestore(Map<String, dynamic>.from(data["quiz"] as Map));
      final idx = (data["currentQuestionIndex"] as num?)?.toInt() ?? 0;
      final nextIdx = idx + 1;
      if (nextIdx >= quiz.questions.length) {
        tx.update(ref, {
          "status": RoomStatus.finished.wireName,
          "answers": <String, dynamic>{},
        });
        return;
      }
      final q = quiz.questions[nextIdx];
      final started = DateTime.now().millisecondsSinceEpoch;
      tx.update(ref, {
        "status": RoomStatus.question.wireName,
        "currentQuestionIndex": nextIdx,
        "questionStartedAtMs": started,
        "secondsForCurrentQuestion": q.seconds,
        "answers": <String, dynamic>{},
      });
    });
  }

  void _assertHost(Map<String, dynamic> data, String hostClientId) {
    final h = data["hostClientId"]?.toString() ?? "";
    if (h != hostClientId) {
      throw StateError("Faqat boshlovchi buni qila oladi");
    }
  }

  Future<String> _uniquePin({int attempts = 32}) async {
    final rnd = Random.secure();
    for (var i = 0; i < attempts; i++) {
      final pin = (100000 + rnd.nextInt(900000)).toString();
      final snap = await _rooms.doc(pin).get();
      if (!snap.exists) return pin;
    }
    throw StateError("PIN yaratib bo‘lmadi, qayta urinib ko‘ring");
  }
}
