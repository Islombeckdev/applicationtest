import "package:flutter/material.dart";

import "../../models/room_status.dart";
import "../../services/room_service.dart";
import "../../theme/kahoot_colors.dart";
import "../../widgets/leaderboard_list.dart";
import "../../widgets/question_timer_bar.dart";

class PlayerGameScreen extends StatefulWidget {
  const PlayerGameScreen({
    super.key,
    required this.pin,
    required this.playerId,
    required this.nickname,
  });

  final String pin;
  final String playerId;
  final String nickname;

  @override
  State<PlayerGameScreen> createState() => _PlayerGameScreenState();
}

class _PlayerGameScreenState extends State<PlayerGameScreen> {
  final _service = RoomService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF46178F),
      body: StreamBuilder(
        stream: _service.watchRoom(widget.pin),
        builder: (context, snap) {
          final room = snap.data;
          if (room == null) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (room.status == RoomStatus.finished) {
            final list = room.players.values.toList();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "O‘yin tugadi",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: LeaderboardList(players: list)),
                    FilledButton(
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      child: const Text("Bosh menyuga"),
                    ),
                  ],
                ),
              ),
            );
          }

          if (room.status == RoomStatus.leaderboard) {
            final list = room.players.values.toList();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Natijalar",
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Expanded(child: LeaderboardList(players: list)),
                    const Text(
                      "Keyingi savolni boshlovchi ochadi…",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60),
                    ),
                  ],
                ),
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
          final answered = room.answers[widget.playerId] != null;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuestionTimerBar(
                    endAtMs: endAt,
                    totalSeconds: room.secondsForCurrentQuestion,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    q.prompt,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  if (answered)
                    const Text(
                      "Javobingiz qabul qilindi. Boshqalarni kuting…",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    )
                  else
                    _Choices(
                      onPick: (i) async {
                        try {
                          await _service.submitAnswer(
                            pin: widget.pin,
                            playerId: widget.playerId,
                            choiceIndex: i,
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.toString())),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.onPick});

  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: List.generate(4, (i) {
        return Material(
          color: kahootChoiceColors[i],
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onPick(i),
            child: Center(
              child: Text(
                String.fromCharCode(65 + i),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
