import 'package:flutter/material.dart';
import '../controllers/breaker_controller.dart';
import '../models/game_models.dart';

class HudOverlay extends StatefulWidget {
  final BreakerController controller;

  const HudOverlay({super.key, required this.controller});

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay> {
  bool _showHistoryDialog = false;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final username = controller.currentUser?.username ?? 'Player';

    return SizedBox(
      width: BreakerController.worldWidth,
      height: BreakerController.worldHeight,
      child: Stack(
        children: [
          // Yuqori HUD paneli
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: BreakerController.hudHeight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: const Color(0xFF09152B).withOpacity(0.92),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Chap: SCORE, HI-SCORE va o'yinchi nomi
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SCORE: ${controller.score}',
                        style: const TextStyle(
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'HI-SCORE: ${controller.hiScore}  •  @$username',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // Markaz: STAR BREAKER va LEVEL
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'STAR BREAKER',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        'LEVEL ${controller.level}  (MAX: ${controller.maxLevelReached})',
                        style: const TextStyle(
                          color: Color(0xFF4FC3F7),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),

                  // O'ng: LIVES va BALLS
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'LIVES: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          ...List.generate(
                            3,
                            (index) => Icon(
                              index < controller.lives
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.redAccent,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'BALLS: ${controller.ballsCount}',
                        style: const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Start ekrani (Profil statistika + Level ko'rsatkichi + Natijalar tugmasi)
          if (controller.status == GameStatus.start && !_showHistoryDialog)
            _buildStartScreen(controller, username),

          // Natijalar tarixi oynasi
          if (controller.status == GameStatus.start && _showHistoryDialog)
            _buildResultsModal(controller, username),

          // Pause oynasi
          if (controller.status == GameStatus.paused)
            _buildCenterCard(
              title: 'PAUSED',
              subtitle:
                  'Hozirgi daraja: LEVEL ${controller.level},Davom ettirish uchun P yoki Esc tugmasini bosing.',
              primaryLabel: 'RESUME',
              onPrimary: controller.togglePause,
              secondaryLabel: 'MAIN MENU',
              onSecondary: controller.returnToMainMenu,
            ),

          // Keyingi bosqich oynasi
          if (controller.status == GameStatus.levelClear)
            _buildCenterCard(
              title: 'LEVEL ${controller.level} CLEAR!',
              subtitle:
                  'SCORE: ${controller.score},Keyingi bosqich: LEVEL ${controller.level + 1}',
              primaryLabel: 'NEXT LEVEL',
              onPrimary: controller.nextLevel,
            ),

          // Game Over oynasi
          if (controller.status == GameStatus.gameOver)
            _buildCenterCard(
              title: 'GAME OVER',
              subtitle:
                  'FINAL SCORE: ${controller.score}'
                  'HI-SCORE: ${controller.hiScore}'
                  'YETIB KELGAN DARAJA: LEVEL ${controller.level} (MAX: ${controller.maxLevelReached})',
              primaryLabel: 'PLAY AGAIN',
              onPrimary: () => controller.startNewGame(startLevel: controller.level),
              secondaryLabel: 'MAIN MENU',
              onSecondary: controller.returnToMainMenu,
            ),
        ],
      ),
    );
  }

  Widget _buildStartScreen(BreakerController controller, String username) {
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: Container(
        width: 490,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D38),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF4FC3F7), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.account_circle,
                        color: Color(0xFF4FC3F7), size: 22),
                    const SizedBox(width: 6),
                    Text(
                      username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: controller.logout,
                  icon: const Icon(Icons.logout, size: 16, color: Colors.redAccent),
                  label: const Text(
                    'Chiqish',
                    style: TextStyle(color: Colors.redAccent, fontSize: 13),
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            const SizedBox(height: 6),
            const Text(
              'STAR BREAKER',
              style: TextStyle(
                color: Colors.amberAccent,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 14),

            // Statistika kartochkalari (HI-SCORE, YETIB KELGAN LEVEL, ENG YUQORI LEVEL)
            Row(
              children: [
                _statBox('HI-SCORE', '${controller.hiScore}', Colors.amberAccent),
                const SizedBox(width: 10),
                _statBox(
                  'KELGAN LEVEL',
                  'LEVEL ${controller.savedLevel}',
                  const Color(0xFF4FC3F7),
                ),
                const SizedBox(width: 10),
                _statBox(
                  'ENG YUQORI LEVEL',
                  'LEVEL ${controller.maxLevelReached}',
                  Colors.greenAccent,
                ),
              ],
            ),

            const SizedBox(height: 14),
            const Text(
              'Boshqaruv: A/D yoki ←/→ — harakat | Space — uchirish | P/Esc — pauza',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 18),

            // Asosiy tugmalar
            Row(
              children: [
                if (controller.savedLevel > 1) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.continueFromSavedLevel,
                      icon: const Icon(Icons.play_arrow),
                      label: Text('DAVOM ETISH (LVL ${controller.savedLevel})'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => controller.startNewGame(startLevel: 1),
                    icon: const Icon(Icons.rocket_launch, size: 18),
                    label: const Text('YANGI O‘YIN (LVL 1)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0288D1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _showHistoryDialog = true),
                icon: const Icon(Icons.leaderboard, color: Colors.amberAccent),
                label: Text(
                  'O‘YIN NATIJALARI (${controller.recentResults.length})',
                  style: const TextStyle(color: Colors.white),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF4FC3F7)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color valueColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF071124),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsModal(BreakerController controller, String username) {
    final results = controller.recentResults;

    return Container(
      color: Colors.black87,
      alignment: Alignment.center,
      child: Container(
        width: 520,
        height: 440,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D38),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amberAccent, width: 1.5),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$username — O‘YIN NATIJALARI',
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _showHistoryDialog = false),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  'Rekord: ${controller.hiScore}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  'Kelgan level: ${controller.savedLevel}',
                  style: const TextStyle(color: Color(0xFF4FC3F7), fontSize: 13),
                ),
                Text(
                  'Max level: ${controller.maxLevelReached}',
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 13),
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 20),
            Expanded(
              child: results.isEmpty
                  ? const Center(
                      child: Text(
                        'Hozircha o‘yin natijalari yo‘q.Birinchi o‘yinni boshlang!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white60, fontSize: 14),
                      ),
                    )
                  : ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Colors.white12, height: 8),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        final dt = item.playedAt;
                        final dateStr =
                            '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
                            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                        return ListTile(
                          dense: true,
                          leading: CircleAvatar(
                            radius: 15,
                            backgroundColor: item.isWin
                                ? Colors.green.shade700
                                : Colors.redAccent.withOpacity(0.85),
                            child: Icon(
                              item.isWin ? Icons.emoji_events : Icons.close,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            'Score: ${item.score}   •   Level: ${item.level}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${item.isWin ? "Bosqich yakunlandi" : "Game Over"}  •  $dateStr',
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => setState(() => _showHistoryDialog = false),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0288D1),
                foregroundColor: Colors.white,
              ),
              child: const Text('ORQAGA'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterCard({
    required String title,
    required String subtitle,
    required String primaryLabel,
    required VoidCallback onPrimary,
    String? secondaryLabel,
    VoidCallback? onSecondary,
  }) {
    return Container(
      color: Colors.black54,
      alignment: Alignment.center,
      child: Container(
        width: 440,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1D38),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF4FC3F7), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  ),
                  child: Text(primaryLabel),
                ),
                if (secondaryLabel != null && onSecondary != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: onSecondary,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    child: Text(secondaryLabel),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
