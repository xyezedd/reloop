import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'art.dart';
import 'auth.dart';
import 'home.dart';
import 'pages.dart';
import 'state.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final (prefs, _) = await (SharedPreferences.getInstance(), loadArt()).wait;
  runApp(Reloop(AppState(prefs)));
}

class Reloop extends StatelessWidget {
  const Reloop(this.state, {super.key});
  final AppState state;
  @override
  Widget build(BuildContext context) => App(
        state: state,
        child: Builder(
          builder: (context) => MaterialApp(
            title: 'reLoop',
            debugShowCheckedModeBanner: false,
            theme: reloopTheme(Brightness.light),
            darkTheme: reloopTheme(Brightness.dark),
            themeMode: App.of(context).theme,
            locale: const Locale('id'),
            supportedLocales: const [Locale('id')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const Shell(),
          ),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  Screen? _now;
  double _side = 1;

  static Widget _page(Screen s) => switch (s) {
        Screen.masuk => const AuthScreen(signUp: false),
        Screen.daftar => const AuthScreen(signUp: true),
        Screen.beranda => const HomeScreen(),
        Screen.lokasi => const MapScreen(),
        Screen.tukar => const RewardScreen(),
        Screen.riwayat => const HistoryScreen(),
        Screen.barang => const ItemsScreen(),
        Screen.bank => const BankScreen(),
        Screen.kode => const CodeScreen(),
        Screen.selesai => const DoneScreen(),
        Screen.profil => const ProfileScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final state = App.of(context), dark = Theme.of(context).brightness == Brightness.dark, still = calm(context), screen = state.screen;
    if (_now != null && _now != screen) _side = screen.index > _now!.index ? 1 : -1;
    _now = screen;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(lightTop: dark || !state.signedIn, lightBottom: dark || state.tab != null),
      child: PopScope(
        canPop: state.backTarget == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) state.go(state.backTarget!);
        },
        child: Scaffold(
          // Di tablet isinya tetap selebar kolom yang enak dibaca.
          body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: Stack(children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: still ? Duration.zero : const Duration(milliseconds: 460),
                reverseDuration: still ? Duration.zero : const Duration(milliseconds: 160),
                layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous.map((w) => IgnorePointer(child: ExcludeSemantics(child: w))), ?current]),
                transitionBuilder: (child, a) {
                  final entering = child.key == ValueKey(screen);
                  return AnimatedBuilder(
                    animation: a,
                    child: child,
                    builder: (_, child) {
                      final v = a.value, shift = entering ? 44 * (1 - glide.transform(v)) : -28 * (1 - v);
                      return Opacity(opacity: entering ? Curves.easeOut.transform((v * 1.8).clamp(0, 1)) : v, child: Transform.translate(offset: Offset(shift * _side, 0), child: child));
                    },
                  );
                },
                child: KeyedSubtree(key: ValueKey(screen), child: _page(screen)),
              ),
            ),
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: AnimatedSlide(
                duration: still ? Duration.zero : const Duration(milliseconds: 450), curve: glide, offset: Offset(0, state.tab == null ? 1.4 : 0),
                child: ExcludeFocus(excluding: state.tab == null, child: ExcludeSemantics(excluding: state.tab == null, child: const NavBar())),
              ),
            ),
          ]))),
        ),
      ),
    );
  }
}

/// Bilah navigasi dengan jalur sirkuit; tab aktif naik di atas kotak oranye.
class NavBar extends StatefulWidget {
  const NavBar({super.key});
  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _last = 0;

  @override
  Widget build(BuildContext context) {
    final state = App.of(context), p = Pal.of(context), dark = Theme.of(context).brightness == Brightness.dark;
    final inset = MediaQuery.viewPaddingOf(context).bottom, d = calm(context) ? Duration.zero : const Duration(milliseconds: 500);
    // Saat bilahnya bersembunyi, kotaknya tetap di tab terakhir.
    if (state.tab != null) _last = state.tab!.index;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth / 4;
      return SizedBox(
        height: 82 + inset,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: p.hero, borderRadius: const BorderRadius.vertical(top: Radius.circular(10))))),
          for (var i = 0; i < 4; i++) ...[
            Positioned(left: i * w, width: w / 2 - 20, top: 31, height: 3, child: ColoredBox(color: p.heroDim)),
            Positioned(left: i * w + w / 2 + 20, width: w / 2 - 20, top: 31, height: 3, child: ColoredBox(color: p.heroDim)),
          ],
          AnimatedPositioned(duration: d, curve: glide, left: _last * w + w / 2 - 50, top: -20, width: 100, height: 60, child: CustomPaint(painter: _PadPainter(p.hero))),
          Positioned.fill(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final t in NavTab.values)
                Expanded(
                  child: Semantics(
                    button: true, selected: _last == t.index, label: t.label, excludeSemantics: true, onTap: () => state.go(Screen.values.byName(t.name)),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkResponse(
                        onTap: () => state.go(Screen.values.byName(t.name)), radius: 44, splashColor: Colors.white12,
                        child: Column(children: [
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 36,
                            child: AnimatedSlide(
                              duration: d, curve: glide, offset: Offset(0, _last == t.index ? -22 / 36 : 0),
                              child: Center(child: Art(t.icon, size: 24, color: _last != t.index ? Pal.sky : dark ? Pal.onOrange : Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(t.label, maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25),
                              style: TextStyle(fontSize: 12, height: 1.35, color: _last == t.index ? Colors.white : Pal.sky, fontWeight: FontWeight.w600)),
                        ]),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ]),
      );
    });
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.hero);
  final Color hero;
  @override
  void paint(Canvas c, Size s) {
    c.translate(50, 20);
    c.drawRect(const Rect.fromLTWH(-44, 29, 88, 6), Paint()..color = hero);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-30, -20, 60, 60), const Radius.circular(14)), Paint()..color = hero);
    final wire = Path()..moveTo(-46, 32.5)..lineTo(-43, 32.5)..lineTo(-20, 10)..moveTo(46, 32.5)..lineTo(43, 32.5)..lineTo(20, 10);
    c.drawPath(wire, Paint()..color = Pal.orange..style = PaintingStyle.stroke..strokeWidth = 3..strokeJoin = StrokeJoin.round);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-24, -14, 48, 48), const Radius.circular(10)), Paint()..color = Pal.orange);
  }

  @override
  bool shouldRepaint(_PadPainter old) => old.hero != hero;
}
