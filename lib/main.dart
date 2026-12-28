import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() => runApp(const PixelSandboxApp());

class PixelSandboxApp extends StatelessWidget {
  const PixelSandboxApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xFF10131B),
      colorScheme: const ColorScheme.dark(primary: Color(0xFF9BE36D), surface: Color(0xFF1A202B)),
    ),
    home: const SandboxScreen(),
  );
}

class SandboxScreen extends StatefulWidget {
  const SandboxScreen({super.key});
  @override
  State<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends State<SandboxScreen> {
  static const int w = 100, h = 150;
  static const int empty = 0, sand = 1, water = 2, stone = 3, wood = 4, fire = 5;
  final List<int> cells = List.filled(w * h, 0);
  final math.Random random = math.Random();
  Timer? timer;
  int selected = sand;
  bool paused = false;
  bool erase = false;
  int frame = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(milliseconds: 45), (_) {
      if (!paused && mounted) {
        _step();
        setState(() {});
      }
    });
  }

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  int at(int x, int y) => cells[y * w + x];
  void put(int x, int y, int value) { if (x >= 0 && x < w && y >= 0 && y < h) cells[y * w + x] = value; }
  bool free(int x, int y) => x >= 0 && x < w && y >= 0 && y < h && at(x, y) == empty;

  void _step() {
    frame++;
    for (int y = h - 2; y >= 0; y--) {
      final reverse = frame.isEven;
      for (int n = 0; n < w; n++) {
        final x = reverse ? w - 1 - n : n;
        final v = at(x, y);
        if (v == sand) {
          if (free(x, y + 1)) { put(x, y + 1, sand); put(x, y, empty); }
          else {
            final d = random.nextBool() ? -1 : 1;
            if (free(x + d, y + 1)) { put(x + d, y + 1, sand); put(x, y, empty); }
            else if (free(x - d, y + 1)) { put(x - d, y + 1, sand); put(x, y, empty); }
          }
        } else if (v == water) {
          if (free(x, y + 1)) { put(x, y + 1, water); put(x, y, empty); }
          else {
            final d = random.nextBool() ? -1 : 1;
            if (free(x + d, y + 1) || free(x - d, y + 1)) {
              final nx = free(x + d, y + 1) ? x + d : x - d;
              put(nx, y + 1, water); put(x, y, empty);
            } else if (free(x + d, y) || free(x - d, y)) {
              final nx = free(x + d, y) ? x + d : x - d;
              put(nx, y, water); put(x, y, empty);
            }
          }
        } else if (v == fire) {
          if (random.nextInt(7) == 0) put(x, y, empty);
          for (int dy = -1; dy <= 1; dy++) {
            for (int dx = -1; dx <= 1; dx++) {
              final nx = x + dx, ny = y + dy;
              if (nx < 0 || nx >= w || ny < 0 || ny >= h) continue;
              if (at(nx, ny) == wood && random.nextInt(5) == 0) { put(nx, ny, fire); }
              if (at(nx, ny) == water && random.nextInt(4) == 0) { put(nx, ny, empty); }
            }
          }
          if (free(x, y - 1) && random.nextBool()) { put(x, y - 1, fire); }
        }
      }
    }
  }

  void _paintAt(Offset local, Size size) {
    final cw = size.width / w, ch = size.height / h;
    final cx = (local.dx / cw).floor(), cy = (local.dy / ch).floor();
    final material = erase ? empty : selected;
    final radius = selected == stone || selected == wood ? 2 : 3;
    for (int dy = -radius; dy <= radius; dy++) {
      for (int dx = -radius; dx <= radius; dx++) {
        if (dx * dx + dy * dy > radius * radius + 1) continue;
        final x = cx + dx, y = cy + dy;
        if (x >= 0 && x < w && y >= 0 && y < h) put(x, y, material);
      }
    }
    setState(() {});
  }

  void _clear() => setState(() { cells.fillRange(0, cells.length, empty); });
  Color _color(int v) => switch (v) {
    sand => const Color(0xFFE7B85B),
    water => const Color(0xFF4C9FE8),
    stone => const Color(0xFF858D9B),
    wood => const Color(0xFF9A603B),
    fire => const Color(0xFFFF713D),
    _ => Colors.transparent,
  };

  @override
  Widget build(BuildContext context) {
    final tools = [(sand, 'Песок', Icons.grain), (water, 'Вода', Icons.water_drop), (stone, 'Камень', Icons.landscape), (wood, 'Дерево', Icons.forest), (fire, 'Огонь', Icons.local_fire_department)];
    return Scaffold(
      appBar: AppBar(
        title: const Text('PIXEL SANDBOX', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4, fontSize: 17)),
        actions: [
          IconButton(tooltip: paused ? 'Продолжить' : 'Пауза', onPressed: () => setState(() => paused = !paused), icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded)),
          IconButton(tooltip: 'Очистить', onPressed: _clear, icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14, 4, 14, 12), child: Row(children: [
          const Icon(Icons.circle, color: Color(0xFF9BE36D), size: 9),
          const SizedBox(width: 8),
          Text(paused ? 'СИМУЛЯЦИЯ ОСТАНОВЛЕНА' : 'ФИЗИЧЕСКАЯ СИМУЛЯЦИЯ', style: const TextStyle(fontSize: 10, letterSpacing: 1.2, color: Color(0xFF9BA5B5), fontWeight: FontWeight.bold)),
          const Spacer(),
          Text('100 × 150 px', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: .45))),
        ])),
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ClipRRect(borderRadius: BorderRadius.circular(12), child: LayoutBuilder(builder: (context, box) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) => _paintAt(d.localPosition, box.biggest),
              onPanUpdate: (d) => _paintAt(d.localPosition, box.biggest),
              onTapDown: (d) => _paintAt(d.localPosition, box.biggest),
              child: CustomPaint(size: Size.infinite, painter: _PixelPainter(cells, w, h, _color)),
            );
          })),
        )),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(color: const Color(0xFF1A202B), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: .06))),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final t in tools)
              _ToolButton(label: t.$2, icon: t.$3, color: _color(t.$1), selected: selected == t.$1 && !erase, onTap: () => setState(() { selected = t.$1; erase = false; })),
            _ToolButton(label: 'Стереть', icon: Icons.auto_fix_high, color: Colors.white70, selected: erase, onTap: () => setState(() => erase = true)),
          ]),
        ),
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('Касайся поля и рисуй материалы • Наблюдай за физикой', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: .38)))),
      ])),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.label, required this.icon, required this.color, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12), onTap: onTap,
    child: Container(width: 53, padding: const EdgeInsets.symmetric(vertical: 7), decoration: BoxDecoration(color: selected ? const Color(0xFF303A2B) : Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: selected ? const Color(0xFF9BE36D).withValues(alpha: .65) : Colors.transparent)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 19, color: color), const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 8, color: selected ? Colors.white : Colors.white60, fontWeight: selected ? FontWeight.bold : FontWeight.normal))])),
  );
}

class _PixelPainter extends CustomPainter {
  _PixelPainter(this.cells, this.w, this.h, this.color);
  final List<int> cells;
  final int w, h;
  final Color Function(int) color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFF171D27), BlendMode.src);
    final paint = Paint()..isAntiAlias = false;
    final cw = size.width / w, ch = size.height / h;
    final grid = Paint()..color = const Color(0xFF222A36)..strokeWidth = .35;
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final v = cells[y * w + x];
        if (v != 0) {
          paint.color = color(v);
          canvas.drawRect(Rect.fromLTWH(x * cw, y * ch, cw + .35, ch + .35), paint);
        }
      }
    }
    for (int x = 0; x <= w; x += 10) canvas.drawLine(Offset(x * cw, 0), Offset(x * cw, size.height), grid);
    for (int y = 0; y <= h; y += 10) canvas.drawLine(Offset(0, y * ch), Offset(size.width, y * ch), grid);
  }
  @override
  bool shouldRepaint(covariant _PixelPainter old) => true;
}
