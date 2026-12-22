// Plays the app through six short scenes and records them for the preview
// video, plus the still pictures that go with it. tool/preview/render.sh runs
// this and joins the scenes.
//
// PREVIEW_OUT names the folder for the results. Without it the scenes only
// play, which checks that every step still works.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembar/app.dart';
import 'package:lembar/charts/pace_chart.dart';
import 'package:lembar/data/models.dart';
import 'package:lembar/data/store.dart';
import 'package:lembar/guilloche/guilloche.dart';
import 'package:lembar/guilloche/rosette.dart';
import 'package:lembar/icons/lembar_icon.dart';
import 'package:lembar/nav.dart';
import 'package:lembar/screens/shell.dart';
import 'package:lembar/theme/type.dart';
import 'package:lembar/widgets/pressable.dart';
import 'package:lembar/widgets/wallet_skin.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/support.dart';
import 'recorder.dart';
import 'stage.dart';

final _out = Platform.environment['PREVIEW_OUT'];

/// Language of the headlines in the scene being played.
var _english = false;

String _say(String id, String en) => _english ? en : id;

const _ink = Color(0xFF08291D);

SheetSkin _sheet(Wallet wallet) {
  final skin = WalletSkin.of(wallet);
  return SheetSkin(skin.base, skin.light, skin.ink, skin.line);
}

Future<void> _prepare(WidgetTester tester) async {
  tester.view
    ..physicalSize = stageSize
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  debugDisableShadows = false;
}

Widget _root(GlobalKey boundary, Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: RepaintBoundary(
    key: boundary,
    child: SizedBox.fromSize(size: stageSize, child: child),
  ),
);

/// Plays one scene in both languages. [build] gets the seconds since the scene
/// began and one store per phone.
void _scene(
  String name, {
  required Widget Function(double now, List<LembarStore> stores) build,
  void Function(List<LembarStore> stores)? arrange,
  bool opened = false,
  required Future<void> Function(Recorder r) play,
}) {
  for (final lang in ['id', 'en']) {
    testWidgets('$lang $name', timeout: const Timeout(Duration(minutes: 10)), (tester) async {
      _english = lang == 'en';
      await _prepare(tester);
      final stores = List.generate(3, (_) => LembarStore());
      arrange?.call(stores);
      final r = Recorder(tester, _out == null ? null : File('$_out/$lang/$name.mkv'));
      await tester.pumpWidget(
        _root(
          r.boundary,
          ValueListenableBuilder(
            valueListenable: r.clock,
            builder: (_, now, _) => Stack(
              fit: StackFit.expand,
              children: [
                build(now, stores),
                IgnorePointer(child: CustomPaint(painter: FingerPainter(r.finger.at, r.finger.press))),
              ],
            ),
          ),
        ),
      );
      // Skips the opening animation when the scene picks up in the middle.
      if (opened) await tester.pump(const Duration(seconds: 2));
      await r.start();
      await play(r);
      await r.finish();
      debugDisableShadows = true;
    });
  }
}

/// Headline on the left, live phone on the right.
Widget _feature(double now, SheetSkin skin, String headline, Widget app) => Sheet(
  skin: skin,
  t: enter(now, 0, .8),
  child: Stack(
    children: [
      Positioned(
        left: 140,
        width: 900,
        top: 0,
        bottom: 0,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Headline(headline, color: skin.ink, t: enter(now, .3)),
        ),
      ),
      Positioned(
        right: 190,
        top: 48,
        child: Phone(barColor: _ink, child: app),
      ),
    ],
  ),
);

final _addButton = find.byWidgetPredicate((w) => w is Pressable && w.label == 'Catat transaksi');

void _go(WidgetTester tester, AppTab tab) => tester.element(find.byType(Shell)).goTab(tab);

void main() {
  setUpAll(loadFonts);

  _scene(
    '1-pembuka',
    build: (now, _) => ColoredBox(
      color: SheetSkin.emerald.base,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 200,
            child: MediaQuery(
              // Keeps the finished lines sharp at this size.
              data: const MediaQueryData(devicePixelRatio: 2),
              child: Transform.scale(
                scale: 700 / 380,
                child: Rosette(
                  size: 380,
                  strokeWidth: .8,
                  rings: [
                    (ringSpec(172, 13, 40), Colors.white),
                    (ringSpec(142, 17, 28), const Color(0xFF07734C)),
                    (ringSpec(109, 16, 20), const Color(0xFFFFF0A8)),
                    (ringSpec(78, 14, 14), Colors.white),
                  ],
                  progress: (i) => Curves.easeInOutCubic.transform(enter(now, .1 + (3 - i) * .14, 1.5)),
                ),
              ),
            ),
          ),
          Positioned(
            top: 290,
            child: Opacity(
              opacity: settle(now, 0).clamp(0, 1),
              child: Transform.scale(
                scale: .6 + .4 * settle(now, 0),
                child: const LembarLogo(size: 200, seal: Colors.white, sheet: Color(0xFF067F54)),
              ),
            ),
          ),
          Positioned(
            top: 764,
            child: Column(
              children: [
                Headline('Lembar', color: _ink, t: enter(now, .7), size: 132),
                const SizedBox(height: 14),
                Opacity(
                  opacity: enter(now, 1.1, .5),
                  child: Text(
                    _say('Uangmu, lembar demi lembar.', 'Your money, sheet by sheet.'),
                    style: AppType.text(36, weight: 600, color: const Color(0xFF0B4430)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    play: (r) => r.until(3.1),
  );

  _scene(
    '2-beranda',
    build: (now, stores) => _feature(
      now,
      _sheet(Wallet.savings),
      _say('Semua dompet, satu tumpukan', 'Every wallet, one stack'),
      LembarApp(store: stores.first, home: const Shell()),
    ),
    play: (r) async {
      await r.until(1.7);
      await r.tap(find.text('Tunai'));
      await r.wait(.75);
      await r.tap(find.text('Dompet digital'));
      await r.wait(.8);
      await r.scroll(find.text('Total saldo'), 518, 1.4);
      await r.wait(1.2);
    },
  );

  _scene(
    '3-catat',
    build: (now, stores) => _feature(
      now,
      _sheet(Wallet.digital),
      _say('Catat sekali, semua angka ikut berubah', 'Log it once, every number follows'),
      LembarApp(store: stores.first, home: const Shell()),
    ),
    opened: true,
    play: (r) async {
      await r.until(1.2);
      await r.tap(_addButton);
      await r.wait(.45);
      for (final key in ['4', '5', '000']) {
        await r.tap(find.text(key));
        await r.wait(.08);
      }
      await r.wait(.2);
      await r.tap(find.text('Transport'));
      await r.wait(.35);
      await r.tap(find.text('Simpan'));
      await r.wait(2.2);
    },
  );

  _scene(
    '4-analitik',
    build: (now, stores) => _feature(
      now,
      _sheet(Wallet.main),
      _say('Tahu ke mana uang pergi', 'See where the money goes'),
      LembarApp(store: stores.first, home: const Shell()),
    ),
    opened: true,
    play: (r) async {
      await r.until(.35);
      _go(r.tester, AppTab.analytics);
      await r.until(2);
      final chart = r.tester.getRect(find.byType(PaceChart));
      Offset day(int d) => Offset(chart.left + chart.width * (d - .6) / 32.5, chart.top + chart.height * .84);
      await r.drag(day(21), [(day(7), 1.1), (day(16), .8)]);
      await r.wait(.25);
      await r.scroll(find.text('Ke mana uangnya'), 340, 1);
      await r.wait(.35);
      await r.tap(find.text('Belanja'));
      await r.wait(.9);
      await r.scroll(find.text('Ke mana uangnya'), 620, 1.2);
      await r.wait(1.1);
    },
  );

  _scene(
    '5-target',
    build: (now, stores) => _feature(
      now,
      _sheet(Wallet.cash),
      _say('Isi target sampai penuh', 'Fill your goal, line by line'),
      LembarApp(store: stores.first, home: const Shell()),
    ),
    opened: true,
    play: (r) async {
      await r.until(.35);
      _go(r.tester, AppTab.plan);
      await r.until(2);
      await r.tap(find.text('Target'));
      await r.wait(.9);
      await r.tap(find.text('Labuan Bajo'));
      await r.wait(2.1);
      await r.tap(find.text('Tambah setoran'));
      await r.wait(1.9);
    },
  );

  _scene(
    '6-penutup',
    arrange: (stores) => stores[1].toggleDark(),
    build: (now, stores) => Sheet(
      skin: SheetSkin.emerald,
      t: enter(now, 0, .8),
      rings: const Offset(960, 560),
      child: Stack(
        children: [
          for (final (i, tab) in const [AppTab.analytics, AppTab.home, AppTab.plan].indexed)
            Positioned(
              left: 910 + i * 330,
              top: const [250.0, 150.0, 250.0][i] + 220 * (1 - settle(now, .25 + i * .1, .9)),
              child: Phone(
                scale: .74,
                barColor: i == 1 ? const Color(0xFFF2FFF8) : _ink,
                child: _TabOnce(
                  tab: tab,
                  child: LembarApp(store: stores[i], home: const Shell()),
                ),
              ),
            ),
          Positioned(
            left: 130,
            width: 740,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Opacity(
                  opacity: enter(now, .3, .4),
                  child: const LembarLogo(size: 120, seal: Colors.white, sheet: Color(0xFF067F54)),
                ),
                const SizedBox(height: 28),
                Headline('Lembar', color: _ink, t: enter(now, .4), size: 132),
                const SizedBox(height: 22),
                Opacity(
                  opacity: enter(now, .8, .5),
                  child: Text(
                    _say(
                      'Aplikasi keuangan pribadi,\ndibuat dengan Flutter.\nSemua data contoh.',
                      'A personal finance app,\nbuilt with Flutter.\nAll data is sample data.',
                    ),
                    style: AppType.text(36, weight: 600, height: 1.45, color: const Color(0xFF0B4430)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    play: (r) => r.until(4.6),
  );

  // Still pictures: three phones side by side, for the site and its gallery.
  void still(String name, SheetSkin skin, List<_Shot> shots, {Size size = const Size(1600, 1000)}) =>
      testWidgets('gambar $name', skip: _out == null, (tester) async {
        await _prepare(tester);
        tester.view.physicalSize = size;
        final boundary = GlobalKey();
        final phones = [for (final (i, _) in shots.indexed) GlobalKey(debugLabel: '$i')];
        const width = 410 * 1.1;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: boundary,
              child: Sheet(
                skin: skin,
                t: 1,
                rings: Offset(size.width / 2, size.height / 2),
                child: Stack(
                  children: [
                    for (final (i, shot) in shots.indexed)
                      Positioned(
                        left: size.width / 2 + (i - (shots.length - 1) / 2) * (width + 36) - width / 2,
                        top: i.isEven && shots.length == 3 ? 150 : 72,
                        child: KeyedSubtree(
                          key: phones[i],
                          child: Phone(
                            scale: 1.1,
                            barColor: shot.dark ? const Color(0xFFF2FFF8) : _ink,
                            child: _TabOnce(
                              tab: shot.tab,
                              child: LembarApp(store: shot.store, home: const Shell()),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        for (final (i, shot) in shots.indexed) {
          await shot.then?.call(tester, (finder) => find.descendant(of: find.byKey(phones[i]), matching: finder));
        }
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 1));
        await tester.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await render.toImage();
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$_out/$name.png')
            ..parent.createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
        debugDisableShadows = true;
      });

  Future<void> open(WidgetTester tester, Finder target) async {
    await tester.tap(target.first);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
  }

  void scroll(WidgetTester tester, Finder inside, double distance) =>
      Scrollable.of(tester.element(inside.first)).position.jumpTo(distance);

  still('lembar', SheetSkin.emerald, size: stageSize, [
    _Shot(AppTab.analytics),
    _Shot(AppTab.home),
    _Shot(
      AppTab.plan,
      then: (t, inside) async {
        await open(t, inside(find.text('Target')));
        await open(t, inside(find.text('Labuan Bajo')));
      },
    ),
  ]);
  still('lembar-beranda', _sheet(Wallet.savings), [
    _Shot(AppTab.home, then: (t, inside) async => scroll(t, inside(find.text('Total saldo')), 518)),
    _Shot(AppTab.home, then: (t, inside) => open(t, inside(find.text('Tunai')))),
    _Shot(AppTab.home, then: (t, inside) => open(t, inside(find.text('Pindah dana')))),
  ]);
  still('lembar-catat', _sheet(Wallet.digital), [
    _Shot(AppTab.transactions),
    _Shot(
      AppTab.home,
      then: (t, inside) async {
        await open(t, inside(_addButton));
        for (final key in ['4', '5', '000', 'Transport']) {
          await open(t, inside(find.text(key)));
        }
      },
    ),
    _Shot(AppTab.transactions, then: (t, inside) => open(t, inside(find.text('Kopi Senja')))),
  ]);
  still('lembar-analitik', _sheet(Wallet.main), [
    _Shot(AppTab.analytics, then: (t, inside) async => scroll(t, inside(find.text('Ke mana uangnya')), 372)),
    _Shot(AppTab.analytics),
    _Shot(AppTab.analytics, then: (t, inside) async => scroll(t, inside(find.text('Ke mana uangnya')), 1130)),
  ]);
  still('lembar-target', _sheet(Wallet.cash), [
    _Shot(AppTab.plan),
    _Shot(
      AppTab.plan,
      then: (t, inside) async {
        await open(t, inside(find.text('Target')));
        await open(t, inside(find.text('Dana darurat')));
      },
    ),
    _Shot(AppTab.plan, then: (t, inside) => open(t, inside(find.text('Target')))),
  ]);
  still('lembar-gelap', SheetSkin.emerald, [
    _Shot(AppTab.analytics, dark: true),
    _Shot(AppTab.home, dark: true),
    _Shot(AppTab.plan, dark: true),
  ]);
}

/// One phone in a still picture. [then] brings it to the wanted state.
class _Shot {
  _Shot(this.tab, {this.dark = false, this.then}) {
    if (dark) store.toggleDark();
  }

  final AppTab tab;
  final bool dark;
  final Future<void> Function(WidgetTester tester, Finder Function(Finder finder) inside)? then;
  final store = LembarStore();
}

/// Opens [tab] right after the app inside has been built.
class _TabOnce extends StatefulWidget {
  const _TabOnce({required this.tab, required this.child});

  final AppTab tab;
  final Widget child;

  @override
  State<_TabOnce> createState() => _TabOnceState();
}

class _TabOnceState extends State<_TabOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Element? shell;
      void visit(Element e) => e.widget is Shell ? shell = e : e.visitChildren(visit);
      (context as Element).visitChildren(visit);
      shell?.goTab(widget.tab);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
