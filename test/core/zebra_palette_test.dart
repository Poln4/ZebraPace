import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zebrapace_app/app.dart' show applyHighContrast;
import 'package:zebrapace_app/core/theme/zebra_theme.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  void expectAtLeast(Color fg, Color bg, double min, String what) =>
      expect(contrast(fg, bg), greaterThanOrEqualTo(min), reason: '$what: ${contrast(fg, bg).toStringAsFixed(2)}:1');

  group('normal palette meets WCAG AA (4.5:1) for every text colour', () {
    const p = ZebraPalette.normal;
    for (final bg in [p.bg, p.paper]) {
      test('on ${bg.toARGB32().toRadixString(16)}', () {
        expectAtLeast(p.black, bg, 4.5, 'text');
        expectAtLeast(p.secondaryText, bg, 4.5, 'captions');
        expectAtLeast(p.brandTealText, bg, 4.5, 'teal text');
        expectAtLeast(p.success, bg, 4.5, 'success');
        expectAtLeast(p.danger, bg, 4.5, 'danger');
      });
    }
  });

  group('high contrast meets AAA (7:1) for text and 7:1 for edges', () {
    const p = ZebraPalette.highContrast;
    for (final bg in [p.bg, p.paper]) {
      test('on ${bg.toARGB32().toRadixString(16)}', () {
        expectAtLeast(p.black, bg, 7, 'text');
        expectAtLeast(p.secondaryText, bg, 7, 'captions');
        expectAtLeast(p.brandTealText, bg, 7, 'teal text');
        expectAtLeast(p.success, bg, 7, 'success');
        expectAtLeast(p.danger, bg, 7, 'danger');
        expectAtLeast(p.edge, bg, 7, 'card edges');
      });
    }
  });

  test('text on every fill stays readable in both looks', () {
    for (final fill in [ZebraColors.brandTeal, ZebraColors.teal, ZebraColors.sand, ZebraColors.cardBorder]) {
      expectAtLeast(ZebraColors.onColor, fill, 4.5, 'onColor on fill');
    }
  });

  group('switching', () {
    tearDown(() => ZebraColors.useHighContrast(false));

    testWidgets('turning it on repaints existing widgets in place, state kept', (tester) async {
      await tester.pumpWidget(const CupertinoApp(home: _Probe()));
      expect(tester.widget<Text>(find.text('caption')).style!.color, ZebraPalette.normal.secondaryText);
      await tester.tap(find.text('count 0'));
      await tester.pump();

      applyHighContrast(setting: true, system: false);
      await tester.pump(); // runs the post-frame rebuild
      await tester.pump(); // the rebuilt frame

      expect(ZebraColors.highContrast, isTrue);
      expect(tester.widget<Text>(find.text('caption')).style!.color, ZebraPalette.highContrast.secondaryText);
      expect(find.text('count 1'), findsOneWidget); // no remount
    });

    test('the phone setting alone turns it on; both off turns it off', () {
      applyHighContrast(setting: false, system: true);
      expect(ZebraColors.highContrast, isTrue);
      applyHighContrast(setting: false, system: false);
      expect(ZebraColors.highContrast, isFalse);
    });
  });
}

/// A const parent over a palette-reading child: the case that wouldn't
/// repaint without the in-place rebuild.
class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  int count = 0;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          GestureDetector(onTap: () => setState(() => count++), child: Text('count $count')),
          const _Caption(),
        ],
      );
}

class _Caption extends StatelessWidget {
  const _Caption();

  @override
  Widget build(BuildContext context) =>
      Text('caption', style: TextStyle(color: ZebraColors.secondaryText));
}
