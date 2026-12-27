import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/presentation/menus/composer_attach_source_menu.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/mobile_composer_bar.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/textarea_field.dart';
import 'package:fluxer_app/features/chat/providers/channel/message_permissions_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/chat/utils/composer/sendable_content.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_action_button.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

class SeniorComposerRow extends ConsumerWidget {
  const SeniorComposerRow({
    required this.composer,
    required this.perms,
    required this.channelId,
    required this.maxMessageLength,
    required this.premiumMaxLength,
    required this.decoration,
    super.key,
  });

  final ComposerContext composer;
  final ChannelMessagePermissions perms;
  final String channelId;
  final int maxMessageLength;
  final int premiumMaxLength;
  final InputDecoration decoration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ComposerContext c = composer;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool isEditing = ref.watch(
      chatViewModelProvider.select((s) => s.editingMessage != null),
    );
    final bool showPhoto =
        ref.watch(seniorPhotosEnabledProvider) &&
        perms.isAttachEnabled &&
        !isEditing;
    final bool showVoice =
        ref.watch(seniorVoiceMessagesEnabledProvider) &&
        perms.isComposerEnabled &&
        perms.isVoiceEnabled &&
        !isEditing;
    return Padding(
      padding: MobileComposerLayout.rowPadding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Flexible(
            child: MobileComposerTextGrowth(
              child: ChannelTextareaField(
                composer: c,
                channelId: channelId,
                perms: perms,
                maxMessageLength: maxMessageLength,
                premiumMaxLength: premiumMaxLength,
                minLines: 1,
                maxLines: MobileComposerLayout.maxLines,
                decoration: decoration,
                cursorColor: context.colors.interactiveNormal,
                fitLinesToHeight: true,
              ),
            ),
          ),
          if (perms.isComposerEnabled) ...<Widget>[
            const SizedBox(height: 8),
            ListenableBuilder(
              listenable: c.controller,
              builder: (BuildContext context, Widget? child) {
                final String sendableWire = c.send.sendableWireText();
                final bool hasSendable =
                    composerHasSendableContent(ref, channelId, sendableWire) ||
                    c.slashSession.isActive;
                final bool overLimit =
                    c.send.composerContentLength(sendableWire) >
                    maxMessageLength;
                return Row(
                  spacing: 8,
                  children: <Widget>[
                    if (showPhoto)
                      Expanded(
                        child: SeniorActionButton(
                          key: const ValueKey<String>('senior-composer-photo'),
                          stacked: true,
                          minHeight: 72,
                          label: l10n.seniorComposerPhoto,
                          icon: PhosphorIconsFill.image,
                          tone: SeniorButtonTone.secondary,
                          onPressed: () => unawaited(
                            c.attachments.pickAttachments(
                              source: ComposerAttachSource.gallery,
                            ),
                          ),
                        ),
                      ),
                    if (showVoice && !hasSendable)
                      Expanded(
                        child: SeniorActionButton(
                          key: const ValueKey<String>('senior-composer-voice'),
                          stacked: true,
                          minHeight: 72,
                          label: l10n.seniorComposerVoice,
                          icon: PhosphorIconsFill.microphone,
                          tone: SeniorButtonTone.secondary,
                          onPressed: () => unawaited(
                            c.voiceRecording.startLocked(
                              context: context,
                              channelId: channelId,
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: SeniorActionButton(
                        key: const ValueKey<String>('senior-composer-send'),
                        stacked: true,
                        minHeight: 72,
                        label: l10n.seniorComposerSend,
                        icon: PhosphorIconsFill.paperPlaneRight,
                        onPressed: hasSendable && !overLimit
                            ? () => unawaited(c.send.onSendPressed())
                            : null,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
