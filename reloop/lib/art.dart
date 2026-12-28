import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'art_data.dart';

/// Semua ilustrasi diuraikan sekali saat aplikasi dibuka, jadi tidak ada gambar yang berkedip.
final _art = <String, PictureInfo>{};

Future<void> loadArt() async {
  if (_art.isNotEmpty) return;
  await Future.wait(artData.entries.map((e) async => _art[e.key] = await vg.loadPicture(SvgStringLoader(e.value), null)));
}

class Art extends StatelessWidget {
  const Art(this.name, {super.key, this.size = 34, this.color});
  final String name;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _ArtPainter(name, color));
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.name, this.color);
  final String name;
  final Color? color;
  @override
  void paint(Canvas canvas, Size size) {
    final info = _art[name]!;
    canvas.scale(size.width / info.size.width);
    if (color != null) canvas.saveLayer(Offset.zero & info.size, Paint()..colorFilter = ColorFilter.mode(color!, BlendMode.srcIn));
    canvas.drawPicture(info.picture);
    if (color != null) canvas.restore();
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.name != name || old.color != color;
}

// ---------- Alat bantu animasi. Waktu dalam detik.
const glide = Cubic(.22, 1, .36, 1);
const _up = Cubic(.15, .7, .4, 1), _down = Cubic(.6, 0, .85, .35);

typedef Key = (double, double);

/// Nilai di antara titik-titik [waktu 0..1, nilai].
double kf(double p, List<Key> keys, [Curve curve = Curves.easeInOut]) {
  if (p <= keys.first.$1) return keys.first.$2;
  for (var i = 1; i < keys.length; i++) {
    final (t0, v0) = keys[i - 1];
    final (t1, v1) = keys[i];
    if (p < t1) return v0 + (v1 - v0) * curve.transform((p - t0) / (t1 - t0));
  }
  return keys.last.$2;
}

double _once(double t, double delay, double d) => ((t - delay) / d).clamp(0, 1);
double _loop(double t, double delay, double d) => t < delay ? 0 : ((t - delay) / d) % 1;
double _repeat(double t, double delay, double d, int n) => t < delay || t > delay + d * n ? 0 : ((t - delay) / d) % 1;

double _jump(double p) {
  if (p < .16) return 0;
  if (p < .36) return -36 * _up.transform((p - .16) / .2);
  if (p < .54) return -36 * (1 - _down.transform((p - .36) / .18));
  if (p < .67) return -9 * _up.transform((p - .54) / .13);
  if (p < .79) return -9 * (1 - _down.transform((p - .67) / .12));
  return 0;
}

const _squashX = [(0.0, 1.0), (.14, 1.14), (.24, .9), (.37, 1.01), (.51, .94), (.59, 1.13), (.7, .97), (.82, 1.04), (.91, .99), (1.0, 1.0)];
const _squashY = [(0.0, 1.0), (.14, .82), (.24, 1.13), (.37, .99), (.51, 1.08), (.59, .85), (.7, 1.04), (.82, .96), (.91, 1.01), (1.0, 1.0)];
const _shadow = [(0.0, 1.0), (.16, 1.0), (.36, .55), (.54, 1.0), (.67, .86), (.79, 1.0)];

void _pivot(Canvas c, double x, double y, {double turn = 0, double sx = 1, double sy = 1, double dx = 0, double dy = 0}) {
  c.translate(x + dx, y + dy);
  c.rotate(turn * pi / 180);
  c.scale(sx, sy);
  c.translate(-x, -y);
}

void _pic(Canvas c, String name, {double opacity = 1}) {
  if (opacity <= 0) return;
  if (opacity < 1) c.saveLayer(null, Paint()..color = Colors.black.withValues(alpha: opacity));
  c.drawPicture(_art[name]!.picture);
  if (opacity < 1) c.restore();
}

/// Posisi badan maskot pada satu saat. Koordinatnya 100x112.
class Pose {
  const Pose({this.dy = 0, this.lean = 0, this.sx = 1, this.sy = 1, this.left = 0, this.right = 0, this.rightDx = 0, this.face = Offset.zero, this.blink = 1, this.shadow = 0, this.happy = false, this.armsUp = false, this.reach = false});
  final double dy, lean, sx, sy, left, right, rightDx, blink, shadow;
  final Offset face;
  final bool happy, armsUp, reach;

  void paint(Canvas c, Color shadowColor) {
    if (shadow > 0) {
      c.drawOval(Rect.fromCenter(center: const Offset(50, 112), width: 64 * shadow, height: 6), Paint()..color = shadowColor.withValues(alpha: .14));
    }
    c.save();
    c.translate(0, dy);
    _pivot(c, 50, 109, turn: lean);
    _pivot(c, 50, 109, sx: sx, sy: sy);
    c.save();
    _pivot(c, 20, 62, turn: left);
    _pic(c, armsUp ? 'm_upL' : 'm_armL');
    c.restore();
    c.save();
    _pivot(c, 80, 62, turn: right, dx: rightDx);
    _pic(c, reach ? 'm_reach' : armsUp ? 'm_upR' : 'm_armR');
    c.restore();
    _pic(c, 'm_body');
    c.translate(face.dx, face.dy);
    if (happy) {
      _pic(c, 'm_happy');
    } else {
      _pic(c, 'm_mouth');
      _pivot(c, 50, 43.5, sy: blink);
      _pic(c, 'm_eyes');
    }
    c.restore();
  }
}

Pose _idle(double t) {
  final rise = _once(t, .1, .95), land = _once(t, .62, .7), breathe = kf(_loop(t, 1.32, 3.2), const [(0, 0), (.5, .03), (1, 0)]);
  final sway = _loop(t, 1.3, 6.4), wave = _loop(t, 1.4, 6.4);
  return Pose(
    dy: rise < .55 ? 96 - 105 * _up.transform(rise / .55) : rise < .78 ? -9 * (1 - _down.transform((rise - .55) / .23)) : 0,
    lean: kf(sway, const [(0, 0), (.22, -2.5), (.46, 1), (.62, 4), (.84, 4), (1, 0)]),
    sx: kf(land, const [(0, 1), (.3, 1.09), (.62, .97), (1, 1)]) + breathe,
    sy: kf(land, const [(0, 1), (.3, .9), (.62, 1.035), (1, 1)]) - breathe,
    face: Offset(kf(sway, const [(0, 0), (.08, 0), (.18, -3), (.34, -3), (.48, 0), (.58, 4), (.86, 4), (1, 0)]),
        kf(sway, const [(0, 0), (.08, 0), (.18, 1), (.34, 1), (.48, 0), (.58, -1), (.86, -1), (1, 0)])),
    blink: kf(_loop(t, 1, 4.1), const [(0, 1), (.46, 1), (.5, .12), (.54, 1), (.93, 1), (.965, .12), (1, 1)]),
    left: kf(_loop(t, 1.5, 3.2), const [(0, 0), (.5, 14), (1, 0)]),
    right: kf(wave, const [(0, 0), (.5, 0), (.57, -34), (.64, 6), (.71, -32), (.78, 4), (.86, -24), (.96, 0), (1, 0)]),
  );
}

Pose _cheer(double t) {
  final p = _once(t, .25, 1.6), breathe = kf(_repeat(t, 1.85, 1.9, 2), const [(0, 0), (.5, .025), (1, 0)]);
  double arm(double delay, double waveDelay) =>
      kf(_once(t, delay, 1.6), const [(0, 0), (.14, -75), (.32, 20), (.46, 6), (.6, -48), (.75, 12), (.88, -5), (1, 0)]) +
      kf(_repeat(t, waveDelay, .95, 4), const [(0, 0), (.5, -22), (1, 0)]);
  return Pose(
    happy: true, armsUp: true, dy: _jump(p), shadow: kf(p, _shadow),
    sx: kf(p, _squashX) + breathe, sy: kf(p, _squashY) - breathe,
    lean: kf(_repeat(t, 1.85, 3.8, 1), const [(0, 0), (.25, 3), (.75, -3), (1, 0)]),
    face: Offset(0, kf(_once(t, .31, 1.6), const [(0, 0), (.14, 5), (.3, -5), (.59, 5), (.74, -1), (1, 0)])),
    left: arm(.33, 1.93), right: -arm(.37, 2.05),
  );
}

/// Menggambar ulang tiap frame dengan waktu berjalan. Diam di [rest] kalau animasi HP dimatikan.
class Clock extends StatefulWidget {
  const Clock({super.key, required this.rest, required this.builder});
  final double rest;
  final CustomPainter Function(ValueNotifier<double> time) builder;
  @override
  State<Clock> createState() => _ClockState();
}

class _ClockState extends State<Clock> with SingleTickerProviderStateMixin {
  late final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((d) => _time.value = d.inMicroseconds / 1e6);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
      _time.value = widget.rest;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: widget.builder(_time)));
}

class Mascot extends StatelessWidget {
  const Mascot({super.key, this.width = 84, this.cheer = false, this.still = false});
  final double width;
  final bool cheer, still;
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      width: width,
      height: width * 1.12,
      child: still
          ? CustomPaint(painter: _MascotPainter((_) => const Pose(), color, null))
          : Clock(rest: 1.2, builder: (t) => _MascotPainter(cheer ? _cheer : _idle, color, t)),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter(this.pose, this.color, this.time) : super(repaint: time);
  final Pose Function(double) pose;
  final Color color;
  final ValueNotifier<double>? time;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    pose(time?.value ?? 0).paint(canvas, color);
  }

  @override
  bool shouldRepaint(_MascotPainter old) => old.color != color || old.pose != pose;
}

// ---------- Adegan penukaran, satu untuk tiap hadiah
class RedeemScene extends StatelessWidget {
  const RedeemScene(this.id, {super.key});
  final String id;
  static const labels = {
    'pulsa': 'Maskot mengisi pulsa di HP',
    'listrik': 'Maskot mengisi token di meteran rumah sampai lampunya menyala',
    'saldo': 'Maskot memasukkan koin ke dompet',
    'sembako': 'Maskot memasukkan belanjaan ke keranjang',
  };
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      image: true,
      label: labels[id],
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 270),
        child: AspectRatio(aspectRatio: 220 / 144, child: Clock(rest: 60, builder: (t) => _ScenePainter(id, color, t))),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.id, this.color, this.time) : super(repaint: time);
  final String id;
  final Color color;
  final ValueNotifier<double> time;
  static const _done = 2.55;

  @override
  void paint(Canvas c, Size size) {
    final t = time.value;
    c.scale(size.width / 220);
    c.translate(-26, 8);
    switch (id) {
      case 'pulsa':
        _pulsa(c, t);
      case 'listrik':
        _listrik(c, t);
      case 'saldo':
        for (var i = 0; i < 3; i++) {
          _fly(c, t, i, 's_coin', 62, 92);
        }
        _catch(c, t, 's_wallet');
      default:
        for (var i = 0; i < 3; i++) {
          _fly(c, t, i, 's_item$i', 62, 61);
        }
        _catch(c, t, 's_basket');
    }
    c.save();
    c.translate(34, 29);
    c.scale(.95);
    _worker(t).paint(c, color);
    c.restore();
  }

  double _beat(int i) => .65 + i * .4;

  /// Batang yang tumbuh dari bawah saat ketukan ke-i.
  void _bar(Canvas c, double t, int i, Rect r, double radius) {
    final p = _once(t, _beat(i), .35), g = glide.transform(p);
    if (p <= 0) return;
    final h = r.height * (.1 + .9 * g);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.bottom - h, r.width, h), Radius.circular(radius)),
        Paint()..color = const Color(0xFFFF9F43).withValues(alpha: g.clamp(0, 1)));
  }

  void _pulsa(Canvas c, double t) {
    final buzz = _once(t, 2.45, .5);
    c.save();
    _pivot(c, 162, 82, turn: buzz == 0 || buzz == 1 ? 0 : sin(buzz * pi * 6) * 3.5);
    _pic(c, 's_phone');
    for (var i = 0; i < 4; i++) {
      final h = 12.0 + i * 10;
      _bar(c, t, i, Rect.fromLTWH(146 + i * 8.5, 108 - h, 6.5, h), 2);
    }
    c.restore();
    for (var i = 0; i < 2; i++) {
      final p = Curves.easeOut.transform(_once(t, 2.45 + i * .15, .7));
      c.save();
      c.translate(0, 8 * (1 - p));
      _pic(c, 's_wave${i + 1}', opacity: p);
      c.restore();
    }
    final d = glide.transform(_once(t, 2.4, .5));
    c.save();
    _pivot(c, 190, 40, sx: .3 + .7 * d, sy: .3 + .7 * d);
    _pic(c, 's_done', opacity: d.clamp(0, 1));
    c.restore();
  }

  void _listrik(Canvas c, double t) {
    final light = kf(_once(t, 2.48, .5), const [(0, 0), (.25, .8), (.4, .15), (1, 1)], Curves.linear);
    _pic(c, 's_house');
    final wire = Path()..moveTo(170, 104)..lineTo(182, 104)..lineTo(182, 96);
    final m = wire.computeMetrics().first, w = Curves.easeInOut.transform(_once(t, 2.2, .3));
    if (w > 0) {
      c.drawPath(m.extractPath(0, m.length * w), Paint()
        ..color = const Color(0xFFFF9F43)..style = PaintingStyle.stroke..strokeWidth = 3.5..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    }
    _pic(c, 's_glow', opacity: light);
    _pic(c, 's_window');
    _pic(c, 's_lit', opacity: light);
    _pic(c, 's_front');
    for (var i = 0; i < 4; i++) {
      _bar(c, t, i, Rect.fromLTWH(136.5 + i * 6.8, 64, 4.5, 9), 1);
    }
    const pressed = {(0, 0): 0, (0, 1): 1, (2, 1): 3, (1, 2): 2};
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        final i = pressed[(col, row)], p = i == null ? 0.0 : kf(_once(t, _beat(i) - .06, .32), const [(0, 0), (.45, 1), (1, 0)]);
        c.drawCircle(Offset(139.0 + col * 10, 84.0 + row * 10), 3.5 * (1 - .25 * p),
            Paint()..color = Color.lerp(const Color(0xFF9DB2FF), const Color(0xFFFF9F43), p)!);
      }
    }
  }

  void _fly(Canvas c, double t, int i, String pic, double from, double peak) {
    final p = _once(t, _beat(i), .62);
    if (p <= 0) return;
    const rise = Cubic(.2, .6, .5, 1), fall = Cubic(.5, 0, .85, .5);
    final dy = p < .48 ? -26 - (peak - 26) * rise.transform(p / .48) : -peak * (1 - fall.transform((p - .48) / .52));
    c.save();
    c.translate(-from * (1 - p), dy);
    _pic(c, pic, opacity: (p / .12).clamp(0, 1));
    c.restore();
  }

  void _catch(Canvas c, double t, String pic) {
    final p = _repeat(t, 1.2, .4, 3);
    c.save();
    _pivot(c, 181, 131, sx: kf(p, const [(0, 1), (.35, 1.05), (.7, .985), (1, 1)]), sy: kf(p, const [(0, 1), (.35, .93), (.7, 1.02), (1, 1)]));
    _pic(c, pic);
    c.restore();
  }

  Pose _worker(double t) {
    final p = _once(t, _done, 1.4), throwing = id == 'saldo' || id == 'sembako', arm = _once(t, .35, 3.6);
    final breathe = kf(_loop(t, _done + 1.4, 3.2), const [(0, 0), (.5, .03), (1, 0)]);
    final happy = t > _done + .1;
    return Pose(
      happy: happy, armsUp: true, reach: true, dy: _jump(p), shadow: kf(p, _shadow),
      sx: kf(p, _squashX) + breathe, sy: kf(p, _squashY) - breathe,
      lean: kf(_once(t, .3, 2.4), const [(0, 0), (.14, 4), (.84, 4), (1, 0)]),
      left: kf(_once(t, .3, 2.4), const [(0, -55), (.4, -40), (.84, -55), (1, 0)]),
      right: kf(arm, throwing
          ? const [(0, 22), (.09, -72), (.14, 16), (.2, -72), (.25, 16), (.31, -72), (.45, -8), (.64, 32), (.74, -92), (.85, -58), (.93, -74), (1, -70)]
          : const [(0, -45), (.08, -17), (.135, -24), (.195, 1), (.25, -6), (.305, 18), (.36, -4), (.415, 1), (.5, -12), (.64, 32), (.74, -92), (.85, -58), (.93, -74), (1, -70)]),
      rightDx: throwing ? 0 : kf(arm, const [(0, 0), (.08, 0), (.135, -3), (.195, 0), (.25, -3), (.305, 0), (.36, -2), (.415, 9), (.5, 0)]),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.id != id || old.color != color;
}
