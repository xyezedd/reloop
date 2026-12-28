import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reloop/art.dart';
import 'package:reloop/main.dart';
import 'package:reloop/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> open(WidgetTester t, {Size size = const Size(412, 892), double text = 1, Map<String, Object> saved = const {}}) async {
  SharedPreferences.setMockInitialValues(saved);
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.runAsync(() async {
    await loadArt();
    final font = FontLoader('Jakarta');
    for (final w in [500, 600, 700]) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
    }
    await font.load();
  });
  final state = AppState(await SharedPreferences.getInstance());
  await t.pumpWidget(Reloop(state));
  await t.pumpAndSettle();
  return state;
}

Future<void> tap(WidgetTester t, Finder f) async {
  // Di tengah layar, supaya tidak tertutup judul atau navigasi.
  await Scrollable.ensureVisible(t.element(f), alignment: .5);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

Future<void> login(WidgetTester t, [String id = '0812-0000-0000']) async {
  await t.enterText(find.byType(TextFormField).first, id);
  await t.enterText(find.byType(TextFormField).last, 'apa saja');
  await tap(t, find.text('Masuk').last);
}

void main() {
  test('hitungan poin dan data', () {
    expect(estimate({'hp': 1, 'kabel': 4}), 250);
    expect(rejected(banks[1], {'hp': 1, 'layar': 1}).single.id, 'layar');
    expect([rewardPart(0), rewardPart(750), rewardPart(9999)], [0, .5, 1]);
    expect([fmt(0), fmt(950), fmt(1240), fmt(-12500)], ['0', '950', '1.240', '12.500']);
    expect(Field.phone.same('0812-0000-0000', '081200000000'), isTrue);
    expect(Field.email.check('a b@c'), isNotNull);
  });

  testWidgets('masuk, setor barang, lalu tukar poin', (t) async {
    final s = await open(t);
    await tap(t, find.text('Masuk').last);
    expect(s.screen, Screen.masuk, reason: 'isian kosong ditolak');
    await login(t);
    expect(find.text('Halo, Sari'), findsOneWidget);
    await tap(t, find.text('Setor barang'));
    await tap(t, find.bySemanticsLabel('Tambah Laptop & PC'));
    await tap(t, find.text('Pilih bank sampah'));
    await tap(t, find.text('Kotak Setor Kenanga'));
    expect(s.bankId, isNull, reason: 'bank yang tidak menerima laptop tidak bisa dipilih');
    await tap(t, find.text('Bank Sampah Induk Cempaka'));
    await tap(t, find.text('Buat kode setor'));
    expect(s.account.points, 1240, reason: 'poin belum masuk sebelum dicek petugas');
    await tap(t, find.text('Demo: petugas menerima barang'));
    expect(s.account.points, 1640);
    await tap(t, find.text('Tukar poin').first);
    await tap(t, find.text('Token listrik Rp20.000'));
    await tap(t, find.text('Tukar poin').last);
    expect(find.text('Penukaran berhasil'), findsOneWidget);
    expect(s.account.points, 640);
    await tap(t, find.text('Selesai'));
    await tap(t, find.text('Riwayat'));
    expect(find.text('Hari ini'), findsNWidgets(2));
  });

  testWidgets('daftar, ganti nomor dengan kode, keluar, masuk lagi', (t) async {
    final s = await open(t);
    await tap(t, find.text('Daftar'));
    final fields = find.byType(TextFormField);
    await t.enterText(fields.at(0), 'Budi Santoso');
    await t.enterText(fields.at(1), '0857 1234 5678');
    await t.enterText(fields.at(3), 'pendek');
    await tap(t, find.text('Daftar').last);
    expect(s.screen, Screen.daftar, reason: 'sandi pendek ditolak');
    await t.enterText(fields.at(3), 'rahasia123');
    await tap(t, find.text('Daftar').last);
    expect((s.screen, s.account.points, s.account.history.length), (Screen.beranda, 0, 0));
    await tap(t, find.bySemanticsLabel('Buka profil'));
    expect(find.text('Belum diisi'), findsOneWidget);
    await tap(t, find.text('Nomor HP'));
    await tap(t, find.text('Kirim kode'));
    expect(find.text('Itu masih nomor HP yang sekarang.'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), '0899-1111-2222');
    await tap(t, find.text('Kirim kode'));
    final note = t.widgetList<RichText>(find.byType(RichText)).map((w) => w.text.toPlainText()).firstWhere((x) => x.startsWith('Demo, belum'));
    final code = RegExp(r'\d{6}').stringMatch(note)!;
    await t.enterText(find.byType(TextFormField), code == '111111' ? '222222' : '111111');
    await tap(t, find.text('Verifikasi'));
    expect(s.account.user[Field.phone], '0857 1234 5678', reason: 'kode salah tidak mengubah data');
    await t.enterText(find.byType(TextFormField), code);
    await tap(t, find.text('Verifikasi'));
    expect(s.account.user[Field.phone], '0899-1111-2222');
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await tap(t, find.text('Keluar'));
    expect(s.screen, Screen.masuk);
    await login(t, '089911112222');
    expect(find.text('Halo, Budi'), findsOneWidget);

    // Dibuka lagi: akun tetap ada, kata sandi tidak pernah disimpan.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('account'), isNot(contains('rahasia')));
    final again = AppState(prefs);
    expect((again.screen, again.firstName), (Screen.beranda, 'Budi'));
  });

  testWidgets('tombol kembali Android', (t) async {
    final s = await open(t, saved: {'signedIn': true});
    s.startDeposit();
    s.change('hp', 1);
    s.chooseBank();
    await t.pumpAndSettle();
    for (final want in [Screen.barang, Screen.beranda]) {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(s.screen, want);
    }
  });

  testWidgets('data tersimpan yang rusak tidak membuat aplikasi macet', (t) async {
    final s = await open(t, saved: {'signedIn': true, 'account': '{rusak'});
    expect(s.firstName, 'Sari');
  });

  // Teks yang meluber membuat tes gagal lewat FlutterError.
  for (final (size, text) in const [(Size(412, 892), 1.0), (Size(320, 568), 1.0), (Size(360, 740), 1.3), (Size(360, 740), 2.0), (Size(800, 1200), 1.0)]) {
    testWidgets('semua layar muat di ${size.width.toInt()}x${size.height.toInt()} font $text', (t) async {
      final s = await open(t, size: size, text: text, saved: {'signedIn': true});
      for (final dark in [false, true]) {
        s.theme = dark ? ThemeMode.dark : ThemeMode.light;
        for (final screen in Screen.values) {
          if (screen == Screen.barang) s.startDeposit();
          if (screen == Screen.bank) {
            for (final i in items) {
              s.change(i.id, 1);
            }
          }
          if (screen == Screen.kode) {
            s.pickBank(3);
            s.createDeposit();
          }
          s.go(screen);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '$screen');
        }
        s.go(Screen.tukar);
        await t.pumpAndSettle();
        await tap(t, find.text('Token listrik Rp20.000'));
        await tap(t, find.text('Tukar poin').last);
        expect(t.takeException(), isNull);
        await tap(t, find.text('Selesai'));
        s.account.points += 2000;
        s.go(Screen.lokasi);
        await t.pumpAndSettle();
        await tap(t, find.text('Bank Sampah Induk Cempaka'));
        expect(t.takeException(), isNull);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
    });
  }
}
