enum RoomStatus {
  lobby,
  question,
  leaderboard,
  finished;

  static RoomStatus fromString(String? raw) {
    switch (raw) {
      case "question":
        return RoomStatus.question;
      case "leaderboard":
        return RoomStatus.leaderboard;
      case "finished":
        return RoomStatus.finished;
      case "lobby":
      default:
        return RoomStatus.lobby;
    }
  }

  String get wireName {
    switch (this) {
      case RoomStatus.lobby:
        return "lobby";
      case RoomStatus.question:
        return "question";
      case RoomStatus.leaderboard:
        return "leaderboard";
      case RoomStatus.finished:
        return "finished";
    }
  }
}
