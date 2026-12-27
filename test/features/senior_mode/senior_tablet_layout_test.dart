import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_home.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/input_modality_provider.dart';

const Size _phoneLandscape = Size(956, 440);
const Size _tabletMiniPortrait = Size(744, 1133);
const Size _tabletPortrait = Size(820, 1180);
const Size _tabletLandscape = Size(1180, 820);
const Size _largeTabletLandscape = Size(1376, 1032);

class _MousePrimary extends InputModalityNotifier {
  @override
  bool build() => false;
}

void main() {
  group('handheld-only layout', () {
    test('a tablet held sideways is the desktop shell without it', () {
      expect(layoutModeOfSize(_tabletLandscape), LayoutMode.tablet);
      expect(isPinnedSidebarLayoutSize(_tabletLandscape), isFalse);
    });

    test('keeps the list beside the conversation at every tablet size', () {
      for (final Size size in const <Size>[
        _tabletMiniPortrait,
        _tabletPortrait,
        _tabletLandscape,
        _largeTabletLandscape,
      ]) {
        expect(
          layoutModeOfSize(size, handheldOnly: true),
          LayoutMode.mobile,
          reason: '$size',
        );
        expect(
          isPinnedSidebarLayoutSize(size, handheldOnly: true),
          isTrue,
          reason: '$size',
        );
      }
    });

    test('wins over a mouse', () {
      expect(
        layoutModeOfSize(
          _tabletLandscape,
          desktopPointer: true,
          handheldOnly: true,
        ),
        LayoutMode.mobile,
      );
    });

    test('leaves a phone held sideways one screen at a time', () {
      expect(
        isPinnedSidebarLayoutSize(_phoneLandscape, handheldOnly: true),
        isFalse,
      );
    });

    Future<String> resolve(
      WidgetTester tester, {
      required bool senior,
      required Size size,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [inputModalityProvider.overrideWith(_MousePrimary.new)],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(size: size),
              child: HandheldLayoutScope(
                enabled: senior,
                child: DesktopPointerUiScope(
                  forceTouch: senior,
                  child: Builder(
                    builder: (BuildContext context) => Text(
                      '${layoutModeOfContext(context).name} '
                      'pinned=${isPinnedSidebarLayout(context)} '
                      'pointer=${usesDesktopPointerUi(context)}',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.byType(Text)).data!;
    }

    testWidgets('a mouse on a tablet turns the app into the desktop one', (
      WidgetTester tester,
    ) async {
      expect(
        await resolve(tester, senior: false, size: _tabletLandscape),
        'desktop pinned=false pointer=true',
      );
    });

    testWidgets('senior mode keeps the touch layout with a mouse attached', (
      WidgetTester tester,
    ) async {
      expect(
        await resolve(tester, senior: true, size: _tabletLandscape),
        'mobile pinned=true pointer=false',
      );
    });
  });

  group('seniorPeoplePanelWidth', () {
    test('never goes under the width the tiles need', () {
      expect(seniorPeoplePanelWidth(_tabletMiniPortrait), 340);
      expect(seniorPeoplePanelWidth(_tabletPortrait), 340);
    });

    test('grows with the screen up to a limit', () {
      expect(seniorPeoplePanelWidth(_tabletLandscape), closeTo(424.8, 0.01));
      expect(seniorPeoplePanelWidth(_largeTabletLandscape), 460);
    });

    test('leaves the conversation its minimum on the narrowest tablet', () {
      const Size narrowest = Size(Breakpoints.pinnedShellMinWidth, 900);
      expect(
        narrowest.width - seniorPeoplePanelWidth(narrowest),
        greaterThanOrEqualTo(Breakpoints.pinnedChatPaneMinWidth),
      );
      expect(kSeniorPeoplePanelMinWidth, lessThan(kSeniorPeoplePanelMaxWidth));
    });
  });
}
