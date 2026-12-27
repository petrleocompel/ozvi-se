import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_tappable.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

enum SeniorButtonTone { primary, secondary, positive, danger }

class SeniorActionButton extends StatelessWidget {
  const SeniorActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = SeniorButtonTone.primary,
    this.minHeight = kSeniorButtonHeight,
    this.stacked = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final SeniorButtonTone tone;
  final double minHeight;

  /// Puts the icon above the label, for buttons that share a narrow row.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final FluxerColorTheme colors = context.colors;
    final BorderRadius radius = context.layout.radiusXxl;
    final (Color fill, Color pressedFill, Color foreground) = switch (tone) {
      SeniorButtonTone.primary => (
        colors.buttonPrimaryFill,
        colors.buttonPrimaryActiveFill,
        colors.buttonPrimaryText,
      ),
      SeniorButtonTone.secondary => (
        colors.buttonSecondaryFill,
        colors.buttonSecondaryActiveFill,
        colors.buttonSecondaryText,
      ),
      SeniorButtonTone.positive => (
        colors.statusOnline,
        Color.lerp(colors.statusOnline, const Color(0xFF000000), 0.15)!,
        colors.brandPrimaryFill,
      ),
      SeniorButtonTone.danger => (
        colors.buttonDangerFill,
        colors.buttonDangerActiveFill,
        colors.buttonDangerText,
      ),
    };
    // The label shrinks rather than being cut off: a senior has to be able to
    // read the whole word.
    final Widget text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: context.textStyles.channelName.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: FluxerTappable(
        onTap: onPressed,
        enabled: onPressed != null,
        button: true,
        semanticLabel: label,
        excludeChildSemantics: true,
        focusRingRadius: radius,
        builder: (BuildContext context, Set<WidgetState> states) => Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: states.contains(WidgetState.pressed) ? pressedFill : fill,
            borderRadius: radius,
            border: tone == SeniorButtonTone.secondary
                ? Border.all(color: colors.borderColor, width: 2)
                : null,
          ),
          child: Flex(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              PhosphorIcon(icon, size: kSeniorIconSize, color: foreground),
              SizedBox(width: stacked ? 0 : 10, height: stacked ? 4 : 0),
              if (stacked) text else Flexible(child: text),
            ],
          ),
        ),
      ),
    );
  }
}
