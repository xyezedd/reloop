import 'package:flutter/material.dart';

import 'art.dart';
import 'sheets.dart';
import 'state.dart';
import 'ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context);
    return PageFrame(title: 'Halo, ${state.firstName}', avatar: true, children: [
      Greeting(text: questions[DateTime.now().weekday - 1], onTap: state.startDeposit),
      const _Balance(),
      Heading('Bank sampah terdekat', action: 'Lihat peta', onTap: () => state.go(Screen.lokasi)),
      CardList([
        for (final b in banks.take(2))
          Line(lead: const Picture('pin', Color(0xFF5B7CFF)), title: b.name, sub: BankStatus(b), end: Art('i_next', size: 20, color: Pal.of(context).inkSoft), onTap: () => openSheet(context, BankSheet(b))),
      ]),
      const Heading('Poin per barang'),
      CardList([
        for (final i in items)
          Line(lead: Picture(i.icon, i.color), title: i.name, sub: i.info == null ? null : Text(i.info!, style: muted(context)), end: Points('${i.points}')),
      ]),
    ]);
  }
}

/// Maskot yang muncul dari balik kartu di bawahnya, dengan balon chat.
class Greeting extends StatelessWidget {
  const Greeting({super.key, required this.text, this.onTap, this.width = 78, this.lift = 26, this.color});
  final String text;
  final VoidCallback? onTap;
  final double width, lift;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    const radius = BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4));
    final bubble = Material(
      color: color ?? p.card, borderRadius: radius, clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Align(widthFactor: 1, heightFactor: 1, alignment: Alignment.centerLeft, child: Text(text, style: TextStyle(color: p.ink, fontSize: 15, height: 1.35, fontWeight: FontWeight.w600))),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 28, top: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        // Kakinya sedikit tertutup kartu.
        SizedBox(width: width, height: width * 1.12 - 8, child: OverflowBox(alignment: Alignment.topCenter, maxHeight: width * 1.12, child: ExcludeSemantics(child: Mascot(width: width)))),
        const SizedBox(width: 14),
        Flexible(
          child: Padding(
            padding: EdgeInsets.only(bottom: lift),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: calm(context) ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 1150),
              curve: const Interval(.52, 1, curve: glide),
              builder: (_, v, child) => Opacity(opacity: v.clamp(0, 1), child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: Transform.scale(scale: .7 + .3 * v, alignment: Alignment.bottomLeft, child: child))),
              child: bubble,
            ),
          ),
        ),
      ]),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance();
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), next = nextReward(state.account.points);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Pal.of(context).hero, borderRadius: BorderRadius.circular(28)),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Poin kamu'),
          const PointCount(),
          const SizedBox(height: 14),
          const RewardTrack(),
          const SizedBox(height: 12),
          if (next == null)
            const Text('Semua hadiah sudah bisa kamu tukar')
          else
            Wrap(alignment: WrapAlignment.spaceBetween, spacing: 12, runSpacing: 2, children: [
              Text(next.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${fmt(next.cost - state.account.points)} poin lagi', style: const TextStyle(color: Pal.peach, fontWeight: FontWeight.w600)),
            ]),
          const SizedBox(height: 16),
          Row(spacing: 10, children: [
            Expanded(child: Btn('Setor barang', kind: BtnKind.orange, onTap: state.startDeposit)),
            Expanded(child: Btn('Tukar poin', kind: BtnKind.ghost, onTap: () => state.go(Screen.tukar))),
          ]),
        ]),
      ),
    );
  }
}

/// Jalur hadiah: terbuka, target berikutnya dengan cincin progres, lalu yang terkunci.
class RewardTrack extends StatelessWidget {
  const RewardTrack({super.key});
  @override
  Widget build(BuildContext context) {
    final points = App.of(context).account.points, next = nextReward(points), p = Pal.of(context);
    return Semantics(
      label: rewards.map((r) => '${r.name}, ${fmt(r.cost)} poin, ${points >= r.cost ? 'terbuka' : 'terkunci'}').join('; '),
      excludeSemantics: true,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, r) in rewards.indexed) ...[
          if (i > 0)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 31.5),
                child: Container(height: 5, decoration: BoxDecoration(color: points >= r.cost ? Pal.orange : p.heroDim, borderRadius: BorderRadius.circular(3))),
              ),
            ),
          SizedBox(
            width: 56,
            child: Column(children: [
              const SizedBox(height: 10),
              _node(r, points, r == next, p),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(fmt(r.cost), style: TextStyle(fontSize: 13, height: 1.3, color: r == next ? Pal.peach : points >= r.cost ? Colors.white : const Color(0xFFC3CDFF), fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _node(Reward r, int points, bool isNext, Pal p) {
    final got = points >= r.cost;
    if (isNext) {
      return TweenAnimationBuilder<double>(
        key: ValueKey(r.id),
        tween: Tween(begin: 0, end: rewardPart(points)),
        duration: const Duration(milliseconds: 900),
        curve: glide,
        builder: (_, v, child) => CustomPaint(painter: _Ring(v, p.heroDim), child: child),
        child: SizedBox(
          width: 48, height: 48,
          child: Center(child: Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: Art(r.icon, size: 28))),
        ),
      );
    }
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: 48, height: 48, alignment: Alignment.center,
        decoration: BoxDecoration(color: got ? Colors.white : Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)),
        child: got ? Art(r.icon) : Opacity(opacity: .75, child: ColorFiltered(colorFilter: const ColorFilter.matrix([.35, 1.2, .12, 0, 20, .35, 1.2, .12, 0, 24, .35, 1.2, .12, 0, 40, 0, 0, 0, .8, 0]), child: Art(r.icon))),
      ),
      Positioned(
        right: -8, top: -10,
        child: Container(
          width: 23, height: 23, alignment: Alignment.center,
          decoration: BoxDecoration(color: got ? Pal.orange : p.heroDim, shape: BoxShape.circle, border: Border.all(color: p.hero, width: 3, strokeAlign: BorderSide.strokeAlignInside)),
          child: Icon(got ? Icons.check_rounded : Icons.lock_rounded, size: got ? 14 : 10, color: got ? Pal.onOrange : Colors.white),
        ),
      ),
    ]);
  }
}

class _Ring extends CustomPainter {
  _Ring(this.value, this.track);
  final double value;
  final Color track;
  @override
  void paint(Canvas c, Size s) {
    const r = Radius.circular(15);
    final path = Path()
      ..moveTo(24, 0)..lineTo(33, 0)..arcToPoint(const Offset(48, 15), radius: r)..lineTo(48, 33)..arcToPoint(const Offset(33, 48), radius: r)
      ..lineTo(15, 48)..arcToPoint(const Offset(0, 33), radius: r)..lineTo(0, 15)..arcToPoint(const Offset(15, 0), radius: r)..close();
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round;
    c.drawPath(path, paint..color = track);
    final m = path.computeMetrics().first;
    if (value > 0) c.drawPath(m.extractPath(0, m.length * value), paint..color = Pal.orange);
  }

  @override
  bool shouldRepaint(_Ring old) => old.value != value || old.track != track;
}
