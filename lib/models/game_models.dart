import 'dart:convert';
import 'package:flutter/material.dart';

enum GameStatus {
  start,
  playing,
  paused,
  levelClear,
  gameOver,
}

enum BlockKind {
  blue, // 1 zarba, +10 ball
  gold, // 2 zarba, +25 ball, 1-zarbada darz ketadi
}

class BlockItem {
  final int row;
  final int col;
  final Rect rect;
  final BlockKind kind;
  int hp;
  bool destroyed;

  BlockItem({
    required this.row,
    required this.col,
    required this.rect,
    required this.kind,
    required this.hp,
    this.destroyed = false,
  });

  bool get isCracked => !destroyed && kind == BlockKind.gold && hp == 1;
}

class GameResultRecord {
  final int score;
  final int level;
  final bool isWin;
  final DateTime playedAt;

  GameResultRecord({
    required this.score,
    required this.level,
    required this.isWin,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
        'score': score,
        'level': level,
        'isWin': isWin,
        'playedAt': playedAt.toIso8601String(),
      };

  factory GameResultRecord.fromJson(Map<String, dynamic> json) {
    return GameResultRecord(
      score: json['score'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      isWin: json['isWin'] as bool? ?? false,
      playedAt: DateTime.tryParse(json['playedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class UserProfile {
  final String username;
  final String password;
  int hiScore;
  int maxLevelReached;
  int currentSavedLevel;
  List<GameResultRecord> history;

  UserProfile({
    required this.username,
    required this.password,
    this.hiScore = 0,
    this.maxLevelReached = 1,
    this.currentSavedLevel = 1,
    List<GameResultRecord>? history,
  }) : history = history ?? [];

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
        'hiScore': hiScore,
        'maxLevelReached': maxLevelReached,
        'currentSavedLevel': currentSavedLevel,
        'history': history.map((e) => e.toJson()).toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'] as List<dynamic>? ?? [];
    return UserProfile(
      username: json['username'] as String? ?? '',
      password: json['password'] as String? ?? '',
      hiScore: json['hiScore'] as int? ?? 0,
      maxLevelReached: json['maxLevelReached'] as int? ?? 1,
      currentSavedLevel: json['currentSavedLevel'] as int? ?? 1,
      history: rawHistory
          .map((e) => GameResultRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String encode() => jsonEncode(toJson());
  static UserProfile decode(String source) =>
      UserProfile.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
