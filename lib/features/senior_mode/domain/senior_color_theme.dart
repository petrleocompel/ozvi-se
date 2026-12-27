import 'dart:ui';

import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/theme_variable_mapping.dart';

const Set<String> _kStrongText = <String>{
  'textSecondary',
  'textChat',
  'interactiveNormal',
};

const Set<String> _kWeakText = <String>{
  'textTertiary',
  'textPrimaryMuted',
  'textChatMuted',
  'textTertiaryMuted',
  'textTertiarySecondary',
  'controlButtonNormalText',
  'switchThumbUncheckedIcon',
  'interactiveMuted',
};

const Set<String> _kLinkText = <String>{
  'textLink',
  'markupMentionText',
  'markupInteractiveHoverText',
  'markupJumpLinkText',
};

const Set<String> _kBorders = <String>{
  'borderColor',
  'borderColorHover',
  'embedBorder',
  'userAreaDividerColor',
  'panelControlBorder',
  'panelControlDivider',
  'buttonOutlineBorder',
};

final Expando<FluxerColorTheme> _seniorThemes = Expando<FluxerColorTheme>();

FluxerColorTheme seniorColorTheme(FluxerColorTheme base) =>
    _seniorThemes[base] ??= _buildSeniorColorTheme(base);

FluxerColorTheme _buildSeniorColorTheme(FluxerColorTheme base) {
  final Color strong = base.textPrimary;
  final Map<String, Color> overrides = <String, Color>{};
  for (final MapEntry<String, Color Function(FluxerColorTheme)> entry
      in kThemePropertyColorReaders.entries) {
    final Color original = entry.value(base);
    if (_kStrongText.contains(entry.key)) {
      overrides[entry.key] = strong;
    } else if (_kWeakText.contains(entry.key)) {
      overrides[entry.key] = Color.lerp(original, strong, 0.6)!;
    } else if (_kLinkText.contains(entry.key)) {
      overrides[entry.key] = Color.lerp(original, strong, 0.3)!;
    } else if (_kBorders.contains(entry.key)) {
      overrides[entry.key] = original.withValues(
        alpha: (original.a * 2.5).clamp(0.0, 0.7),
      );
    }
  }
  return base.applyPropertyOverrides(overrides);
}
