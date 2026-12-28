import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Semua data di bawah ini contoh: nama, alamat, jarak, dan nilai poin.
class Item {
  const Item(this.id, this.name, this.icon, this.color, this.points, [this.info]);
  final String id, name, icon;
  final Color color;
  final int points;
  final String? info;
}

const items = [
  Item('hp', 'HP & tablet', 'phone', Color(0xFF5B7CFF), 150),
  Item('laptop', 'Laptop & PC', 'laptop', Color(0xFFD59BFF), 400),
  Item('baterai', 'Baterai & power bank', 'battery', Color(0xFF2BB7A3), 40),
  Item('kabel', 'Kabel & charger', 'plug', Color(0xFFFFA94D), 25),
  Item('dapur', 'Alat rumah tangga', 'fan', Color(0xFFFF9EC4), 120, 'Rice cooker, kipas, setrika'),
  Item('layar', 'Layar & printer', 'tv', Color(0xFFF2B705), 300, 'TV, monitor, printer'),
];

class Bank {
  const Bank(this.id, this.name, this.km, this.open, this.hours, this.address, this.accepts, this.pickup, this.pos);
  final int id;
  final String name, hours, address;
  final double km;
  final bool open, pickup;
  final Set<String> accepts;
  final Offset pos;
}

const banks = [
  Bank(1, 'Bank Sampah Melati', 0.4, true, 'Buka sampai 16.00', 'Jl. Melati No. 12, sebelah balai RW',
      {'hp', 'laptop', 'baterai', 'kabel', 'dapur'}, false, Offset(226, 112)),
  Bank(2, 'Kotak Setor Kenanga', 0.9, true, 'Buka 24 jam', 'Jl. Kenanga No. 3, lobi kantor kelurahan',
      {'hp', 'baterai', 'kabel'}, false, Offset(92, 92)),
  Bank(3, 'Bank Sampah Induk Cempaka', 1.8, true, 'Buka sampai 17.00', 'Jl. Cempaka Raya No. 45',
      {'hp', 'laptop', 'baterai', 'kabel', 'dapur', 'layar'}, true, Offset(306, 196)),
  Bank(4, 'Bank Sampah Dahlia', 2.6, false, 'Tutup, buka besok 08.00', 'Jl. Dahlia Gang 2 No. 7',
      {'hp', 'laptop', 'baterai', 'kabel', 'layar'}, true, Offset(66, 214)),
];

class Reward {
  const Reward(this.id, this.name, this.icon, this.color, this.cost, this.info);
  final String id, name, icon, info;
  final Color color;
  final int cost;
}

const rewards = [
  Reward('pulsa', 'Pulsa Rp10.000', 'phone', Color(0xFF5B7CFF), 500, 'Semua operator'),
  Reward('listrik', 'Token listrik Rp20.000', 'plug', Color(0xFFFFA94D), 1000, 'Untuk meteran prabayar'),
  Reward('saldo', 'Saldo e-wallet Rp50.000', 'wallet', Color(0xFFD59BFF), 2000, 'Masuk ke nomor HP terdaftar'),
  Reward('sembako', 'Paket sembako', 'basket', Color(0xFFFF9EC4), 2500, 'Ambil di bank sampah'),
];

final filters = <String, bool Function(Bank)>{
  'Buka sekarang': (b) => b.open,
  'Terima baterai': (b) => b.accepts.contains('baterai'),
  'Terima TV & monitor': (b) => b.accepts.contains('layar'),
  'Bisa dijemput': (b) => b.pickup,
};

// Satu pertanyaan per hari, mulai dari Senin.
const questions = [
  'Mau setor apa hari ini?',
  'Kabel rusak di rumah masih disimpan?',
  'Baterai bekasnya sudah dikumpulkan?',
  'Charger mana yang sudah nggak kepakai?',
  'Ada kipas atau setrika yang rusak?',
  'Beres-beres rumah, nemu elektronik rusak?',
  'Ada HP lama yang nganggur di laci?',
];

String fmt(int n) => n.abs().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
String km(double n) => '${n.toString().replaceAll('.', ',')} km';

String dateLabel(DateTime d, DateTime now) {
  if (DateUtils.isSameDay(d, now)) return 'Hari ini';
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  return '${d.day} ${months[d.month - 1]}';
}

typedef Cart = Map<String, int>;
Iterable<Item> chosen(Cart cart) => items.where((i) => (cart[i.id] ?? 0) > 0);
int estimate(Cart cart) => chosen(cart).fold(0, (sum, i) => sum + i.points * cart[i.id]!);
Iterable<Item> rejected(Bank bank, Cart cart) => chosen(cart).where((i) => !bank.accepts.contains(i.id));
String describe(Cart cart) => chosen(cart).map((i) => '${cart[i.id]}\u00a0${i.name}').join(' · ');

Reward? nextReward(int points) => rewards.where((r) => r.cost > points).firstOrNull;

/// Seberapa dekat ke hadiah berikutnya (0 sampai 1), dihitung dari hadiah sebelumnya.
double rewardPart(int points) {
  final i = rewards.indexWhere((r) => r.cost > points);
  if (i < 0) return 1;
  final from = i == 0 ? 0 : rewards[i - 1].cost;
  return (points - from) / (rewards[i].cost - from);
}

enum Field {
  name('Nama', 'user'),
  phone('Nomor HP', 'phone'),
  email('Email', 'mail');

  const Field(this.label, this.icon);
  final String label, icon;
  String get lower => label[0].toLowerCase() + label.substring(1);

  /// Pesan salah isi, atau null kalau sudah benar.
  String? check(String raw) {
    final v = raw.trim();
    return switch (this) {
      name => v.isEmpty ? 'Isi namamu.' : null,
      phone => RegExp(r'^0[0-9 \-]{8,15}$').hasMatch(v) ? null : 'Isi nomor yang diawali 0, contoh 0812-0000-0000.',
      email => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v) ? null : 'Isi alamat email yang lengkap.',
    };
  }

  bool same(String a, String b) {
    String plain(String t) => switch (this) {
          name => t,
          phone => t.replaceAll(RegExp(r'\D'), ''),
          email => t.toLowerCase(),
        };
    return plain(a) == plain(b);
  }
}

class Entry {
  Entry({required this.title, required this.detail, required this.points, required this.when, this.count = 0, this.bank, this.code, this.pending = false});
  final String title, detail;
  final int points, count;
  final DateTime when;
  final int? bank;
  final String? code;
  bool pending;

  Map<String, dynamic> toJson() => {
        'title': title, 'detail': detail, 'points': points, 'count': count,
        'when': when.toIso8601String(), 'bank': bank, 'code': code, 'pending': pending,
      };
  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
        title: j['title'], detail: j['detail'], points: j['points'], count: j['count'],
        when: DateTime.parse(j['when']), bank: j['bank'], code: j['code'], pending: j['pending'],
      );
}

class Account {
  Account({required this.user, this.points = 0, this.notify = true, List<Entry>? history, this.photo}) : history = history ?? [];
  final Map<Field, String> user;
  int points;
  bool notify;
  String? photo; // base64, sudah dikecilkan saat dipilih
  final List<Entry> history;

  /// Akun contoh untuk siapa pun yang masuk.
  factory Account.demo() {
    final now = DateTime.now();
    Entry e(String t, String d, int p, int daysAgo, [int n = 0]) =>
        Entry(title: t, detail: d, points: p, count: n, when: now.subtract(Duration(days: daysAgo)));
    return Account(
      user: {Field.name: 'Sari', Field.phone: '0812-0000-0000', Field.email: 'sari@example.com'},
      points: 1240,
      history: [
        e('Bank Sampah Melati', '1\u00a0HP & tablet · 4\u00a0Kabel & charger', 250, 14, 5),
        e('Pulsa Rp10.000', 'Penukaran poin', -500, 26),
        e('Bank Sampah Induk Cempaka', '1\u00a0Laptop & PC', 400, 37, 1),
      ],
    );
  }

  Uint8List? _bytes;
  Uint8List? get photoBytes => photo == null ? null : _bytes ??= base64Decode(photo!);
  set photoBytes(Uint8List? bytes) {
    _bytes = bytes;
    photo = bytes == null ? null : base64Encode(bytes);
  }

  Iterable<Entry> get deposits => history.where((h) => h.points > 0 && !h.pending);

  Map<String, dynamic> toJson() => {
        'user': {for (final e in user.entries) e.key.name: e.value},
        'points': points, 'notify': notify, 'photo': photo, 'history': history,
      };
  factory Account.fromJson(Map<String, dynamic> j) => Account(
        user: {for (final f in Field.values) f: j['user'][f.name] ?? ''},
        points: j['points'], notify: j['notify'], photo: j['photo'],
        history: [for (final h in j['history']) Entry.fromJson(h)],
      );
}

enum NavTab {
  beranda('Beranda', 'n_home'),
  lokasi('Lokasi', 'n_pin'),
  tukar('Tukar poin', 'n_gift'),
  riwayat('Riwayat', 'n_clock');

  const NavTab(this.label, this.icon);
  final String label, icon;
}

enum Screen { masuk, daftar, beranda, lokasi, tukar, riwayat, barang, bank, kode, selesai, profil }

class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    try {
      final saved = _prefs.getString('account');
      if (saved != null) account = Account.fromJson(jsonDecode(saved));
    } catch (_) {
      // Data tersimpan rusak atau dari versi lama: mulai lagi dari akun contoh.
    }
    if (_prefs.getBool('signedIn') ?? false) screen = Screen.beranda;
    theme = ThemeMode.values.asNameMap()[_prefs.getString('theme')] ?? ThemeMode.system;
    shownPoints = account.points;
  }

  final SharedPreferences _prefs;
  final _random = Random.secure();

  Account account = Account.demo();
  Screen screen = Screen.masuk;
  ThemeMode theme = ThemeMode.system;
  String? filter;
  Cart cart = {};
  int? bankId;
  Entry? deposit;

  /// Angka poin terakhir yang tampil, supaya hitungannya berjalan dari situ.
  int shownPoints = 0;

  Bank? get bank => banks.where((b) => b.id == bankId).firstOrNull;
  String get firstName => account.user[Field.name]!.split(' ').first;
  bool get signedIn => screen != Screen.masuk && screen != Screen.daftar;
  NavTab? get tab => NavTab.values.asNameMap()[screen.name];

  /// Kunci halaman saat ini, null untuk halaman utama yang boleh menutup aplikasi.
  Screen? get backTarget => switch (screen) {
        Screen.masuk || Screen.beranda => null,
        Screen.daftar => Screen.masuk,
        Screen.bank => Screen.barang,
        _ => Screen.beranda,
      };

  void _save() {
    _prefs.setString('account', jsonEncode(account));
    _prefs.setBool('signedIn', signedIn);
    notifyListeners();
  }

  void go(Screen v) {
    screen = v;
    _save();
  }

  void toggleTheme(Brightness now) {
    theme = now == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setString('theme', theme.name);
    notifyListeners();
  }

  // shortcut: kata sandi tidak dicek, ganti dengan server sebelum dirilis.
  void signIn(String id) {
    final field = id.contains('@') ? Field.email : Field.phone;
    if (!field.same(id, account.user[field]!)) account = Account.demo()..user[field] = id;
    shownPoints = account.points;
    go(Screen.beranda);
  }

  void signUp(Map<Field, String> user) {
    account = Account(user: user);
    shownPoints = 0;
    filter = null;
    go(Screen.beranda);
  }

  void setFilter(String name) {
    filter = filter == name ? null : name;
    notifyListeners();
  }

  void startDeposit([int? bank]) {
    cart = {};
    bankId = bank;
    go(Screen.barang);
  }

  void change(String item, int by) {
    cart[item] = max(0, (cart[item] ?? 0) + by);
    notifyListeners();
  }

  void chooseBank() {
    if (bank != null && rejected(bank!, cart).isNotEmpty) bankId = null;
    go(Screen.bank);
  }

  void pickBank(int id) {
    bankId = id;
    notifyListeners();
  }

  String _digits(int n) => List.generate(n, (_) => _random.nextInt(10)).join();
  String newCode() => _digits(6);

  void createDeposit() {
    deposit = Entry(
      title: bank!.name, bank: bank!.id, detail: describe(cart), points: estimate(cart), when: DateTime.now(),
      count: chosen(cart).fold(0, (n, i) => n + cart[i.id]!), code: 'STR-${_digits(4)}', pending: true,
    );
    account.history.insert(0, deposit!);
    go(Screen.kode);
  }

  void resume(Entry e) {
    deposit = e;
    go(Screen.kode);
  }

  void receiveDeposit() {
    if (!deposit!.pending) return;
    deposit!.pending = false;
    account.points += deposit!.points;
    go(Screen.selesai);
  }

  /// Mengembalikan kode voucher, atau null kalau poinnya kurang.
  String? redeem(Reward r) {
    if (account.points < r.cost) return null;
    account.points -= r.cost;
    account.history.insert(0, Entry(title: r.name, detail: 'Penukaran poin', points: -r.cost, when: DateTime.now()));
    _save();
    return '${_digits(4)}-${_digits(4)}';
  }

  void toggleNotify() {
    account.notify = !account.notify;
    _save();
  }

  void setField(Field f, String value) {
    account.user[f] = value;
    _save();
  }

  void setPhoto(Uint8List bytes) {
    account.photoBytes = bytes;
    _save();
  }
}

class App extends InheritedNotifier<AppState> {
  const App({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<App>()!.notifier!;
}
