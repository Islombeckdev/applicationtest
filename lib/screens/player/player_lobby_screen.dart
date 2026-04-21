import "package:flutter/material.dart";

import "../../models/room_status.dart";
import "../../services/room_service.dart";
import "player_game_screen.dart";

class PlayerLobbyScreen extends StatefulWidget {
  const PlayerLobbyScreen({
    super.key,
    required this.pin,
    required this.playerId,
    required this.nickname,
  });

  final String pin;
  final String playerId;
  final String nickname;

  @override
  State<PlayerLobbyScreen> createState() => _PlayerLobbyScreenState();
}

class _PlayerLobbyScreenState extends State<PlayerLobbyScreen> {
  bool _routed = false;

  @override
  Widget build(BuildContext context) {
    final service = RoomService();
    return Scaffold(
      backgroundColor: const Color(0xFF46178F),
      body: StreamBuilder(
        stream: service.watchRoom(widget.pin),
        builder: (context, snap) {
          final room = snap.data;
          if (room == null) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }

          if (!_routed &&
              (room.status == RoomStatus.question ||
                  room.status == RoomStatus.leaderboard ||
                  room.status == RoomStatus.finished)) {
            _routed = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => PlayerGameScreen(
                    pin: widget.pin,
                    playerId: widget.playerId,
                    nickname: widget.nickname,
                  ),
                ),
              );
            });
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  const Text(
                    "Kutilmoqda…",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.nickname,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  const Text("PIN", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)),
                  Text(
                    widget.pin,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900),
                  ),
                  const Spacer(),
                  const Text(
                    "Boshlovchi o‘yinni boshlaguncha shu yerda turasiz.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
