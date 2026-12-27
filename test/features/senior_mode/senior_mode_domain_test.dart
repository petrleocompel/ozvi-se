import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/core/theme/themes/light.dart';
import 'package:fluxer_app/features/accessibility/domain/text_scale.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_color_theme.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_nagbars.dart';
import 'package:fluxer_app/features/shell/domain/nagbar_type.dart';
import 'package:fluxer_app/material_ui.dart';

double _contrast(Color a, Color b) {
  final double la = a.computeLuminance();
  final double lb = b.computeLuminance();
  final double hi = la > lb ? la : lb;
  final double lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('selectSeniorPeople', () {
    String id(String value) => value;

    test('shows every conversation when nobody is chosen', () {
      expect(
        selectSeniorPeople<String>(<String>['a', 'b', 'c'], <String>[], id),
        <String>['a', 'b', 'c'],
      );
    });

    test('shows only the chosen people, in the chosen order', () {
      expect(
        selectSeniorPeople<String>(
          <String>['a', 'b', 'c'],
          <String>['c', 'a'],
          id,
        ),
        <String>['c', 'a'],
      );
    });

    test('skips chosen people whose conversation is gone', () {
      expect(
        selectSeniorPeople<String>(
          <String>['a', 'b'],
          <String>['gone', 'b'],
          id,
        ),
        <String>['b'],
      );
    });

    test('falls back to everyone when no chosen person is left', () {
      expect(
        selectSeniorPeople<String>(<String>['a', 'b'], <String>['gone'], id),
        <String>['a', 'b'],
      );
    });
  });

  group('SeniorTextSize', () {
    test('every step is larger than normal text and they grow in order', () {
      final List<double> scales = <double>[
        for (final SeniorTextSize size in SeniorTextSize.values) size.scale,
      ];
      expect(scales.first, greaterThan(1));
      expect(scales, orderedEquals(<double>[...scales]..sort()));
      expect(scales.last, lessThanOrEqualTo(kAppTextScaleMax));
    });

    test('an out of range stored value is clamped', () {
      expect(SeniorTextSize.fromIndex(-3), SeniorTextSize.large);
      expect(SeniorTextSize.fromIndex(99), SeniorTextSize.largest);
    });
  });

  group('boostedAppTextScaler', () {
    test('leaves the system scale alone without a boost', () {
      expect(boostedAppTextScaler(TextScaler.noScaling, 1).scale(16), 16);
    });

    test('multiplies the system scale by the boost', () {
      expect(
        boostedAppTextScaler(const TextScaler.linear(1.2), 1.3).scale(10),
        closeTo(15.6, 0.001),
      );
    });

    test('never exceeds the app maximum', () {
      expect(
        boostedAppTextScaler(const TextScaler.linear(1.8), 1.5).scale(10),
        kAppTextScaleMax * 10,
      );
    });
  });

  group('seniorColorTheme', () {
    for (final (String name, FluxerColorTheme base)
        in <(String, FluxerColorTheme)>[
          ('dark', buildDarkColorTheme()),
          ('light', buildLightColorTheme()),
        ]) {
      test('$name: muted text gains contrast against the background', () {
        final FluxerColorTheme senior = seniorColorTheme(base);
        expect(
          _contrast(senior.textTertiary, senior.backgroundPrimary),
          greaterThan(_contrast(base.textTertiary, base.backgroundPrimary)),
        );
        expect(
          _contrast(senior.textTertiarySecondary, senior.backgroundPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(senior.textLink, senior.backgroundPrimary),
          greaterThanOrEqualTo(4.5),
        );
        expect(senior.textSecondary, base.textPrimary);
        expect(senior.borderColor.a, greaterThan(base.borderColor.a));
      });

      test('$name: backgrounds and brand color are unchanged', () {
        final FluxerColorTheme senior = seniorColorTheme(base);
        expect(senior.backgroundPrimary, base.backgroundPrimary);
        expect(senior.brandPrimary, base.brandPrimary);
      });
    }

    test('returns the same object for the same base theme', () {
      final FluxerColorTheme base = buildDarkColorTheme();
      expect(identical(seniorColorTheme(base), seniorColorTheme(base)), isTrue);
    });
  });

  group('senior theme', () {
    test('uses larger touch targets, switches and bottom bar', () {
      final FluxerLayoutTheme normal = FluxerLayoutTheme.scaled();
      final FluxerLayoutTheme senior = FluxerLayoutTheme.scaled(senior: true);
      expect(senior.touchTargetMin, greaterThan(normal.touchTargetMin));
      expect(senior.switchTrackWidth, greaterThan(normal.switchTrackWidth));
      expect(
        senior.mobileBottomNavHeight,
        greaterThan(normal.mobileBottomNavHeight),
      );
      expect(senior.s4, normal.s4);
    });

    test('is cached separately from the normal theme', () {
      final FluxerColorTheme colors = buildDarkColorTheme();
      final ThemeData normal = cachedFluxerTheme(colorTheme: colors);
      final ThemeData senior = cachedFluxerTheme(
        colorTheme: colors,
        senior: true,
      );
      expect(identical(normal, senior), isFalse);
      expect(
        identical(senior, cachedFluxerTheme(colorTheme: colors, senior: true)),
        isTrue,
      );
      expect(
        senior.extension<FluxerLayoutTheme>()!.touchTargetMin,
        greaterThan(normal.extension<FluxerLayoutTheme>()!.touchTargetMin),
      );
    });
  });

  test('senior mode keeps account and permission banners', () {
    expect(kSeniorHiddenNagbars, isNot(contains(NagbarType.emailVerification)));
    expect(kSeniorHiddenNagbars, isNot(contains(NagbarType.pushNotification)));
    expect(
      kSeniorHiddenNagbars,
      isNot(contains(NagbarType.scheduledMaintenance)),
    );
    expect(kSeniorHiddenNagbars, contains(NagbarType.premiumOnboarding));
    expect(kSeniorHiddenNagbars, contains(NagbarType.giftInventory));
  });

  group('seniorLaunchOpensPeopleList', () {
    test('a plain launch in senior mode opens the people list', () {
      expect(
        seniorLaunchOpensPeopleList(
          seniorMode: true,
          requestedPath: null,
          rememberedLocation: null,
        ),
        isTrue,
      );
    });

    test('a notification or a link still opens what it asked for', () {
      expect(
        seniorLaunchOpensPeopleList(
          seniorMode: true,
          requestedPath: '/channels/@me/1',
          rememberedLocation: null,
        ),
        isFalse,
      );
      expect(
        seniorLaunchOpensPeopleList(
          seniorMode: true,
          requestedPath: null,
          rememberedLocation: '/channels/@me/1',
        ),
        isFalse,
      );
    });

    test('outside senior mode the app reopens where it was left', () {
      expect(
        seniorLaunchOpensPeopleList(
          seniorMode: false,
          requestedPath: null,
          rememberedLocation: null,
        ),
        isFalse,
      );
    });
  });
}
