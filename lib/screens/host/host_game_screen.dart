import "package:flutter/material.dart";

import "../../models/room_status.dart";
import "../../services/room_service.dart";
import "../../widgets/leaderboard_list.dart";
import "../../widgets/question_timer_bar.dart";

class HostGameScreen extends StatelessWidget {
  const HostGameScreen({
    super.key,
    required this.pin,
    required this.hostClientId,
  });

  final String pin;
  final String hostClientId;

  @override
  Widget build(BuildContext context) {
    final service = RoomService();
    return Scaffold(
      backgroundColor: const Color(0xFF46178F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text("PIN: $pin"),
      ),
      body: StreamBuilder(
        stream: service.watchRoom(pin),
        builder: (context, snap) {
          final room = snap.data;
          if (room == null) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (room.status == RoomStatus.finished) {
            final list = room.players.values.toList();
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "O‘yin tugadi",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: LeaderboardList(players: list)),
                  FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: const Text("Bosh menyuga"),
                  ),
                ],
              ),
            );
          }

          if (room.status == RoomStatus.leaderboard) {
            final list = room.players.values.toList();
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    "Vaqtinchalik reyting",
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: LeaderboardList(players: list)),
                  FilledButton(
                    onPressed: () async {
                      try {
                        await service.nextFromLeaderboard(pin: pin, hostClientId: hostClientId);
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF1368CE),
                    ),
                    child: const Text("Keyingi savol"),
                  ),
                ],
              ),
            );
          }

          final q = room.currentQuestion;
          if (q == null) {
            return const Center(
              child: Text("Savollar yo‘q", style: TextStyle(color: Colors.white)),
            );
          }

          final endAt = room.questionStartedAtMs + room.secondsForCurrentQuestion * 1000;
          final answered = room.answers.keys.toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Savol ${room.currentQuestionIndex + 1} / ${room.quiz.questions.length}",
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                QuestionTimerBar(
                  endAtMs: endAt,
                  totalSeconds: room.secondsForCurrentQuestion,
                ),
                const SizedBox(height: 16),
                Text(
                  q.prompt,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "To‘g‘ri variant: ${String.fromCharCode(65 + q.correctIndex)}",
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Text(
                  "Javob berganlar: ${answered.length} / ${room.players.length}",
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () async {
                    try {
                      await service.lockAndScore(pin: pin, hostClientId: hostClientId);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFFD89E00),
                  ),
                  child: const Text("Javoblarni yopish va ball qo‘shish"),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
