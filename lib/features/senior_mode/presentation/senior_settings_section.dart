import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/device_flag_provider.dart';
import 'package:fluxer_app/core/local_settings/local_setting_key.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/sorted_dm_conversations_provider.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_home.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

const String kSeniorModeSettingsSectionId = 'senior-mode';

class SeniorModeSettingsSection extends ConsumerWidget {
  const SeniorModeSettingsSection({this.isFirst = false, super.key});

  final bool isFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool senior = ref.watch(seniorModeProvider);

    Widget flag(DeviceFlag key, String label, {String? description}) =>
        FluxerSettingsSwitchItem.grouped(
          label: label,
          description: description,
          value: ref.watch(deviceFlagProvider(key)),
          onChanged: (bool value) =>
              ref.read(deviceFlagProvider(key).notifier).set(value: value),
        );

    return FluxerSettingsSection(
      sectionId: kSeniorModeSettingsSectionId,
      title: l10n.seniorModeSectionTitle,
      description: l10n.seniorModeSectionDescription,
      isFirst: isFirst,
      children: <Widget>[
        FluxerSettingsSwitchGroup(
          children: <Widget>[
            flag(
              LocalSettingKeys.seniorModeEnabled,
              l10n.seniorModeEnableLabel,
              description: l10n.seniorModeEnableDescription,
            ),
          ],
        ),
        if (senior) ...<Widget>[
          FluxerSettingsSubsection(
            title: l10n.seniorModeTextSizeLabel,
            children: <Widget>[
              FluxerRadioGroup<SeniorTextSize>(
                value: ref.watch(seniorTextSizeProvider),
                onChanged: (SeniorTextSize size) =>
                    ref.read(seniorTextSizeProvider.notifier).set(size),
                items: <FluxerRadioItem<SeniorTextSize>>[
                  FluxerRadioItem<SeniorTextSize>(
                    value: SeniorTextSize.large,
                    label: l10n.seniorModeTextSizeLarge,
                  ),
                  FluxerRadioItem<SeniorTextSize>(
                    value: SeniorTextSize.larger,
                    label: l10n.seniorModeTextSizeLarger,
                  ),
                  FluxerRadioItem<SeniorTextSize>(
                    value: SeniorTextSize.largest,
                    label: l10n.seniorModeTextSizeLargest,
                  ),
                ],
              ),
            ],
          ),
          FluxerSettingsSwitchGroup(
            children: <Widget>[
              flag(
                LocalSettingKeys.seniorModeCallsEnabled,
                l10n.seniorModeCallsLabel,
                description: l10n.seniorModeCallsDescription,
              ),
              flag(
                LocalSettingKeys.seniorModePhotosEnabled,
                l10n.seniorModePhotosLabel,
              ),
              flag(
                LocalSettingKeys.seniorModeVoiceMessagesEnabled,
                l10n.seniorModeVoiceMessagesLabel,
              ),
            ],
          ),
          FluxerSettingsSubsection(
            title: l10n.seniorModePeopleLabel,
            description: l10n.seniorModePeopleDescription,
            children: const <Widget>[SeniorPeoplePicker()],
          ),
        ],
      ],
    );
  }
}

class SeniorPeoplePicker extends ConsumerWidget {
  const SeniorPeoplePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String? currentUserId = ref.watch(currentUserIdProvider);
    final List<DmConversation> conversations = seniorSelectableConversations(
      ref.watch(sortedDmConversationsProvider),
      currentUserId: currentUserId,
    );
    final List<String> chosen = ref.watch(seniorPeopleProvider);
    if (conversations.isEmpty) {
      return Text(
        l10n.seniorModePeopleEmpty,
        style: context.textStyles.bodyMedium.copyWith(
          color: context.colors.textTertiary,
        ),
      );
    }
    return FluxerSettingsSwitchGroup(
      children: <Widget>[
        for (final DmConversation c in conversations)
          FluxerSettingsSwitchItem.grouped(
            key: ValueKey<String>('senior-person-${c.id}'),
            label: c.displayNameWith(
              c.isGroup
                  ? null
                  : ref.watch(friendNicknameProvider(c.recipientId)).value,
              l10n: l10n,
              currentUserId: currentUserId,
            ),
            value: chosen.contains(c.id),
            onChanged: (_) =>
                ref.read(seniorPeopleProvider.notifier).toggle(c.id),
          ),
      ],
    );
  }
}
