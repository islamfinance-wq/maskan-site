import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskan/main.dart';
import 'package:maskan/screens.dart';
import 'package:maskan/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> start(WidgetTester t, Size size) async {
  SharedPreferences.setMockInitialValues({});
  await t.binding.setSurfaceSize(size);
  final s = AppState();
  await s.load();
  await t.pumpWidget(AppScope(notifier: s, child: const MaskanApp()));
  await t.pumpAndSettle();
  return s;
}

void main() {
  for (final size in [const Size(360, 740), const Size(412, 915)]) {
    testWidgets('full flow on ${size.width.toInt()}px', (t) async {
      final s = await start(t, size);

      // أول فتح: شاشة الدخول وفيها "المتابعة كزائر"
      expect(find.text('المتابعة كزائر'), findsOneWidget);
      await t.tap(find.text('المتابعة كزائر'));
      await t.pumpAndSettle();
      expect(find.text('شراء'), findsOneWidget);
      expect(find.byType(PropertyCard), findsWidgets);

      // القلب بيطلب تسجيل دخول
      await t.tap(find.descendant(of: find.byType(PropertyCard).first, matching: find.byType(FavButton)));
      await t.pumpAndSettle();
      expect(find.text('يُرجى تسجيل الدخول للمتابعة.'), findsOneWidget);

      // باسورد قصير = رسالة خطأ
      await t.tap(find.text('إنشاء حساب جديد'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).at(0), 'إسلام');
      await t.enterText(find.byType(TextField).at(1), 'a@b.com');
      await t.enterText(find.byType(TextField).at(2), '123');
      await t.tap(find.text('إنشاء الحساب'));
      await t.pumpAndSettle();
      expect(find.text('يجب ألا تقل كلمة المرور عن ٦ أحرف.'), findsOneWidget);

      await t.enterText(find.byType(TextField).at(2), '123456');
      await t.tap(find.text('إنشاء الحساب'));
      await t.pumpAndSettle();
      expect(s.me, 'a@b.com');
      expect(s.favs.length, 1);

      // الإنجليزي
      await t.tap(find.text('English').first);
      await t.pumpAndSettle();
      expect(find.text('Buy'), findsOneWidget);
      expect(Directionality.of(t.element(find.text('Buy'))), TextDirection.ltr);

      // التفاصيل + الصورة كاملة
      final card = find.descendant(of: find.byType(PropertyCard).first, matching: find.byType(Image));
      await t.ensureVisible(card);
      await t.pumpAndSettle();
      await t.tap(card);
      await t.pumpAndSettle();
      expect(find.text('Request a viewing'), findsOneWidget);
      // معرض الصور: ٥ صور، والسحب لليسار بيجيب الصورة التانية
      expect(find.text('1 / 5'), findsOneWidget);
      await t.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await t.pumpAndSettle();
      expect(find.text('2 / 5'), findsOneWidget);
      // ملء الشاشة بيفتح على نفس الصورة، والسحب فيه شغال، والرجوع بيحافظ على مكانك
      await t.tap(find.byTooltip('View full photo'));
      await t.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsWidgets);
      expect(find.text('2 / 5'), findsOneWidget);
      await t.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await t.pumpAndSettle();
      expect(find.text('3 / 5'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.text('3 / 5'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      // باقي التابات
      for (final tab in ['Favorites', 'Finance', 'Account']) {
        await t.tap(find.text(tab).last);
        await t.pumpAndSettle();
      }
      expect(find.text('Monthly'), findsNothing);
      await t.tap(find.text('List your property'));
      await t.pumpAndSettle();
      expect(find.text('Send request'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();

      // خروج ودخول تاني
      await t.ensureVisible(find.text('Sign out'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sign out'));
      await t.pumpAndSettle();
      expect(s.me, isNull);
      expect(s.signIn('a@b.com', 'wrong12'), 'errWrong');
      expect(s.signIn('a@b.com', '123456'), isNull);
      expect(s.favs.length, 1);
    });
  }
}
