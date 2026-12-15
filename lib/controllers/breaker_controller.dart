import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../services/auth_storage_service.dart';

class BreakerController extends ChangeNotifier {
  static const double worldWidth = 800;
  static const double worldHeight = 600;
  static const double hudHeight = 68;
  static const double paddleWidth = 120;
  static const double paddleHeight = 16;
  static const double ballRadius = 8;

  final AuthStorageService _authService = AuthStorageService();

  UserProfile? currentUser;
  bool isAuthLoading = true;

  GameStatus status = GameStatus.start;
  int score = 0;
  int hiScore = 0;
  int level = 1;
  int maxLevelReached = 1;
  int savedLevel = 1;
  int lives = 3;
  int ballsCount = 1;

  double paddleX = (worldWidth - paddleWidth) / 2;
  final double paddleY = worldHeight - 44;
  final double paddleSpeed = 560;

  bool moveLeft = false;
  bool moveRight = false;

  bool ballAttached = true;
  double ballX = worldWidth / 2;
  double ballY = worldHeight - 44 - ballRadius - 2;
  double vx = 0;
  double vy = 0;
  final double baseSpeed = 430;

  List<BlockItem> blocks = [];
  final Random _rng = Random();

  Future<void> initSession() async {
    isAuthLoading = true;
    notifyListeners();

    final user = await _authService.getLoggedInUser();
    if (user != null) {
      _applyUser(user);
    }

    isAuthLoading = false;
    notifyListeners();
  }

  void _applyUser(UserProfile user) {
    currentUser = user;
    hiScore = user.hiScore;
    maxLevelReached = user.maxLevelReached;
    savedLevel = user.currentSavedLevel;
    level = savedLevel;
    score = 0;
    lives = 3;
    ballsCount = 1;
    status = GameStatus.start;
  }

  Future<({bool ok, String message})> login(String username, String password) async {
    final res = await _authService.login(username: username, password: password);
    if (res.ok && res.user != null) {
      _applyUser(res.user!);
      notifyListeners();
    }
    return (ok: res.ok, message: res.message);
  }

  Future<({bool ok, String message})> register(String username, String password) async {
    final res = await _authService.register(username: username, password: password);
    if (res.ok && res.user != null) {
      _applyUser(res.user!);
      notifyListeners();
    }
    return (ok: res.ok, message: res.message);
  }

  Future<void> logout() async {
    moveLeft = false;
    moveRight = false;
    await _authService.logout();
    currentUser = null;
    status = GameStatus.start;
    notifyListeners();
  }

  List<GameResultRecord> get recentResults => currentUser?.history ?? [];

  /// 1-bosqichdan yangi o'yin boshlash
  void startNewGame({int startLevel = 1}) {
    score = 0;
    level = startLevel;
    lives = 3;
    ballsCount = 1;
    _buildLevelMatrix(level);
    status = GameStatus.playing;
    notifyListeners();
  }

  /// Oxirgi yetib kelgan leveldan davom ettirish
  void continueFromSavedLevel() {
    startNewGame(startLevel: savedLevel);
  }

  void nextLevel() {
    level += 1;
    if (level > maxLevelReached) {
      maxLevelReached = level;
    }
    savedLevel = level;
    _persistProgress();
    _buildLevelMatrix(level);
    status = GameStatus.playing;
    notifyListeners();
  }

  void returnToMainMenu() {
    moveLeft = false;
    moveRight = false;
    status = GameStatus.start;
    notifyListeners();
  }

  void togglePause() {
    if (status == GameStatus.playing) {
      moveLeft = false;
      moveRight = false;
      status = GameStatus.paused;
      notifyListeners();
    } else if (status == GameStatus.paused) {
      status = GameStatus.playing;
      notifyListeners();
    }
  }

  void launchBall() {
    if (status != GameStatus.playing || !ballAttached) return;
    ballAttached = false;
    final speed = baseSpeed + (level - 1) * 35;
    final spread = (_rng.nextDouble() * 0.7) - 0.35;
    final angle = -pi / 2 + spread;
    vx = cos(angle) * speed;
    vy = sin(angle) * speed;
    if (vy > -speed * 0.65) {
      vy = -speed * 0.65;
    }
    notifyListeners();
  }

  Future<void> _recordGameSession({required bool isWin}) async {
    final user = currentUser;
    if (user == null) return;

    if (score > hiScore) {
      hiScore = score;
    }
    if (level > maxLevelReached) {
      maxLevelReached = level;
    }
    savedLevel = level;

    user.hiScore = hiScore;
    user.maxLevelReached = maxLevelReached;
    user.currentSavedLevel = savedLevel;
    user.history.insert(
      0,
      GameResultRecord(
        score: score,
        level: level,
        isWin: isWin,
        playedAt: DateTime.now(),
      ),
    );
    if (user.history.length > 25) {
      user.history = user.history.sublist(0, 25);
    }

    await _authService.updateUserProfile(user);
  }

  Future<void> _persistProgress() async {
    final user = currentUser;
    if (user == null) return;
    if (score > hiScore) hiScore = score;
    if (level > maxLevelReached) maxLevelReached = level;
    user.hiScore = hiScore;
    user.maxLevelReached = maxLevelReached;
    user.currentSavedLevel = savedLevel;
    await _authService.updateUserProfile(user);
  }

  void _buildLevelMatrix(int currentLevel) {
    paddleX = (worldWidth - paddleWidth) / 2;
    _resetBallOnPaddle();

    const int cols = 10;
    final int rows = min(4 + currentLevel, 7);
    const double sideMargin = 48;
    const double colGap = 8;
    const double rowGap = 8;
    const double blockHeight = 24;
    const double topStart = hudHeight + 36;

    final double gridWidth = worldWidth - sideMargin * 2;
    final double blockWidth = (gridWidth - colGap * (cols - 1)) / cols;

    blocks = [];
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final x = sideMargin + c * (blockWidth + colGap);
        final y = topStart + r * (blockHeight + rowGap);

        final double goldProbability =
            min(0.15 + currentLevel * 0.10 + (rows - r) * 0.06, 0.75);
        final kind = _rng.nextDouble() < goldProbability
            ? BlockKind.gold
            : BlockKind.blue;

        blocks.add(
          BlockItem(
            row: r,
            col: c,
            rect: Rect.fromLTWH(x, y, blockWidth, blockHeight),
            kind: kind,
            hp: kind == BlockKind.gold ? 2 : 1,
          ),
        );
      }
    }
  }

  void _resetBallOnPaddle() {
    ballAttached = true;
    ballsCount = 1;
    vx = 0;
    vy = 0;
    ballX = paddleX + paddleWidth / 2;
    ballY = paddleY - ballRadius - 1;
  }

  void update(double dt) {
    if (status != GameStatus.playing) return;

    final double safeDt = dt.clamp(0.0, 0.033);
    final double direction = (moveRight ? 1.0 : 0.0) - (moveLeft ? 1.0 : 0.0);
    paddleX = (paddleX + direction * paddleSpeed * safeDt)
        .clamp(0.0, worldWidth - paddleWidth);

    if (ballAttached) {
      ballX = paddleX + paddleWidth / 2;
      ballY = paddleY - ballRadius - 1;
      notifyListeners();
      return;
    }

    ballX += vx * safeDt;
    ballY += vy * safeDt;

    if (ballX - ballRadius <= 0) {
      ballX = ballRadius;
      vx = vx.abs();
    } else if (ballX + ballRadius >= worldWidth) {
      ballX = worldWidth - ballRadius;
      vx = -vx.abs();
    }

    if (ballY - ballRadius <= hudHeight) {
      ballY = hudHeight + ballRadius;
      vy = vy.abs();
    }

    final paddleRect = Rect.fromLTWH(paddleX, paddleY, paddleWidth, paddleHeight);
    final ballRect = Rect.fromCircle(center: Offset(ballX, ballY), radius: ballRadius);

    if (vy > 0 && ballRect.overlaps(paddleRect)) {
      ballY = paddleY - ballRadius - 0.5;
      final currentSpeed = max(sqrt(vx * vx + vy * vy), baseSpeed + (level - 1) * 35);
      final paddleCenter = paddleX + paddleWidth / 2;
      final hitOffset = ((ballX - paddleCenter) / (paddleWidth / 2)).clamp(-1.0, 1.0);

      vx = hitOffset * currentSpeed * 0.85;
      final minVerticalSpeed = currentSpeed * 0.35;
      vy = -sqrt(
        (currentSpeed * currentSpeed - vx * vx)
            .clamp(minVerticalSpeed * minVerticalSpeed, currentSpeed * currentSpeed),
      );
    }

    for (final block in blocks) {
      if (block.destroyed) continue;
      if (ballRect.overlaps(block.rect)) {
        _handleBlockHit(block);
        break;
      }
    }

    if (blocks.every((b) => b.destroyed)) {
      _recordGameSession(isWin: true);
      status = GameStatus.levelClear;
      notifyListeners();
      return;
    }

    if (ballY - ballRadius > worldHeight) {
      lives -= 1;
      if (lives <= 0) {
        lives = 0;
        _recordGameSession(isWin: false);
        status = GameStatus.gameOver;
      } else {
        _resetBallOnPaddle();
      }
    }

    notifyListeners();
  }

  void _handleBlockHit(BlockItem block) {
    final overlapLeft = (ballX + ballRadius) - block.rect.left;
    final overlapRight = block.rect.right - (ballX - ballRadius);
    final overlapTop = (ballY + ballRadius) - block.rect.top;
    final overlapBottom = block.rect.bottom - (ballY - ballRadius);

    final minHoriz = min(overlapLeft, overlapRight);
    final minVert = min(overlapTop, overlapBottom);

    if (minHoriz < minVert) {
      vx = -vx;
      if (overlapLeft < overlapRight) {
        ballX = block.rect.left - ballRadius - 0.5;
      } else {
        ballX = block.rect.right + ballRadius + 0.5;
      }
    } else {
      vy = -vy;
      if (overlapTop < overlapBottom) {
        ballY = block.rect.top - ballRadius - 0.5;
      } else {
        ballY = block.rect.bottom + ballRadius + 0.5;
      }
    }

    block.hp -= 1;
    if (block.hp <= 0) {
      block.destroyed = true;
      score += block.kind == BlockKind.gold ? 25 : 10;
      if (score > hiScore) {
        hiScore = score;
      }
    }
  }
}
