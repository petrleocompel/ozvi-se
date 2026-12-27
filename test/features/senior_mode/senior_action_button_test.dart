import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_action_button.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

import '../../helpers/pump_fluxer_app.dart';

Future<void> _pumpButton(
  WidgetTester tester, {
  required double width,
  required bool stacked,
}) => tester.pumpWidget(
  pumpFluxerApp(
    child: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: SeniorActionButton(
            label: 'Videohovor',
            icon: PhosphorIconsFill.videoCamera,
            stacked: stacked,
            onPressed: () {},
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final bool stacked in <bool>[false, true]) {
    testWidgets(
      'a narrow ${stacked ? 'stacked' : 'side by side'} button keeps its '
      'whole label',
      (tester) async {
        await _pumpButton(tester, width: 96, stacked: stacked);
        final RenderParagraph label = tester.renderObject<RenderParagraph>(
          find.text('Videohovor'),
        );
        expect(label.didExceedMaxLines, isFalse);
        expect(
          tester.getSize(find.byType(SeniorActionButton)).width,
          lessThanOrEqualTo(96),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a stacked button puts the icon above the label', (tester) async {
    await _pumpButton(tester, width: 120, stacked: true);
    expect(
      tester.getCenter(find.byType(PhosphorIcon)).dy,
      lessThan(tester.getCenter(find.text('Videohovor')).dy),
    );
  });
}
