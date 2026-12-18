import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'strings.dart';

/// حالة التطبيق: اللغة + الحسابات (تجريبي، محفوظة على الموبايل) + المفضلة
class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;
  String lang = 'ar';
  bool seenWelcome = false;
  Map<String, dynamic> _users = {};
  String? me;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    lang = _prefs.getString('lang') ?? 'ar';
    seenWelcome = _prefs.getBool('seenWelcome') ?? false;
    _users = jsonDecode(_prefs.getString('users') ?? '{}') as Map<String, dynamic>;
    me = _prefs.getString('me');
    if (me != null && !_users.containsKey(me)) me = null;
  }

  bool get isAr => lang == 'ar';
  String tr(String key) => (strings[key] ?? [key, key])[isAr ? 0 : 1];
  String w(String ar) => isAr ? ar : (dataEn[ar] ?? ar);
  String name(Property p) => isAr ? p.n : p.ne;
  String location(Property p) => isAr ? '${p.c}، حي ${p.d}' : '${w(p.d)}, ${w(p.c)}';

  /// 1234567 -> "١٬٢٣٤٬٥٦٧" بالعربي أو "1,234,567" بالإنجليزي
  String fmt(num n, {int decimals = 0}) {
    final neg = n < 0;
    final parts = n.abs().toStringAsFixed(decimals).split('.');
    final s = parts[0];
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(isAr ? '٬' : ',');
      b.write(s[i]);
    }
    var r = (neg ? '-' : '') + b.toString() + (parts.length > 1 ? (isAr ? '٫' : '.') + parts[1] : '');
    if (isAr) {
      const d = '٠١٢٣٤٥٦٧٨٩';
      r = r.split('').map((c) {
        final u = c.codeUnitAt(0);
        return (u >= 48 && u <= 57) ? d[u - 48] : c;
      }).join();
    }
    return r;
  }

  void setLang(String l) {
    lang = l;
    _prefs.setString('lang', l);
    notifyListeners();
  }

  void finishWelcome() {
    seenWelcome = true;
    _prefs.setBool('seenWelcome', true);
    notifyListeners();
  }

  // ===== الحسابات =====
  String get myName => me == null ? '' : (_users[me]['n'] as String);

  String _hash(String pw) => sha256.convert(utf8.encode('maskan:$pw')).toString();

  void _saveUsers() => _prefs.setString('users', jsonEncode(_users));

  String? _check(String email, String pw) {
    if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)) return 'errEmail';
    if (pw.length < 6) return 'errPass';
    return null;
  }

  /// بترجع مفتاح رسالة الخطأ، أو null لو نجح
  String? signUp(String name, String email, String pw) {
    email = email.trim().toLowerCase();
    if (name.trim().isEmpty) return 'errName';
    final e = _check(email, pw);
    if (e != null) return e;
    if (_users.containsKey(email)) return 'errExists';
    _users[email] = {'n': name.trim(), 'h': _hash(pw), 'favs': <int>[]};
    _saveUsers();
    _login(email);
    return null;
  }

  String? signIn(String email, String pw) {
    email = email.trim().toLowerCase();
    final e = _check(email, pw);
    if (e != null) return e;
    final u = _users[email];
    if (u == null || u['h'] != _hash(pw)) return 'errWrong';
    _login(email);
    return null;
  }

  void _login(String email) {
    me = email;
    _prefs.setString('me', email);
    finishWelcome();
  }

  void signOut() {
    me = null;
    _prefs.remove('me');
    notifyListeners();
  }

  // ===== المفضلة (لكل حساب) =====
  Set<int> get favs => me == null ? <int>{} : Set<int>.from((_users[me]['favs'] as List).map((e) => e as int));

  void toggleFav(int id) {
    if (me == null) return;
    final f = favs;
    f.contains(id) ? f.remove(id) : f.add(id);
    _users[me]['favs'] = f.toList();
    _saveUsers();
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
