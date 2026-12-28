import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'art.dart';
import 'state.dart';

/// Warna reLoop untuk mode terang dan gelap.
class Pal {
  const Pal({required this.main, required this.mainText, required this.mainSoft, required this.hero, required this.heroDim, required this.orangeSoft, required this.open, required this.red, required this.bg, required this.card, required this.line, required this.ink, required this.inkSoft, required this.off, required this.land, required this.road, required this.water, required this.park, required this.mapBg});
  final Color main, mainText, mainSoft, hero, heroDim, orangeSoft, open, red, bg, card, line, ink, inkSoft, off, land, road, water, park, mapBg;
  static const orange = Color(0xFFFF9F43), onOrange = Color(0xFF331A00), peach = Color(0xFFFFD3A6), sky = Color(0xFFDBE2FF);

  static const light = Pal(
    main: Color(0xFF1F45E0), mainText: Color(0xFF1F45E0), mainSoft: Color(0xFFDFE5FF), hero: Color(0xFF1F45E0), heroDim: Color(0xFF4A69EC),
    orangeSoft: Color(0xFFFFE9D2), open: Color(0xFF0F6B4F), red: Color(0xFFB3261E), bg: Color(0xFFF3F5FB), card: Color(0xFFFFFFFF),
    line: Color(0xFFE3E7F2), ink: Color(0xFF161B2E), inkSoft: Color(0xFF565D75), off: Color(0xFFDDE1EC),
    land: Color(0xFFE6E9F3), road: Color(0xFFFFFFFF), water: Color(0xFFBCD3FF), park: Color(0xFFCFE3D8), mapBg: Color(0xFFFFFFFF),
  );
  static const dark = Pal(
    main: Color(0xFF3D5CFF), mainText: Color(0xFFB3C0FF), mainSoft: Color(0xFF26315F), hero: Color(0xFF2439A8), heroDim: Color(0xFF4A5DC4),
    orangeSoft: Color(0xFF452F1B), open: Color(0xFF7FD8B6), red: Color(0xFFFFB0A8), bg: Color(0xFF10131F), card: Color(0xFF1B2030),
    line: Color(0xFF2D3448), ink: Color(0xFFEEF0F8), inkSoft: Color(0xFFA9B0C6), off: Color(0xFF333A50),
    land: Color(0xFF1B2030), road: Color(0xFF363E55), water: Color(0xFF203666), park: Color(0xFF23382F), mapBg: Color(0xFF10131F),
  );
  static Pal of(BuildContext c) => Theme.of(c).brightness == Brightness.dark ? dark : light;
}

ThemeData reloopTheme(Brightness b) {
  final p = b == Brightness.dark ? Pal.dark : Pal.light;
  final scheme = ColorScheme.fromSeed(seedColor: p.main, brightness: b).copyWith(primary: p.main, onPrimary: Colors.white, surface: p.bg, onSurface: p.ink, onSurfaceVariant: p.inkSoft, error: p.red);
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Jakarta',
    scaffoldBackgroundColor: p.bg,
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: p.ink, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500, letterSpacing: 0),
      bodyMedium: TextStyle(color: p.ink, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500, letterSpacing: 0),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.mainText, selectionHandleColor: p.mainText),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: b == Brightness.dark ? p.off.withValues(alpha: .35) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), errorMaxLines: 3,
      enabledBorder: border(p.inkSoft, 1.2), focusedBorder: border(p.mainText, 2.5), errorBorder: border(p.red, 1.2), focusedErrorBorder: border(p.red, 2.5),
      errorStyle: TextStyle(color: p.red, fontSize: 14, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating, backgroundColor: p.ink, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentTextStyle: TextStyle(fontFamily: 'Jakarta', color: p.bg, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
    ),
  );
}

TextStyle muted(BuildContext c) => TextStyle(color: Pal.of(c).inkSoft, fontSize: 14, height: 1.45, fontWeight: FontWeight.w500);
const h2 = TextStyle(fontSize: 18, height: 1.33, fontWeight: FontWeight.w700, letterSpacing: -.18);
const tabular = [FontFeature.tabularFigures()];

bool calm(BuildContext c) => MediaQuery.disableAnimationsOf(c);

void toast(BuildContext context, String text) {
  final nav = App.of(context).tab != null;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text), margin: EdgeInsets.fromLTRB(16, 0, 16, (nav ? 104 : 16) + MediaQuery.viewPaddingOf(context).bottom)));
}

enum BtnKind { fill, tonal, orange, ghost, text, demo }

class Btn extends StatelessWidget {
  const Btn(this.label, {super.key, required this.onTap, this.kind = BtnKind.fill, this.semantics});
  final String label;
  final VoidCallback? onTap;
  final BtnKind kind;
  final String? semantics;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context), off = onTap == null;
    final (bg, fg) = switch (kind) {
      _ when off => (p.off, p.inkSoft),
      BtnKind.fill => (p.main, Colors.white),
      BtnKind.tonal => (p.mainSoft, p.mainText),
      BtnKind.orange => (Pal.orange, Pal.onOrange),
      BtnKind.ghost => (Colors.white.withValues(alpha: .16), Colors.white),
      BtnKind.text => (Colors.transparent, p.mainText),
      BtnKind.demo => (Colors.transparent, p.inkSoft),
    };
    final small = kind == BtnKind.text;
    Widget body = Material(
      color: bg,
      borderRadius: BorderRadius.circular(26),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: small ? 48 : 52),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: small ? 12 : 22, vertical: 10),
            child: Center(widthFactor: 1, heightFactor: 1, child: Text(label, textAlign: TextAlign.center, style: TextStyle(color: fg, fontSize: 15, height: 1.35, fontWeight: FontWeight.w700))),
          ),
        ),
      ),
    );
    if (kind == BtnKind.demo) body = CustomPaint(foregroundPainter: _Dashed(p.inkSoft, 26), child: body);
    return Semantics(button: true, enabled: !off, label: semantics, excludeSemantics: semantics != null, onTap: semantics == null ? null : onTap, child: body);
  }
}

class _Dashed extends CustomPainter {
  _Dashed(this.color, this.radius);
  final Color color;
  final double radius;
  @override
  void paint(Canvas c, Size s) {
    final path = Path()..addRRect(RRect.fromRectAndRadius((Offset.zero & s).deflate(.75), Radius.circular(min(radius, s.height / 2))));
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        c.drawPath(m.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => old.color != color;
}

class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => CustomPaint(
      painter: _Dashed(Pal.of(context).inkSoft, 14), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: child));
}

class RoundIcon extends StatelessWidget {
  const RoundIcon(this.icon, this.label, this.onTap, {super.key, this.color});
  final String icon, label;
  final VoidCallback onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) => IconButton(
      onPressed: onTap, tooltip: label, constraints: const BoxConstraints.tightFor(width: 48, height: 48), icon: Art('i_$icon', size: 24, color: color ?? Pal.of(context).inkSoft));
}

class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key, this.color});
  final Color? color;
  @override
  Widget build(BuildContext context) => RoundIcon('theme', 'Ganti tema terang atau gelap', () => App.of(context).toggleTheme(Theme.of(context).brightness), color: color);
}

/// Kartu putih berisi baris-baris dengan garis tipis di antaranya.
class CardList extends StatelessWidget {
  const CardList(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, c) in children.indexed) ...[if (i > 0) Divider(height: 1, thickness: 1, color: p.line), c],
      ]),
    );
  }
}

/// Satu baris: gambar, judul dengan keterangan, dan isi di kanan.
class Line extends StatelessWidget {
  const Line({super.key, this.lead, required this.title, this.sub, this.end, this.onTap, this.selected = false, this.disabled = false, this.titleColor, this.labelFirst = false, this.toggled, this.gap = 12});
  final Widget? lead, sub, end;
  final String title;
  final VoidCallback? onTap;
  final bool selected, disabled, labelFirst;
  final bool? toggled;
  final double gap;
  final Color? titleColor;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final head = Text(title, style: TextStyle(color: disabled ? p.inkSoft : titleColor, height: 1.35, fontWeight: FontWeight.w600));
    return Semantics(
      container: true, button: onTap != null && toggled == null, enabled: !disabled, selected: selected ? true : null, toggled: toggled,
      child: Ink(
        color: selected ? p.mainSoft : null,
        child: InkWell(
          onTap: disabled ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(children: [
                if (lead != null) ...[lead!, const SizedBox(width: 14)],
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: labelFirst ? [?sub, head] : [head, ?sub])),
                if (end != null) ...[SizedBox(width: gap), end!],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class Picture extends StatelessWidget {
  const Picture(this.art, this.color, {super.key, this.gray = false});
  final String art;
  final Color color;
  final bool gray;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    Widget pic = Art(art);
    if (gray) {
      const r = .2126, g = .7152, b = .0722;
      pic = Opacity(opacity: .55, child: ColorFiltered(colorFilter: const ColorFilter.matrix([r, g, b, 0, 0, r, g, b, 0, 0, r, g, b, 0, 0, 0, 0, 0, 1, 0]), child: pic));
    }
    return Container(
      width: 48, height: 48, alignment: Alignment.center,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: gray ? p.off : Color.lerp(p.card, color, .2)),
      child: pic,
    );
  }
}

class Points extends StatelessWidget {
  const Points(this.text, {super.key, this.size = 16, this.color});
  final String text;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Art('coin', size: size), SizedBox(width: size * .375),
        Text(text, style: TextStyle(fontSize: size, color: color, height: 1.4, fontWeight: FontWeight.w700, fontFeatures: tabular)),
      ]);
}

class BankStatus extends StatelessWidget {
  const BankStatus(this.bank, {super.key, this.distance = true});
  final Bank bank;
  final bool distance;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Text.rich(
      TextSpan(children: [
        if (distance) ...[TextSpan(text: km(bank.km), style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)), const TextSpan(text: ' · ')],
        TextSpan(text: bank.hours, style: TextStyle(color: bank.open ? p.open : p.red, fontWeight: FontWeight.w600)),
      ]),
      style: muted(context),
    );
  }
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.action, this.onTap});
  final String text;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(children: [
            Expanded(child: Semantics(header: true, child: Text(text, style: h2))),
            if (action != null) Transform.translate(offset: const Offset(12, 0), child: Btn(action!, onTap: onTap, kind: BtnKind.text)),
          ]),
        ),
      );
}

class ItemTags extends StatelessWidget {
  const ItemTags(this.list, {super.key, this.count, required this.color});
  final Iterable<Item> list;
  final Cart? count;
  final Color color;
  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: [
        for (final i in list)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Art(i.icon, size: 22), const SizedBox(width: 6),
              Flexible(child: Text(count == null ? i.name : '${count![i.id]} ${i.name}', style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600))),
            ]),
          ),
      ]);
}

/// Melipat dan membuka isinya dengan halus.
class Fold extends StatelessWidget {
  const Fold({super.key, required this.show, required this.child});
  final bool show;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final d = calm(context) ? Duration.zero : const Duration(milliseconds: 400);
    return ExcludeFocus(
      excluding: !show,
      child: ExcludeSemantics(
        excluding: !show,
        child: IgnorePointer(
          ignoring: !show,
          child: ClipRect(
            child: AnimatedAlign(
              duration: d, curve: glide, alignment: Alignment.topCenter, heightFactor: show ? 1 : 0,
              child: AnimatedOpacity(duration: d * .6, opacity: show ? 1 : 0, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar(this.size, {super.key});
  final double size;
  @override
  Widget build(BuildContext context) {
    final bytes = App.of(context).account.photoBytes;
    return ClipOval(child: bytes == null ? Art('avatar', size: size) : Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true, excludeFromSemantics: true));
  }
}

/// Angka poin yang berjalan dari nilai terakhir yang dilihat pengguna.
class PointCount extends StatelessWidget {
  const PointCount({super.key, this.style});
  final TextStyle? style;
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), points = state.account.points;
    return Semantics(
      label: '${fmt(points)} poin',
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: state.shownPoints.toDouble(), end: points.toDouble()),
        duration: calm(context) ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutQuart,
        onEnd: () => state.shownPoints = points,
        builder: (_, v, _) => FittedBox(
          fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
          child: Text(fmt(v.round()), style: const TextStyle(fontSize: 44, height: 1.27, fontWeight: FontWeight.w700, letterSpacing: -1.3, fontFeatures: tabular).merge(style)),
        ),
      ),
    );
  }
}

/// Kerangka halaman: judul yang mengecil saat digulir, isi, dan bilah bawah.
class PageFrame extends StatefulWidget {
  const PageFrame({super.key, required this.title, required this.children, this.step, this.back = false, this.avatar = false, this.bottom, this.background, this.flush = false});
  final String title;
  final List<Widget> children;
  final int? step;
  final bool back, avatar;

  /// Isinya selebar layar, tanpa jarak tepi.
  final bool flush;
  final Widget? bottom;
  final Color? background;
  @override
  State<PageFrame> createState() => _PageFrameState();
}

class _PageFrameState extends State<PageFrame> {
  static const _range = 56.0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Judul tidak boleh berhenti setengah jalan antara besar dan kecil.
  bool _settle(ScrollEndNotification n) {
    final at = _scroll.offset;
    if (n.metrics.axis == Axis.vertical && at > 0 && at < _range && _scroll.position.maxScrollExtent >= _range && !calm(context)) {
      Future.microtask(() {
        if (_scroll.hasClients) _scroll.animateTo(at < _range / 2 ? 0 : _range, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context), state = App.of(context), safe = max(24.0, MediaQuery.viewPaddingOf(context).top), bg = widget.background ?? p.bg;
    final title = Row(mainAxisSize: MainAxisSize.min, children: [
      if (widget.avatar) ...[
        Semantics(
          button: true, label: 'Buka profil', excludeSemantics: true, onTap: () => state.go(Screen.profil),
          child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => state.go(Screen.profil), child: const PhotoAvatar(44)),
        ),
        const SizedBox(width: 12),
      ],
      Flexible(
        child: AnimatedBuilder(
          animation: _scroll,
          builder: (_, _) {
            final at = _scroll.hasClients ? _scroll.offset : 0.0;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Opacity(
                opacity: (1 - at / 28).clamp(0, 1),
                child: Text(widget.step == null ? 'reLoop' : 'Langkah ${widget.step} dari 3', maxLines: 1, overflow: TextOverflow.ellipsis, style: muted(context).copyWith(fontSize: 13, height: 1.38)),
              ),
              Transform.translate(
                offset: Offset(0, -9 * (at / _range).clamp(0, 1)),
                child: Semantics(header: true, child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 20, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -.4))),
              ),
            ]);
          },
        ),
      ),
    ]);

    final bar = AnimatedBuilder(
      animation: _scroll,
      builder: (_, child) {
        final at = _scroll.hasClients ? _scroll.offset : 0.0, o = (at / _range).clamp(0.0, 1.0), glass = ((at - 8) / 32).clamp(0.0, 1.0);
        return Stack(children: [
          if (glass > 0)
            Positioned(
              left: 0, right: 0, top: 0, height: safe + 52,
              child: ClipRect(child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 14 * glass, sigmaY: 14 * glass), child: ColoredBox(color: bg.withValues(alpha: .84 * glass)))),
            ),
          Positioned(
            left: widget.back ? 14 : 16, right: 4, top: safe + 6,
            child: Row(children: [
              if (widget.back) ...[Transform.translate(offset: Offset(0, -5 * o), child: RoundIcon('back', 'Kembali', () => state.go(state.backTarget!))), const SizedBox(width: 10)],
              Expanded(child: Align(alignment: Alignment.centerLeft, child: Transform.scale(scale: 1 - .22 * o, alignment: Alignment.topLeft, child: child))),
              Transform.translate(offset: Offset(0, -5 * o), child: const ThemeButton()),
            ]),
          ),
        ]);
      },
      child: title,
    );

    return ColoredBox(
      color: bg,
      child: Column(children: [
        Expanded(
          child: Stack(children: [
            NotificationListener<ScrollEndNotification>(
              onNotification: _settle,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(widget.flush ? 0 : 16, safe + 68, widget.flush ? 0 : 16, widget.bottom != null ? 24 : (state.tab != null ? 124 : 24) + MediaQuery.viewPaddingOf(context).bottom),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (widget.step != null)
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 4, 0, 16),
                        child: Row(spacing: 6, children: [
                          for (var i = 1; i <= 3; i++) Expanded(child: Container(height: 4, decoration: BoxDecoration(color: i <= widget.step! ? p.mainText : p.off, borderRadius: BorderRadius.circular(2)))),
                        ]),
                      ),
                    ),
                  ...widget.children,
                ]),
              ),
            ),
            Positioned.fill(child: bar),
          ]),
        ),
        if (widget.bottom != null)
          Container(width: double.infinity, color: p.card, padding: EdgeInsets.fromLTRB(16, 14, 16, 16 + MediaQuery.viewPaddingOf(context).bottom), child: widget.bottom),
      ]),
    );
  }
}

/// Lembar dari bawah layar.
Future<void> openSheet(BuildContext context, Widget child) {
  final p = Pal.of(context);
  ScaffoldMessenger.of(context).clearSnackBars();
  return showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, backgroundColor: p.card, barrierColor: const Color(0x8C080C1C), elevation: 0, barrierLabel: 'Tutup',
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))), clipBehavior: Clip.antiAlias,
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + MediaQuery.viewPaddingOf(c).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 32, height: 4, decoration: BoxDecoration(color: Pal.of(c).inkSoft, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 18),
          // AnimatedSize tidak bisa memakai durasi nol.
          if (calm(c)) child else AnimatedSize(duration: const Duration(milliseconds: 380), curve: glide, alignment: Alignment.topCenter, child: child),
        ]),
      ),
    ),
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(header: true, child: Text(text, style: const TextStyle(fontSize: 22, height: 1.27, fontWeight: FontWeight.w700, letterSpacing: -.2)));
}

class SheetActions extends StatelessWidget {
  const SheetActions(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 20), child: Row(spacing: 10, children: [for (final c in children) Expanded(child: c)]));
}

class LabeledField extends StatelessWidget {
  const LabeledField(this.label, {super.key, this.controller, this.validator, this.error, this.obscure = false, this.suffix, this.keyboard, this.hints, this.autofocus = false, this.maxLength = 80, this.style, this.onSubmit, this.last = false, this.words = false});
  final String label;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final String? error;
  final bool obscure, autofocus, last, words;
  final Widget? suffix;
  final TextInputType? keyboard;
  final List<String>? hints;
  final int maxLength;
  final TextStyle? style;
  final VoidCallback? onSubmit;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ExcludeSemantics(child: Text(label, style: const TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w600))),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller, validator: validator, obscureText: obscure, keyboardType: keyboard, autofillHints: hints, autofocus: autofocus, maxLength: maxLength,
            autocorrect: false, enableSuggestions: !obscure, textCapitalization: words ? TextCapitalization.words : TextCapitalization.none,
            textInputAction: last ? TextInputAction.done : TextInputAction.next, onFieldSubmitted: last ? (_) => onSubmit?.call() : null,
            style: TextStyle(color: Pal.of(context).ink, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500).merge(style),
            decoration: InputDecoration(counterText: '', errorText: error, suffixIcon: suffix),
          ),
        ),
      ]);
}
