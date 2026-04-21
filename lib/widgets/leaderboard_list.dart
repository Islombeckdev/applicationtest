import "package:flutter/material.dart";

import "../models/player.dart";

class LeaderboardList extends StatelessWidget {
  const LeaderboardList({super.key, required this.players});

  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    final sorted = [...players]..sort((a, b) => b.score.compareTo(a.score));
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sorted.length,
      separatorBuilder: (_, __) => const Divider(color: Colors.white24, height: 1),
      itemBuilder: (context, i) {
        final p = sorted[i];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.white24,
            child: Text("${i + 1}", style: const TextStyle(color: Colors.white)),
          ),
          title: Text(
            p.nickname,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          trailing: Text(
            "${p.score}",
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        );
      },
    );
  }
}
