import "package:flutter/material.dart";
import "package:flutter/services.dart";

import "../../services/identity_storage.dart";
import "../../services/room_service.dart";
import "player_lobby_screen.dart";

class PlayerJoinScreen extends StatefulWidget {
  const PlayerJoinScreen({super.key});

  @override
  State<PlayerJoinScreen> createState() => _PlayerJoinScreenState();
}

class _PlayerJoinScreenState extends State<PlayerJoinScreen> {
  final _pinCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _service = RoomService();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pin = _pinCtrl.text.trim();
      final name = _nameCtrl.text.trim();
      if (name.isEmpty) throw StateError("Ism kiriting");
      if (pin.length != 6 || int.tryParse(pin) == null) {
        throw StateError("PIN 6 raqam bo‘lishi kerak");
      }
      final exists = await _service.roomExists(pin);
      if (!exists) throw StateError("Bunday PIN topilmadi");
      final ids = await IdentityStorage.instance();
      final playerId = ids.getOrCreatePlayerId();
      await _service.joinRoom(pin: pin, playerId: playerId, nickname: name);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PlayerLobbyScreen(
            pin: pin,
            playerId: playerId,
            nickname: name,
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF46178F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text("Qo‘shilish"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              style: const TextStyle(color: Colors.white, fontSize: 28, letterSpacing: 3),
              decoration: const InputDecoration(
                labelText: "PIN",
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 18),
              decoration: const InputDecoration(
                labelText: "Ismingiz",
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.redAccent)),
            const Spacer(),
            FilledButton(
              onPressed: _busy ? null : _join,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF1368CE),
              ),
              child: _busy
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text("Xonaga kirish"),
            ),
          ],
        ),
      ),
    );
  }
}
