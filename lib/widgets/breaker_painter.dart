import 'dart:math';
import 'package:flutter/material.dart';
import '../controllers/breaker_controller.dart';
import '../models/game_models.dart';

class BreakerPainter extends CustomPainter {
  final BreakerController controller;

  BreakerPainter(this.controller) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF071124),
          Color(0xFF0C1E3C),
          Color(0xFF060C18),
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    final starPaint = Paint()..color = Colors.white.withOpacity(0.55);
    final rng = Random(42);
    for (int i = 0; i < 45; i++) {
      final sx = rng.nextDouble() * size.width;
      final sy = BreakerController.hudHeight +
          rng.nextDouble() * (size.height - BreakerController.hudHeight);
      final sr = rng.nextDouble() * 1.4 + 0.5;
      canvas.drawCircle(Offset(sx, sy), sr, starPaint);
    }

    final borderPaint = Paint()
      ..color = const Color(0xFF29B6F6).withOpacity(0.45)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      const Offset(0, BreakerController.hudHeight),
      Offset(size.width, BreakerController.hudHeight),
      borderPaint,
    );

    for (final block in controller.blocks) {
      if (block.destroyed) continue;
      _drawBlock(canvas, block);
    }

    _drawPaddle(canvas);
    _drawBall(canvas);
  }

  void _drawBlock(Canvas canvas, BlockItem block) {
    final rrect = RRect.fromRectAndRadius(block.rect, const Radius.circular(5));
    final isGold = block.kind == BlockKind.gold;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isGold
            ? const [Color(0xFFFFD54F), Color(0xFFFF8F00)]
            : const [Color(0xFF4FC3F7), Color(0xFF0277BD)],
      ).createShader(block.rect);

    canvas.drawRRect(rrect, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = isGold ? const Color(0xFFFFF8E1) : const Color(0xFFE1F5FE);
    canvas.drawRRect(rrect, strokePaint);

    if (block.isCracked) {
      final crackPaint = Paint()
        ..color = const Color(0xFF3E2723)
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke;

      final cx = block.rect.center.dx;
      final top = block.rect.top + 2;
      final bottom = block.rect.bottom - 2;
      final midY = block.rect.center.dy;

      final crackPath = Path()
        ..moveTo(cx - 6, top)
        ..lineTo(cx + 2, midY - 2)
        ..lineTo(cx - 5, midY + 3)
        ..lineTo(cx + 6, bottom);
      canvas.drawPath(crackPath, crackPaint);
    }
  }

  void _drawPaddle(Canvas canvas) {
    final rect = Rect.fromLTWH(
      controller.paddleX,
      controller.paddleY,
      BreakerController.paddleWidth,
      BreakerController.paddleHeight,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF00E5FF),
          Color(0xFF2979FF),
          Color(0xFF00E5FF),
        ],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white.withOpacity(0.8),
    );
  }

  void _drawBall(Canvas canvas) {
    final center = Offset(controller.ballX, controller.ballY);
    const radius = BreakerController.ballRadius;

    canvas.drawCircle(
      center,
      radius + 5,
      Paint()..color = const Color(0xFF40C4FF).withOpacity(0.28),
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [
            Colors.white,
            Color(0xFF80D8FF),
            Color(0xFF0091EA),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant BreakerPainter oldDelegate) => true;
}
