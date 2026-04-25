import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../new_loan/new_loan_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1;

  final _screens = const [
    NewLoanScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final card = isDark ? AppColors.cardDark : AppColors.cardLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final muted = isDark ? AppColors.mutedDark : AppColors.mutedLight;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: card,
          border: Border(top: BorderSide(color: border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _TabButton(
                  index: 0, current: _currentIndex, label: 'Nuevo',
                  icon: _IconNew(active: _currentIndex == 0),
                  muted: muted, onTap: () => setState(() => _currentIndex = 0),
                ),
                _TabButton(
                  index: 1, current: _currentIndex, label: 'Historial',
                  icon: _IconHistory(active: _currentIndex == 1),
                  muted: muted, onTap: () => setState(() => _currentIndex = 1),
                ),
                _TabButton(
                  index: 2, current: _currentIndex, label: 'Config',
                  icon: _IconSettings(active: _currentIndex == 2),
                  muted: muted, onTap: () => setState(() => _currentIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final int index;
  final int current;
  final String label;
  final Widget icon;
  final Color muted;
  final VoidCallback onTap;

  const _TabButton({required this.index, required this.current, required this.label,
    required this.icon, required this.muted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 2, width: 20,
              decoration: BoxDecoration(
                color: active ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 6),
            icon,
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500,
              color: active ? AppColors.accent : muted)),
          ],
        ),
      ),
    );
  }
}

// ── SVG-style custom icons ────────────────────────────────────

class _IconNew extends StatelessWidget {
  final bool active;
  const _IconNew({required this.active});

  @override
  Widget build(BuildContext context) {
    final c = active ? AppColors.accent : Colors.grey;
    return CustomPaint(size: const Size(22, 22), painter: _NewIconPainter(c));
  }
}

class _NewIconPainter extends CustomPainter {
  final Color color;
  _NewIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
      const Radius.circular(5),
    );
    canvas.drawRRect(rect, paint);

    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawLine(Offset(cx, cy - 4), Offset(cx, cy + 4), paint);
    canvas.drawLine(Offset(cx - 4, cy), Offset(cx + 4, cy), paint);
  }

  @override
  bool shouldRepaint(covariant _NewIconPainter old) => old.color != color;
}

class _IconHistory extends StatelessWidget {
  final bool active;
  const _IconHistory({required this.active});

  @override
  Widget build(BuildContext context) {
    final c = active ? AppColors.accent : Colors.grey;
    return CustomPaint(size: const Size(22, 22), painter: _HistoryIconPainter(c));
  }
}

class _HistoryIconPainter extends CustomPainter {
  final Color color;
  _HistoryIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;
    final bar1 = RRect.fromRectAndRadius(Rect.fromLTWH(1.5, h * 0.54, w * 0.19, h * 0.33), const Radius.circular(1.5));
    final bar2 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.41, h * 0.33, w * 0.19, h * 0.54), const Radius.circular(1.5));
    final bar3 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.73, h * 0.12, w * 0.19, h * 0.75), const Radius.circular(1.5));
    for (final b in [bar1, bar2, bar3]) { canvas.drawRRect(b, paint..style = PaintingStyle.stroke); }
  }

  @override
  bool shouldRepaint(covariant _HistoryIconPainter old) => old.color != color;
}

class _IconSettings extends StatelessWidget {
  final bool active;
  const _IconSettings({required this.active});

  @override
  Widget build(BuildContext context) {
    final c = active ? AppColors.accent : Colors.grey;
    return CustomPaint(size: const Size(22, 22), painter: _SettingsIconPainter(c));
  }
}

class _SettingsIconPainter extends CustomPainter {
  final Color color;
  _SettingsIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(Offset(cx, cy), 3.2, paint);

    final outerR = size.width * 0.42;
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * 3.14159 / 180;
      final nextAngle = ((i * 45) + 22.5) * 3.14159 / 180;
      final x1 = cx + outerR * 0.85 * _cos(angle);
      final y1 = cy + outerR * 0.85 * _sin(angle);
      final x2 = cx + outerR * _cos(nextAngle);
      final y2 = cy + outerR * _sin(nextAngle);
      if (i == 0) path.moveTo(x1, y1);
      path.lineTo(x1, y1);
      path.lineTo(x2, y2);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  double _cos(double a) => (a == 0) ? 1.0 : (a == 1.5708) ? 0.0 : (a == 3.14159) ? -1.0 : (a == 4.71239) ? 0.0 : _cosCalc(a);
  double _sin(double a) => (a == 0) ? 0.0 : (a == 1.5708) ? 1.0 : (a == 3.14159) ? 0.0 : (a == 4.71239) ? -1.0 : _sinCalc(a);
  double _cosCalc(double a) { double r = 1; double t = 1; for (int i = 1; i <= 10; i++) { t *= -a * a / (2 * i * (2 * i - 1)); r += t; } return r; }
  double _sinCalc(double a) { double r = a; double t = a; for (int i = 1; i <= 10; i++) { t *= -a * a / ((2 * i) * (2 * i + 1)); r += t; } return r; }

  @override
  bool shouldRepaint(covariant _SettingsIconPainter old) => old.color != color;
}
