import "package:flutter/material.dart";

import "../../models/room_status.dart";
import "../../services/room_service.dart";
import "host_game_screen.dart";

class HostLobbyScreen extends StatelessWidget {
  const HostLobbyScreen({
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
        title: const Text("Kutish zali"),
      ),
      body: StreamBuilder(
        stream: service.watchRoom(pin),
        builder: (context, snap) {
          final room = snap.data;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "PIN",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  pin,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "O‘yinchilar",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: room == null
                        ? const Center(
                            child: CircularProgressIndicator(color: Colors.white),
                          )
                        : ListView(
                            children: room.players.values
                                .map(
                                  (p) => ListTile(
                                    title: Text(
                                      p.nickname,
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                    trailing: Text(
                                      "${p.score} ball",
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: room == null || room.players.isEmpty
                      ? null
                      : () async {
                          try {
                            await service.startGame(pin: pin, hostClientId: hostClientId);
                            if (!context.mounted) return;
                            await Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => HostGameScreen(
                                  pin: pin,
                                  hostClientId: hostClientId,
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF26890C),
                  ),
                  child: const Text("O‘yinni boshlash"),
                ),
                if (room != null && room.status != RoomStatus.lobby) ...[
                  const SizedBox(height: 8),
                  Text(
                    "Holat: ${room.status.wireName} (oldingi sessiya bo‘lishi mumkin)",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
