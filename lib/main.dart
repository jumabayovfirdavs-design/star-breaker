import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'controllers/breaker_controller.dart';
import 'widgets/auth_screen.dart';
import 'widgets/breaker_painter.dart';
import 'widgets/hud_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StarBreakerApp());
}

class StarBreakerApp extends StatelessWidget {
  const StarBreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Star Breaker - Flutter Desktop Edition',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const StarBreakerGamePage(),
    );
  }
}

class StarBreakerGamePage extends StatefulWidget {
  const StarBreakerGamePage({super.key});

  @override
  State<StarBreakerGamePage> createState() => _StarBreakerGamePageState();
}

class _StarBreakerGamePageState extends State<StarBreakerGamePage>
    with SingleTickerProviderStateMixin {
  late final BreakerController _controller;
  late final Ticker _ticker;
  final FocusNode _focusNode = FocusNode();
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _controller = BreakerController()..initSession();
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
      _lastElapsed = elapsed;
      _controller.update(dt);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (_controller.currentUser == null) return;

    final key = event.logicalKey;
    final isDown = event is KeyDownEvent;
    final isUp = event is KeyUpEvent;

    if (key == LogicalKeyboardKey.keyA || key == LogicalKeyboardKey.arrowLeft) {
      if (isDown) _controller.moveLeft = true;
      if (isUp) _controller.moveLeft = false;
    } else if (key == LogicalKeyboardKey.keyD || key == LogicalKeyboardKey.arrowRight) {
      if (isDown) _controller.moveRight = true;
      if (isUp) _controller.moveRight = false;
    } else if (isDown && key == LogicalKeyboardKey.space) {
      _controller.launchBall();
    } else if (isDown &&
        (key == LogicalKeyboardKey.keyP || key == LogicalKeyboardKey.escape)) {
      _controller.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060C18),
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaleX = constraints.maxWidth / BreakerController.worldWidth;
            final scaleY = constraints.maxHeight / BreakerController.worldHeight;

            return SizedBox(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  if (_controller.isAuthLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_controller.currentUser == null) {
                    return Transform.scale(
                      scaleX: scaleX,
                      scaleY: scaleY,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: BreakerController.worldWidth,
                        height: BreakerController.worldHeight,
                        child: AuthScreen(controller: _controller),
                      ),
                    );
                  }

                  return Transform.scale(
                    scaleX: scaleX,
                    scaleY: scaleY,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: BreakerController.worldWidth,
                      height: BreakerController.worldHeight,
                      child: Stack(
                        children: [
                          CustomPaint(
                            size: const Size(
                              BreakerController.worldWidth,
                              BreakerController.worldHeight,
                            ),
                            painter: BreakerPainter(_controller),
                          ),
                          HudOverlay(controller: _controller),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}