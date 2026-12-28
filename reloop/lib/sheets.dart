import 'package:flutter/material.dart';

import 'art.dart';
import 'state.dart';
import 'ui.dart';

class BankSheet extends StatelessWidget {
  const BankSheet(this.bank, {super.key});
  final Bank bank;
  @override
  Widget build(BuildContext context) {
    final state = App.of(context);
    Widget info(String label, Widget value) => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: muted(context).copyWith(fontSize: 13)), const SizedBox(height: 4), value]));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SheetTitle(bank.name),
      BankStatus(bank),
      info('Alamat', Text(bank.address)),
      info('Barang yang diterima', ItemTags(items.where((i) => bank.accepts.contains(i.id)), color: Pal.of(context).bg)),
      info('Penjemputan', Text(bank.pickup ? 'Bisa dijemput untuk barang besar' : 'Antar sendiri')),
      SheetActions([
        Btn('Petunjuk arah', kind: BtnKind.tonal, onTap: () {
          final messenger = Navigator.of(context).context;
          Navigator.pop(context);
          toast(messenger, 'Alamat bank sampah ini masih contoh, jadi rutenya belum ada.');
        }),
        Btn('Setor di sini', onTap: () {
          Navigator.pop(context);
          state.startDeposit(bank.id);
        }),
      ]),
    ]);
  }
}

class RewardSheet extends StatefulWidget {
  const RewardSheet(this.reward, {super.key});
  final Reward reward;
  @override
  State<RewardSheet> createState() => _RewardSheetState();
}

class _RewardSheetState extends State<RewardSheet> {
  String? voucher;

  @override
  Widget build(BuildContext context) {
    final state = App.of(context), r = widget.reward;
    if (voucher == null) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetTitle('Tukar ${fmt(r.cost)} poin?'),
        const SizedBox(height: 8),
        Text('Kamu akan mendapat ${r.name}. Sisa poinmu ${fmt(state.account.points - r.cost)}.'),
        SheetActions([
          Btn('Batal', kind: BtnKind.text, onTap: () => Navigator.pop(context)),
          Btn('Tukar poin', onTap: () => setState(() => voucher = state.redeem(r))),
        ]),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SheetTitle('Penukaran berhasil'),
      const SizedBox(height: 4),
      Text('${r.name}. ${r.info}.', style: muted(context)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
        decoration: BoxDecoration(color: Pal.of(context).bg, borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          RedeemScene(r.id),
          const SizedBox(height: 12),
          Text('Kode voucher contoh', style: muted(context)),
          const SizedBox(height: 4),
          SelectableText(voucher!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, height: 1.3, fontWeight: FontWeight.w700)),
        ]),
      ),
      SheetActions([Btn('Selesai', onTap: () => Navigator.pop(context))]),
    ]);
  }
}

/// Mengganti nama, nomor HP, atau email dengan kode verifikasi.
class ChangeSheet extends StatefulWidget {
  const ChangeSheet(this.field, {super.key});
  final Field field;
  @override
  State<ChangeSheet> createState() => _ChangeSheetState();
}

class _ChangeSheetState extends State<ChangeSheet> {
  final _value = TextEditingController(), _entered = TextEditingController();
  String? code, error;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_filled) _value.text = App.of(context).account.user[widget.field]!;
    _filled = true;
  }

  @override
  void dispose() {
    _value.dispose();
    _entered.dispose();
    super.dispose();
  }

  void _send(AppState state) {
    final f = widget.field, v = _value.text.trim();
    setState(() {
      error = f.check(v) ?? (f.same(v, state.account.user[f]!) ? 'Itu masih ${f.lower} yang sekarang.' : null);
      if (error == null) code = state.newCode();
    });
  }

  void _confirm(AppState state) {
    if (_entered.text.trim() != code) {
      setState(() => error = _entered.text.trim().length < 6 ? 'Isi 6 angka.' : 'Kodenya salah. Cek lagi, atau kirim ulang.');
      return;
    }
    final page = Navigator.of(context).context;
    state.setField(widget.field, _value.text.trim());
    Navigator.pop(context);
    toast(page, '${widget.field.label} berhasil diganti.');
  }

  @override
  Widget build(BuildContext context) {
    final state = App.of(context), f = widget.field, user = state.account.user, p = Pal.of(context);
    final cancel = Btn('Batal', kind: BtnKind.text, onTap: () => Navigator.pop(context));
    if (code == null) {
      return Column(key: const ValueKey('isi'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetTitle('${user[f]!.isEmpty ? 'Tambah' : 'Ganti'} ${f.lower}'),
        const SizedBox(height: 16),
        LabeledField('${f.label} baru', controller: _value, error: error, autofocus: true, last: true, words: f == Field.name, maxLength: f == Field.name ? 40 : 80,
            keyboard: switch (f) { Field.name => TextInputType.name, Field.phone => TextInputType.phone, Field.email => TextInputType.emailAddress }, onSubmit: () => _send(state)),
        const SizedBox(height: 12),
        Text('Kode verifikasi akan dikirim ke ${f == Field.name ? 'nomor HP ${user[Field.phone]}' : '${f.lower} baru itu'}.', style: muted(context)),
        SheetActions([cancel, Btn('Kirim kode', onTap: () => _send(state))]),
      ]);
    }
    return Column(key: const ValueKey('kode'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SheetTitle('Masukkan kode'),
      const SizedBox(height: 8),
      Text.rich(TextSpan(children: [
        const TextSpan(text: 'Kami mengirim 6 angka ke '),
        TextSpan(text: f == Field.name ? user[Field.phone] : _value.text.trim(), style: const TextStyle(fontWeight: FontWeight.w700)),
        const TextSpan(text: '.'),
      ])),
      const SizedBox(height: 14),
      LabeledField('Kode verifikasi', controller: _entered, error: error, autofocus: true, last: true, maxLength: 6, keyboard: TextInputType.number, hints: const [AutofillHints.oneTimeCode],
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 7), onSubmit: () => _confirm(state)),
      const SizedBox(height: 14),
      // shortcut: kode tampil di layar karena belum ada SMS/email, hapus setelah server siap.
      DashedBox(
        child: Text.rich(TextSpan(children: [const TextSpan(text: 'Demo, belum ada SMS atau email. Kodenya '), TextSpan(text: code, style: TextStyle(color: p.ink, fontWeight: FontWeight.w700))]), style: muted(context)),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: Transform.translate(offset: const Offset(-12, 0), child: Btn('Kirim ulang kode', kind: BtnKind.text, onTap: () => setState(() {
          code = state.newCode();
          error = null;
        }))),
      ),
      SheetActions([cancel, Btn('Verifikasi', onTap: () => _confirm(state))]),
    ]);
  }
}
