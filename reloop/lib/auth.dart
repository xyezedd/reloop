import 'dart:math';

import 'package:flutter/material.dart';

import 'home.dart';
import 'state.dart';
import 'ui.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.signUp});
  final bool signUp;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _phone = TextEditingController(), _email = TextEditingController(), _password = TextEditingController();
  bool _peek = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final state = App.of(context);
    if (!widget.signUp) return state.signIn(_phone.text.trim());
    state.signUp({Field.name: _name.text.trim(), Field.phone: _phone.text.trim(), Field.email: _email.text.trim()});
    toast(context, 'Akunmu jadi. Yuk, setor barang pertamamu!');
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context), state = App.of(context), baru = widget.signUp, padding = MediaQuery.viewPaddingOf(context);
    const gap = SizedBox(height: 14);
    return ColoredBox(
      color: p.hero,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, max(24, padding.top) + 12, 4, 0),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('reLoop', style: TextStyle(color: Colors.white, fontSize: 40, height: 1.15, fontWeight: FontWeight.w700, letterSpacing: -1.8)),
                    Text('Ubah sampah jadi hadiah.', style: TextStyle(color: Pal.sky)),
                  ]),
                ),
                const ThemeButton(color: Color(0xFFCFD8FF)),
              ]),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(4, 16, 20, 0), child: Greeting(text: baru ? 'Kenalan dulu, yuk!' : 'Halo! Siap setor lagi?', width: 104, lift: 40)),
          ]),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Container(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 16 + padding.bottom),
            decoration: BoxDecoration(color: p.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(28))),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(baru ? 'Daftar' : 'Masuk', style: const TextStyle(fontSize: 24, height: 1.33, fontWeight: FontWeight.w700, letterSpacing: -.4))),
                const SizedBox(height: 16),
                if (baru) ...[
                  LabeledField('Nama', controller: _name, maxLength: 40, words: true, keyboard: TextInputType.name, validator: (v) => Field.name.check(v!)), gap,
                  LabeledField('Nomor HP', controller: _phone, keyboard: TextInputType.phone, hints: const [AutofillHints.telephoneNumber], validator: (v) => Field.phone.check(v!)), gap,
                  LabeledField('Email (opsional)', controller: _email, keyboard: TextInputType.emailAddress, hints: const [AutofillHints.email], validator: (v) => v!.trim().isEmpty ? null : Field.email.check(v)),
                ] else
                  LabeledField('Nomor HP atau email', controller: _phone, keyboard: TextInputType.emailAddress,
                      validator: (v) => Field.phone.check(v!) == null || Field.email.check(v) == null ? null : 'Isi nomor HP yang diawali 0, atau email.'),
                gap,
                LabeledField('Kata sandi', controller: _password, obscure: !_peek, last: true, onSubmit: _submit,
                    validator: (v) => v!.isEmpty ? 'Isi kata sandimu.' : baru && v.length < 8 ? 'Minimal 8 karakter.' : null,
                    suffix: Padding(padding: const EdgeInsets.only(right: 4), child: Btn(_peek ? 'Tutup' : 'Lihat', kind: BtnKind.text, semantics: '${_peek ? 'Sembunyikan' : 'Lihat'} kata sandi', onTap: () => setState(() => _peek = !_peek)))),
                if (baru)
                  Padding(padding: const EdgeInsets.only(top: 10, bottom: 14), child: Text('Minimal 8 karakter.', style: muted(context)))
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: Transform.translate(offset: const Offset(12, 0), child: Btn('Lupa kata sandi?', kind: BtnKind.text, onTap: () => toast(context, 'Masih demo: kata sandi apa saja bisa dipakai untuk masuk.'))),
                  ),
                Btn(baru ? 'Daftar' : 'Masuk', onTap: _submit),
                const SizedBox(height: 12),
                Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  Text(baru ? 'Sudah punya akun?' : 'Belum punya akun?', style: TextStyle(color: p.inkSoft)),
                  Btn(baru ? 'Masuk' : 'Daftar', kind: BtnKind.text, onTap: () => state.go(baru ? Screen.masuk : Screen.daftar)),
                ]),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
