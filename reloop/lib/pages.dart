import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'art.dart';
import 'sheets.dart';
import 'state.dart';
import 'ui.dart';

// ---------- Lokasi
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), p = Pal.of(context), show = filters[state.filter] ?? (_) => true;
    return PageFrame(title: 'Lokasi', background: p.mapBg, flush: true, children: [
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(children: [
            _Map(show),
            Positioned(
              left: 0, right: 0, bottom: 10,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(spacing: 8, children: [for (final f in filters.keys) _Chip(f, state.filter == f, () => state.setFilter(f))]),
              ),
            ),
          ]),
          for (final (i, b) in banks.indexed)
            Fold(
              show: show(b),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: p.line))),
                child: Material(
                  type: MaterialType.transparency,
                  child: Line(
                    lead: _Number(b), title: b.name, sub: BankStatus(b, distance: false),
                    end: Text(km(b.km), style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular)),
                    onTap: () => openSheet(context, BankSheet(b)),
                  ),
                ),
              ),
            ),
        ]),
    ]);
  }
}

class _Number extends StatelessWidget {
  const _Number(this.bank);
  final Bank bank;
  @override
  Widget build(BuildContext context) => Container(
        width: 34, height: 34, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: bank.open ? Pal.of(context).main : const Color(0xFF6B7288)),
        child: Text('${bank.id}', textScaler: TextScaler.noScaling, style: const TextStyle(color: Colors.white, height: 1.2, fontWeight: FontWeight.w700)),
      );
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.on, this.onTap);
  final String label;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true, selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            constraints: const BoxConstraints(minHeight: 36), alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(color: on ? p.main : p.mapBg, borderRadius: BorderRadius.circular(9)),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
              if (on) const Art('i_check', size: 18, color: Colors.white),
              Text(label, style: TextStyle(color: on ? Colors.white : p.ink, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Map extends StatelessWidget {
  const _Map(this.show);
  final bool Function(Bank) show;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return LayoutBuilder(builder: (context, box) {
      final k = box.maxWidth / 360, pin = min(k, 1.2);
      Widget label(String t, double x, double y) => Positioned(
          left: x * k, top: (y - 11) * k, child: Text(t, textScaler: TextScaler.noScaling, style: TextStyle(color: p.inkSoft, fontSize: 11 * k, height: 1.3, fontWeight: FontWeight.w600)));
      return Semantics(
        container: true, label: 'Peta contoh bank sampah di sekitarmu',
        child: SizedBox(
          height: 260 * k,
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter(p))),
            label('Sungai', 20, 22), label('Jl. Cempaka Raya', 168, 191), label('Kamu', 164, 154),
            for (final b in banks)
              Positioned(
                left: b.pos.dx * k - 26, top: b.pos.dy * k - 48, width: 52, height: 52,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 250), opacity: show(b) ? 1 : 0,
                  child: IgnorePointer(
                    ignoring: !show(b),
                    child: ExcludeSemantics(
                      excluding: !show(b),
                      child: Semantics(
                        button: true, label: '${b.name}, ${km(b.km)}, ${b.hours}', excludeSemantics: true, onTap: () => openSheet(context, BankSheet(b)),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque, onTap: () => openSheet(context, BankSheet(b)),
                          child: CustomPaint(
                            painter: _PinPainter(b.open ? p.main : const Color(0xFF6B7288), pin),
                            child: Padding(
                              padding: EdgeInsets.only(top: 48 - 35.5 * pin),
                              child: Text('${b.id}', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: TextStyle(color: Colors.white, fontSize: 14 * pin, height: 1.3, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    });
  }
}

class _PinPainter extends CustomPainter {
  _PinPainter(this.color, this.k);
  final Color color;
  final double k;
  @override
  void paint(Canvas c, Size s) {
    c.translate(26, 48);
    c.scale(k);
    final path = Path()..moveTo(0, 0)..cubicTo(-5, -8, -16, -15, -16, -26)..arcToPoint(const Offset(16, -26), radius: const Radius.circular(16))..cubicTo(16, -15, 5, -8, 0, 0)..close();
    c.drawPath(path, Paint()..color = color);
    c.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_PinPainter old) => old.color != color || old.k != k;
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.p);
  final Pal p;
  @override
  void paint(Canvas c, Size s) {
    c.clipRect(Offset.zero & s);
    c.scale(s.width / 360);
    c.drawColor(p.land, BlendMode.src);
    c.drawPath(Path()..moveTo(0, 40)..cubicTo(70, 20, 120, 60, 190, 34)..cubicTo(260, 8, 310, 12, 360, 30)..lineTo(360, 0)..lineTo(0, 0)..close(), Paint()..color = p.water);
    for (final r in const [Rect.fromLTWH(196, 196, 66, 48), Rect.fromLTWH(24, 118, 52, 40)]) {
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), Paint()..color = p.park);
    }
    void road(double w, List<(double, double, double, double)> lines) {
      for (final (x1, y1, x2, y2) in lines) {
        c.drawLine(Offset(x1, y1), Offset(x2, y2), Paint()..color = p.road..strokeWidth = w..strokeCap = StrokeCap.round);
      }
    }
    road(13, const [(-5, 174, 365, 174), (150, -5, 150, 265), (274, 40, 274, 265)]);
    road(6, const [(-5, 100, 365, 100), (44, 60, 44, 265), (212, 60, 212, 174), (150, 224, 365, 224), (96, 100, 96, 265)]);
    const me = Offset(150, 150), color = Color(0xFFFF7A1A);
    c.drawCircle(me, 20, Paint()..color = color.withValues(alpha: .25));
    c.drawCircle(me, 9.5, Paint()..color = Colors.white);
    c.drawCircle(me, 6.5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.p != p;
}

// ---------- Tukar poin
class RewardScreen extends StatelessWidget {
  const RewardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final points = App.of(context).account.points, p = Pal.of(context);
    return PageFrame(title: 'Tukar poin', children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: p.hero, borderRadius: BorderRadius.circular(28)),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: const Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Poin kamu', style: TextStyle(fontSize: 14)), PointCount()])),
            ExcludeSemantics(child: Mascot(still: true)),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      CardList([
        for (final r in rewards)
          Line(
            lead: Picture(r.icon, r.color, gray: points < r.cost), title: r.name, disabled: points < r.cost,
            sub: Text(points < r.cost ? 'Kurang ${fmt(r.cost - points)} poin' : r.info, style: muted(context)),
            end: Points(fmt(r.cost), color: points < r.cost ? p.inkSoft : null),
            onTap: () => openSheet(context, RewardSheet(r)),
          ),
      ]),
    ]);
  }
}

// ---------- Riwayat
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), history = state.account.history, now = DateTime.now();
    if (history.isEmpty) {
      return PageFrame(title: 'Riwayat', children: [
        const SizedBox(height: 60),
        const Center(child: ExcludeSemantics(child: Mascot(width: 120))),
        const SizedBox(height: 12),
        const Text('Belum ada riwayat', textAlign: TextAlign.center, style: h2),
        const SizedBox(height: 6),
        Text('Setoran dan penukaran poinmu akan muncul di sini.', textAlign: TextAlign.center, style: muted(context)),
        const SizedBox(height: 20),
        Center(child: Btn('Setor barang', onTap: state.startDeposit)),
      ]);
    }
    return PageFrame(title: 'Riwayat', children: [
      CardList([
        for (final h in history)
          Line(
            lead: h.points > 0 ? const Picture('box', Color(0xFF5B7CFF)) : const Picture('gift', Color(0xFFFFA94D)),
            title: h.title,
            sub: Text(h.pending ? '${h.detail}\nMenunggu dicek petugas' : h.detail, style: muted(context)),
            end: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Points('${h.pending ? '' : h.points > 0 ? '+' : '\u2212'}${fmt(h.points)}'),
              Text(dateLabel(h.when, now), style: muted(context)),
            ]),
            onTap: h.pending ? () => state.resume(h) : null,
          ),
      ]),
    ]);
  }
}

// ---------- Setor
class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), cart = state.cart, total = estimate(cart);
    bool has(String id) => (cart[id] ?? 0) > 0;
    return PageFrame(
      title: 'Mau setor apa?', step: 1, back: true,
      bottom: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [Expanded(child: Text('Perkiraan poin', style: muted(context))), Points(fmt(total), size: 20)]),
        const SizedBox(height: 10),
        Btn('Pilih bank sampah', onTap: total > 0 ? state.chooseBank : null),
      ]),
      children: [
        CardList([
          for (final i in items)
            Line(
              lead: Picture(i.icon, i.color), title: i.name, gap: 0,
              sub: Text('${i.info == null ? '' : '${i.info}\n'}${i.points} poin per barang', style: muted(context)),
              end: Row(mainAxisSize: MainAxisSize.min, children: [
                _Step('minus', 'Kurangi ${i.name}', has(i.id) ? () => state.change(i.id, -1) : null),
                Semantics(
                  label: 'Jumlah ${i.name}: ${cart[i.id] ?? 0}', excludeSemantics: true, liveRegion: true,
                  child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 22), child: Text('${cart[i.id] ?? 0}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: tabular))),
                ),
                Transform.translate(offset: const Offset(7, 0), child: _Step('plus', 'Tambah ${i.name}', () => state.change(i.id, 1))),
              ]),
            ),
        ]),
        Fold(show: has('hp') || has('laptop'), child: const _Note('Cadangkan lalu hapus data pribadi di HP atau laptop sebelum disetor. Lepas juga kartu SIM dan kartu memori.')),
        Fold(show: has('baterai'), child: const _Note('Tutup kutub baterai dengan selotip. Kalau baterainya kembung, jangan ditekan atau ditusuk, dan beri tahu petugas.')),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.icon, this.label, this.onTap);
  final String icon, label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      button: true, enabled: onTap != null, label: label,
      child: InkResponse(
        onTap: onTap, radius: 26,
        child: SizedBox(
          width: 48, height: 48,
          child: Center(
            child: Opacity(
              opacity: onTap == null ? .38 : 1,
              child: Container(width: 34, height: 34, alignment: Alignment.center, decoration: BoxDecoration(color: p.mainSoft, borderRadius: BorderRadius.circular(11)), child: Art('i_$icon', size: 22, color: p.mainText)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: p.orangeSoft, borderRadius: BorderRadius.circular(18)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Art('i_info', size: 24, color: p.ink), const SizedBox(width: 12), Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.54)))]),
      ),
    );
  }
}

class BankScreen extends StatelessWidget {
  const BankScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), p = Pal.of(context);
    return PageFrame(
      title: 'Setor ke mana?', step: 2, back: true,
      bottom: Btn('Buat kode setor', onTap: state.bank == null ? null : state.createDeposit),
      children: [
        ItemTags(chosen(state.cart), count: state.cart, color: p.card),
        const SizedBox(height: 16),
        CardList([
          for (final b in banks) _row(context, state, b, p),
        ]),
      ],
    );
  }

  Widget _row(BuildContext context, AppState state, Bank b, Pal p) {
    final no = rejected(b, state.cart), on = state.bankId == b.id;
    return Line(
      lead: on
          ? Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: p.main, borderRadius: BorderRadius.circular(14)), child: const Art('i_check', size: 24, color: Colors.white))
          : Picture('pin', b.open ? const Color(0xFF5B7CFF) : const Color(0xFF8B92A8), gray: no.isNotEmpty),
      title: b.name, selected: on, disabled: no.isNotEmpty,
      sub: no.isEmpty ? BankStatus(b) : Text('Tidak menerima ${no.map((i) => i.name).join(', ')}', style: muted(context)),
      onTap: () => state.pickBank(b.id),
    );
  }
}

class CodeScreen extends StatelessWidget {
  const CodeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), p = Pal.of(context), d = state.deposit!, bank = banks.firstWhere((b) => b.id == d.bank);
    return PageFrame(
      title: 'Kode setor', step: 3, back: true,
      bottom: Btn('Demo: petugas menerima barang', kind: BtnKind.demo, onTap: state.receiveDeposit),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: QrImageView(data: d.code!, size: 196, padding: const EdgeInsets.all(14), backgroundColor: Colors.white, semanticsLabel: 'Kode QR ${d.code}')),
            const SizedBox(height: 12),
            Text(d.code!, style: const TextStyle(fontSize: 28, height: 1.3, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('Tunjukkan kode ini ke petugas. Poin masuk setelah barangmu dicek.', textAlign: TextAlign.center, style: muted(context)),
          ]),
        ),
        const SizedBox(height: 16),
        CardList([
          Line(lead: const Picture('pin', Color(0xFF5B7CFF)), title: bank.name, sub: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(bank.address, style: muted(context)), BankStatus(bank)])),
          Line(lead: const Picture('box', Color(0xFFFFA94D)), title: 'Perkiraan ${fmt(d.points)} poin', sub: Text(d.detail, style: muted(context))),
        ]),
      ],
    );
  }
}

class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = App.of(context), d = state.deposit!;
    return PageFrame(
      title: 'Setoran selesai', step: 3, back: true,
      bottom: Btn('Tukar poin', onTap: () => state.go(Screen.tukar)),
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * .12),
        const Center(child: ExcludeSemantics(child: Mascot(width: 160, cheer: true))),
        const SizedBox(height: 20),
        Center(child: FittedBox(fit: BoxFit.scaleDown, child: Points('+${fmt(d.points)}', size: 40))),
        const SizedBox(height: 12),
        Text('Barangmu sudah diterima ${d.title}. Total poinmu sekarang ${fmt(state.account.points)}.', textAlign: TextAlign.center),
      ],
    );
  }
}

// ---------- Profil
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pickPhoto(BuildContext context, AppState state) async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      (await decodeImageFromList(bytes)).dispose();
      state.setPhoto(bytes);
    } catch (_) {
      if (context.mounted) toast(context, 'Gambar itu tidak bisa dibuka. Coba foto lain.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = App.of(context), p = Pal.of(context), a = state.account, done = a.deposits;
    final stats = [(a.points, 'Poin'), (done.fold(0, (n, h) => n + h.count), 'Barang disetor'), (done.length, 'Setoran')];
    return PageFrame(title: 'Profil', back: true, children: [
      const SizedBox(height: 8),
      const Center(child: ExcludeSemantics(child: PhotoAvatar(96))),
      const SizedBox(height: 12),
      Text(a.user[Field.name]!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, height: 1.33, fontWeight: FontWeight.w700, letterSpacing: -.2)),
      const SizedBox(height: 14),
      Center(child: Btn('Ubah foto', kind: BtnKind.tonal, onTap: () => _pickPhoto(context, state))),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(22)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [
          for (final (n, label) in stats)
            Expanded(
              child: MergeSemantics(
                child: Column(children: [
                  FittedBox(fit: BoxFit.scaleDown, child: Text(fmt(n), style: const TextStyle(fontSize: 22, height: 1.27, fontWeight: FontWeight.w700, fontFeatures: tabular))),
                  Text(label, textAlign: TextAlign.center, style: muted(context)),
                ]),
              ),
            ),
        ]),
      ),
      const Heading('Akun terdaftar'),
      CardList([
        for (final f in Field.values)
          Line(
            lead: Art('i_${f.icon}', size: 24, color: p.ink), labelFirst: true, sub: Text(f.label, style: muted(context)),
            title: a.user[f]!.isEmpty ? 'Belum diisi' : a.user[f]!, end: Art('i_next', size: 20, color: p.inkSoft),
            onTap: () => openSheet(context, ChangeSheet(f)),
          ),
      ]),
      const Heading('Pengaturan'),
      CardList([
        Line(
          lead: Art('i_bell', size: 24, color: p.ink), title: 'Notifikasi', sub: Text('Kabari kalau poin sudah masuk', style: muted(context)), toggled: a.notify, onTap: state.toggleNotify,
          end: ExcludeSemantics(child: ExcludeFocus(child: IgnorePointer(child: Switch(value: a.notify, onChanged: (_) {}, activeTrackColor: p.main, activeThumbColor: Colors.white)))),
        ),
        Line(lead: Art('i_logout', size: 24, color: p.red), title: 'Keluar', titleColor: p.red, onTap: () => state.go(Screen.masuk)),
      ]),
    ]);
  }
}

/// Warna ikon bilah status dan navigasi sistem mengikuti latar halaman.
SystemUiOverlayStyle systemBars({required bool lightTop, required bool lightBottom}) => SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent, systemNavigationBarContrastEnforced: false,
      statusBarIconBrightness: lightTop ? Brightness.light : Brightness.dark,
      systemNavigationBarIconBrightness: lightBottom ? Brightness.light : Brightness.dark,
    );
