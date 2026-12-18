import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'main.dart' show brand, ink;
import 'state.dart';

const soft = Color(0xFFF5F3EF);
const muted = Color(0xFF6B6F75);

/// لو المستخدم مش داخل، افتح شاشة الدخول. بترجع true لو بقى داخل.
Future<bool> ensureLogin(BuildContext context) async {
  final s = AppScope.of(context);
  if (s.me != null) return true;
  final ok = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => const AuthScreen(reason: 'needLogin')),
  );
  return ok == true;
}

// ====================== تسجيل الدخول ======================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.firstRun = false, this.reason});
  final bool firstRun;
  final String? reason;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool signUp = false;
  bool hidePw = true;
  String? error;
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final pwC = TextEditingController();

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    pwC.dispose();
    super.dispose();
  }

  void submit() {
    final s = AppScope.of(context);
    final e = signUp ? s.signUp(nameC.text, emailC.text, pwC.text) : s.signIn(emailC.text, pwC.text);
    if (e != null) {
      setState(() => error = e);
      return;
    }
    if (!widget.firstRun) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.firstRun,
        actions: [LangButton(), const SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            const Center(child: Logo(size: 72)),
            const SizedBox(height: 16),
            Text(s.tr('appName'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(s.tr('tagline'), textAlign: TextAlign.center, style: const TextStyle(color: muted)),
            const SizedBox(height: 28),
            Text(signUp ? s.tr('signUp') : s.tr('signIn'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            if (widget.reason != null) ...[
              const SizedBox(height: 6),
              Text(s.tr(widget.reason!), style: const TextStyle(color: brand, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 16),
            if (signUp) ...[
              TextField(controller: nameC, textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.name], decoration: InputDecoration(labelText: s.tr('name'))),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: emailC,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: s.tr('email')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pwC,
              obscureText: hidePw,
              textDirection: TextDirection.ltr,
              autofillHints: [signUp ? AutofillHints.newPassword : AutofillHints.password],
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(
                labelText: s.tr('password'),
                suffixIcon: IconButton(
                  icon: Icon(hidePw ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => hidePw = !hidePw),
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(s.tr(error!), style: const TextStyle(color: Color(0xFFC0392B))),
            ],
            const SizedBox(height: 18),
            FilledButton(onPressed: submit, child: Text(signUp ? s.tr('signUpBtn') : s.tr('signInBtn'))),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(signUp ? s.tr('haveAccount') : s.tr('noAccount'), style: const TextStyle(color: muted)),
                TextButton(
                  onPressed: () => setState(() {
                    signUp = !signUp;
                    error = null;
                  }),
                  child: Text(signUp ? s.tr('goSignIn') : s.tr('goSignUp'), style: const TextStyle(color: brand, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            if (widget.firstRun)
              OutlinedButton(onPressed: s.finishWelcome, child: Text(s.tr('guest'))),
            const SizedBox(height: 16),
            Text(s.tr('demoAuth'), textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ====================== الهيكل الرئيسي ======================
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(index: tab, children: const [ExploreTab(), FavoritesTab(), CalcScreen(embedded: true), AccountTab()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        indicatorColor: brand.withValues(alpha: .18),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.search), label: s.tr('explore')),
          NavigationDestination(
            icon: Badge(isLabelVisible: s.favs.isNotEmpty, label: Text(s.fmt(s.favs.length)), child: const Icon(Icons.favorite_border)),
            selectedIcon: const Icon(Icons.favorite),
            label: s.tr('favorites'),
          ),
          NavigationDestination(icon: const Icon(Icons.calculate_outlined), label: s.tr('finance')),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: s.tr('account')),
        ],
      ),
    );
  }
}

// ====================== الاستكشاف ======================
class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});
  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  String mode = 'بيع', city = 'الكل', type = 'الكل', sort = 'n';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = properties.where((p) => p.m == mode && (city == 'الكل' || p.c == city) && (type == 'الكل' || p.t == type)).toList()
      ..sort((a, b) => switch (sort) {
            'lo' => a.p.compareTo(b.p),
            'hi' => b.p.compareTo(a.p),
            'a' => b.a.compareTo(a.a),
            _ => b.id.compareTo(a.id),
          });
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 230,
          backgroundColor: ink,
          foregroundColor: Colors.white,
          title: Row(mainAxisSize: MainAxisSize.min, children: [const Logo(size: 30), const SizedBox(width: 10), Text(s.tr('appName'))]),
          actions: [LangButton(light: true), const SizedBox(width: 8)],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/img/1512917774080-9991f1c4c750.jpg', fit: BoxFit.cover),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xDD0A0C0F), Color(0x330A0C0F)]))),
              PositionedDirectional(
                start: 20,
                end: 20,
                bottom: 20,
                child: Text(s.tr('tagline'), style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.25)),
              ),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SegmentedButton<String>(
                segments: [ButtonSegment(value: 'بيع', label: Text(s.tr('buy'))), ButtonSegment(value: 'إيجار', label: Text(s.tr('rent')))],
                selected: {mode},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => mode = v.first),
              ),
              const SizedBox(height: 14),
              _Chips(label: s.tr('city'), values: ['الكل', ...cities], selected: city, onSelect: (v) => setState(() => city = v)),
              const SizedBox(height: 8),
              _Chips(label: s.tr('type'), values: ['الكل', ...types], selected: type, onSelect: (v) => setState(() => type = v)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: Text(
                    s.isAr ? '${s.fmt(list.length)} عقار' : '${list.length} ${list.length == 1 ? 'property' : 'properties'}',
                    style: const TextStyle(color: brand, fontWeight: FontWeight.w700),
                  ),
                ),
                DropdownButton<String>(
                  value: sort,
                  underline: const SizedBox(),
                  items: [
                    for (final k in ['n', 'lo', 'hi', 'a'])
                      DropdownMenuItem(value: k, child: Text(s.tr(const {'n': 'newest', 'lo': 'priceLow', 'hi': 'priceHigh', 'a': 'areaBig'}[k]!))),
                  ],
                  onChanged: (v) => setState(() => sort = v!),
                ),
              ]),
            ]),
          ),
        ),
        if (list.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: _Empty(text: s.tr('noResults')))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            sliver: SliverList.separated(
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 18),
              itemBuilder: (_, i) => PropertyCard(p: list[i]),
            ),
          ),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.label, required this.values, required this.selected, required this.onSelect});
  final String label;
  final List<String> values;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Center(child: Text('$label:  ', style: const TextStyle(color: muted, fontSize: 13))),
          for (final v in values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(s.w(v)),
                selected: v == selected,
                showCheckmark: false,
                selectedColor: ink,
                labelStyle: TextStyle(color: v == selected ? Colors.white : ink),
                onSelected: (_) => onSelect(v),
              ),
            ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, this.action});
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 16)),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ]),
      );
}

String priceText(AppState s, Property p) => '${s.fmt(p.p)} ${s.tr('sar')}${p.forSale ? '' : ' ${s.tr('perYear')}'}';

class PropertyCard extends StatelessWidget {
  const PropertyCard({super.key, required this.p});
  final Property p;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final fav = s.favs.contains(p.id);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DetailScreen(p: p))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset(p.asset, fit: BoxFit.cover),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: Row(children: [
                  _Badge(text: p.forSale ? s.tr('forSale') : s.tr('forRent')),
                  if (p.isNew) ...[const SizedBox(width: 6), _Badge(text: s.tr('new'), color: brand, fg: Colors.white)],
                ]),
              ),
              PositionedDirectional(top: 6, end: 6, child: FavButton(id: p.id, fav: fav)),
              if (p.photos.length > 1)
                PositionedDirectional(
                  bottom: 10,
                  end: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(color: const Color(0xA60A0C0F), borderRadius: BorderRadius.circular(99)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.photo_camera_outlined, size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(s.fmt(p.photos.length), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 10),
        Text(priceText(s, p), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(s.name(p), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Row(children: [const Icon(Icons.place_outlined, size: 16, color: muted), const SizedBox(width: 4), Expanded(child: Text(s.location(p), style: const TextStyle(color: muted)))]),
        const SizedBox(height: 8),
        Wrap(spacing: 14, runSpacing: 4, children: [
          if (p.r > 0) _Spec(icon: Icons.bed_outlined, text: '${s.fmt(p.r)} ${s.tr('beds')}'),
          if (p.ba > 0) _Spec(icon: Icons.bathtub_outlined, text: '${s.fmt(p.ba)} ${s.tr('baths')}'),
          _Spec(icon: Icons.square_foot, text: '${s.fmt(p.a)} ${s.tr('sqm')}'),
        ]),
      ]),
    );
  }
}

class FavButton extends StatelessWidget {
  const FavButton({super.key, required this.id, required this.fav, this.onImage = true});
  final int id;
  final bool fav;
  final bool onImage;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return IconButton(
      style: onImage ? IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .95)) : null,
      tooltip: s.tr('favorites'),
      icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? const Color(0xFFD64545) : ink),
      onPressed: () async {
        if (await ensureLogin(context)) s.toggleFav(id);
      },
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.color = Colors.white, this.fg = ink});
  final String text;
  final Color color, fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

class _Spec extends StatelessWidget {
  const _Spec({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 18, color: muted), const SizedBox(width: 4), Text(text, style: const TextStyle(color: muted))]);
}

// ====================== تفاصيل العقار ======================
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.p});
  final Property p;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final stats = [
      (s.fmt(p.a), s.tr('sqm')),
      (p.r > 0 ? s.fmt(p.r) : '—', s.tr('bedrooms')),
      (p.ba > 0 ? s.fmt(p.ba) : '—', s.tr('bathrooms')),
      (p.forSale ? s.fmt(p.p / p.a) : s.fmt(p.p / 12), p.forSale ? s.tr('perSqm') : s.tr('perMonth')),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.name(p), overflow: TextOverflow.ellipsis), actions: [FavButton(id: p.id, fav: s.favs.contains(p.id), onImage: false)]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PhotoGallery(p: p),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${s.w(p.t)} ${p.forSale ? s.tr('forSale') : s.tr('forRent')}', style: const TextStyle(color: brand, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(s.name(p), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Row(children: [const Icon(Icons.place_outlined, size: 18, color: muted), const SizedBox(width: 4), Expanded(child: Text(s.location(p), style: const TextStyle(color: muted)))]),
              const SizedBox(height: 10),
              Text(priceText(s, p), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.3,
                children: [
                  for (final (v, l) in stats)
                    Container(
                      decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE7E4DE)), borderRadius: BorderRadius.circular(12)),
                      alignment: Alignment.center,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(v, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                        Text(l, style: const TextStyle(color: muted, fontSize: 13)),
                      ]),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(s.tr('features'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final f in p.f) Chip(label: Text(s.w(f)), backgroundColor: soft, side: BorderSide.none),
              ]),
              const SizedBox(height: 22),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: brand),
                onPressed: () async {
                  if (!await ensureLogin(context) || !context.mounted) return;
                  showDialog<void>(
                    context: context,
                    builder: (c) => AlertDialog(
                      content: Text(s.tr('viewingSent')),
                      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(s.tr('ok')))],
                    ),
                  );
                },
                child: Text(s.tr('requestViewing')),
              ),
              if (p.forSale && !p.isLand) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CalcScreen(initialPrice: p.p.toDouble()))),
                  child: Text(s.tr('calcPayment')),
                ),
              ],
            ]),
          ),
        ],
      ),
    );
  }
}

/// معرض صور العقار: بيتقلّب يمين وشمال، والضغط بيفتح الصورة بملء الشاشة
class PhotoGallery extends StatefulWidget {
  const PhotoGallery({super.key, required this.p});
  final Property p;
  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  final ctrl = PageController();
  int i = 0;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  Future<void> openFull() async {
    final back = await Navigator.of(context).push<int>(MaterialPageRoute(builder: (_) => FullPhoto(p: widget.p, initial: i)));
    if (back != null && back != i && ctrl.hasClients) ctrl.jumpToPage(back);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final photos = widget.p.photos;
    return AspectRatio(
      aspectRatio: 3 / 2,
      child: Stack(fit: StackFit.expand, children: [
        PageView.builder(
          controller: ctrl,
          itemCount: photos.length,
          onPageChanged: (v) => setState(() => i = v),
          itemBuilder: (_, k) => GestureDetector(onTap: openFull, child: Image.asset(photos[k], fit: BoxFit.cover)),
        ),
        if (photos.length > 1) ...[
          PositionedDirectional(top: 12, start: 12, child: _Counter(text: '${s.fmt(i + 1)} / ${s.fmt(photos.length)}')),
          Positioned(left: 0, right: 0, bottom: 14, child: IgnorePointer(child: _Dots(n: photos.length, i: i))),
        ],
        PositionedDirectional(
          bottom: 8,
          end: 8,
          child: IconButton.filledTonal(
            tooltip: s.tr('viewFull'),
            style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: .95), foregroundColor: ink),
            onPressed: openFull,
            icon: const Icon(Icons.open_in_full, size: 20),
          ),
        ),
      ]),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: const Color(0xA60A0C0F), borderRadius: BorderRadius.circular(99)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
      );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.n, required this.i});
  final int n, i;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var k = 0; k < n; k++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: k == i ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(color: k == i ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(4)),
            ),
        ],
      );
}

class FullPhoto extends StatefulWidget {
  const FullPhoto({super.key, required this.p, this.initial = 0});
  final Property p;
  final int initial;
  @override
  State<FullPhoto> createState() => _FullPhotoState();
}

class _FullPhotoState extends State<FullPhoto> {
  late final ctrl = PageController(initialPage: widget.initial);
  late int i = widget.initial;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final photos = widget.p.photos;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(i);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: photos.length > 1 ? Text('${s.fmt(i + 1)} / ${s.fmt(photos.length)}') : null,
        ),
        body: Stack(children: [
          PageView.builder(
            controller: ctrl,
            itemCount: photos.length,
            onPageChanged: (v) => setState(() => i = v),
            itemBuilder: (_, k) => InteractiveViewer(maxScale: 5, child: Center(child: Image.asset(photos[k], fit: BoxFit.contain))),
          ),
          if (photos.length > 1) Positioned(left: 0, right: 0, bottom: 28, child: IgnorePointer(child: _Dots(n: photos.length, i: i))),
        ]),
      ),
    );
  }
}

// ====================== المفضلة ======================
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = properties.where((p) => s.favs.contains(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('favorites'))),
      body: s.me == null
          ? _Empty(text: s.tr('favsNeedLogin'), action: FilledButton(onPressed: () => ensureLogin(context), child: Text(s.tr('signIn'))))
          : list.isEmpty
              ? _Empty(text: s.tr('noFavs'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 18),
                  itemBuilder: (_, i) => PropertyCard(p: list[i]),
                ),
    );
  }
}

// ====================== حاسبة التمويل ======================
class CalcScreen extends StatefulWidget {
  const CalcScreen({super.key, this.initialPrice, this.embedded = false});
  final double? initialPrice;
  final bool embedded;
  @override
  State<CalcScreen> createState() => _CalcScreenState();
}

class _CalcScreenState extends State<CalcScreen> {
  late double price = math.min(widget.initialPrice ?? 1500000, 5000000);
  double down = 10, years = 25, rate = 4.5;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final loan = price * (1 - down / 100), n = years * 12, i = rate / 100 / 12;
    final m = i > 0 ? loan * i / (1 - math.pow(1 + i, -n)) : loan / n;
    final total = m * n, profit = total - loan;
    String sar(num v) => '${s.fmt(v)} ${s.tr('sar')}';

    Widget slider(String label, String value, double v, double min, double max, int div, ValueChanged<double> on) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [Expanded(child: Text(label)), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]),
            Slider(value: v, min: min, max: max, divisions: div, activeColor: brand, onChanged: (x) => setState(() => on(x))),
          ],
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.tr('calcTitle'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(s.tr('calcSub'), style: const TextStyle(color: muted)),
        const SizedBox(height: 16),
        slider(s.tr('propPrice'), sar(price), price, 300000, 5000000, 94, (x) => price = x),
        slider(s.tr('down'), '${s.fmt(down)}${s.isAr ? '٪' : '%'}', down, 0, 50, 10, (x) => down = x),
        slider(s.tr('term'), '${s.fmt(years)} ${s.tr('years')}', years, 5, 30, 25, (x) => years = x),
        slider(s.tr('rate'), '${s.fmt(rate, decimals: 1)}${s.isAr ? '٪' : '%'}', rate, 2, 8, 60, (x) => rate = (x * 10).round() / 10),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.tr('monthly'), style: const TextStyle(color: Color(0xFFAAB1BA))),
            const SizedBox(height: 4),
            Text('${s.fmt(m)} ${s.tr('perMonth')}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                height: 10,
                child: Row(children: [
                  Expanded(flex: math.max(1, (loan / total * 1000).round()), child: Container(color: Colors.white)),
                  Expanded(flex: math.max(1, (profit / total * 1000).round()), child: Container(color: brand)),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            for (final (l, v) in [(s.tr('loan'), loan), (s.tr('profit'), profit), (s.tr('total'), total)])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text(l, style: const TextStyle(color: Color(0xFFAAB1BA)))),
                  Text(sar(v), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }
}

// ====================== الحساب ======================
class AccountTab extends StatelessWidget {
  const AccountTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('account'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(16)),
          child: s.me == null
              ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(s.tr('guestTitle'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => ensureLogin(context), child: Text(s.tr('signIn'))),
                ])
              : Row(children: [
                  CircleAvatar(radius: 26, backgroundColor: brand, child: Text(s.myName.characters.first, style: const TextStyle(color: Colors.white, fontSize: 22))),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.isAr ? 'أهلاً، ${s.myName}' : 'Welcome, ${s.myName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text(s.me!, textDirection: TextDirection.ltr, style: const TextStyle(color: muted)),
                    ]),
                  ),
                ]),
        ),
        const SizedBox(height: 12),
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(s.tr('language')),
          trailing: SegmentedButton<String>(
            segments: const [ButtonSegment(value: 'ar', label: Text('عربي')), ButtonSegment(value: 'en', label: Text('English'))],
            selected: {s.lang},
            showSelectedIcon: false,
            onSelectionChanged: (v) => s.setLang(v.first),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.add_home_outlined),
          title: Text(s.tr('listProperty')),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SellScreen())),
        ),
        if (s.me != null)
          ListTile(leading: const Icon(Icons.logout), title: Text(s.tr('signOut')), onTap: s.signOut),
        const SizedBox(height: 20),
        Text(s.tr('demoNote'), textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 13)),
      ]),
    );
  }
}

// ====================== اعرض عقارك ======================
class SellScreen extends StatefulWidget {
  const SellScreen({super.key});
  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final form = GlobalKey<FormState>();
  late final nameC = TextEditingController(text: AppScope.of(context).myName);
  final phoneC = TextEditingController(), districtC = TextEditingController(), notesC = TextEditingController();
  String type = 'فيلا', purpose = 'بيع', city = 'الخبر';
  bool sent = false;

  @override
  void dispose() {
    nameC.dispose();
    phoneC.dispose();
    districtC.dispose();
    notesC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    String? req(String? v) => (v == null || v.trim().isEmpty) ? s.tr('required') : null;
    Widget drop(String label, String value, List<String> items, ValueChanged<String> on) => DropdownButtonFormField<String>(
          initialValue: value,
          decoration: InputDecoration(labelText: label),
          items: [for (final i in items) DropdownMenuItem(value: i, child: Text(s.w(i)))],
          onChanged: (v) => setState(() => on(v!)),
        );
    const gap = SizedBox(height: 12);
    return Scaffold(
      appBar: AppBar(title: Text(s.tr('listProperty'))),
      body: sent
          ? _Empty(text: '${s.tr('sentTitle')}\n\n${s.tr('sentBody')}', action: FilledButton(onPressed: () => Navigator.pop(context), child: Text(s.tr('ok'))))
          : Form(
              key: form,
              child: ListView(padding: const EdgeInsets.all(20), children: [
                Text(s.tr('sellSub'), style: const TextStyle(color: muted)),
                const SizedBox(height: 16),
                TextFormField(controller: nameC, decoration: InputDecoration(labelText: s.tr('name')), validator: req),
                gap,
                TextFormField(controller: phoneC, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: s.tr('mobile')), validator: req),
                gap,
                drop(s.tr('type'), type, types, (v) => type = v),
                gap,
                drop(s.tr('purpose'), purpose, const ['بيع', 'إيجار'], (v) => purpose = v),
                gap,
                drop(s.tr('city'), city, cities, (v) => city = v),
                gap,
                TextFormField(controller: districtC, decoration: InputDecoration(labelText: s.tr('districtField'))),
                gap,
                TextFormField(controller: notesC, maxLines: 3, decoration: InputDecoration(labelText: s.tr('notes'))),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () async {
                    if (!form.currentState!.validate()) return;
                    if (await ensureLogin(context)) setState(() => sent = true);
                  },
                  child: Text(s.tr('send')),
                ),
              ]),
            ),
    );
  }
}

// ====================== عناصر صغيرة ======================
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 34});
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * .26),
        child: Image.asset('assets/icon.png', width: size, height: size),
      );
}

class LangButton extends StatelessWidget {
  const LangButton({super.key, this.light = false});
  final bool light;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: light ? Colors.white : ink),
      onPressed: () => s.setLang(s.isAr ? 'en' : 'ar'),
      child: Text(s.isAr ? 'English' : 'عربي', style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
