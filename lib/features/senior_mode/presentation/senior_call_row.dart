import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_action_button.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/features/voice/providers/session_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_state.dart';
import 'package:fluxer_app/features/voice/utils/callkit/call_actions.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/utils/chat_context_utils.dart';

class SeniorCallRow extends ConsumerWidget {
  const SeniorCallRow({required this.channelId, super.key});

  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(seniorModeProvider) ||
        !ref.watch(seniorCallsEnabledProvider) ||
        !isMobileLayout(context) ||
        MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final DmConversation? dm = ref.watch(
      dmViewModelProvider.select(
        (DmViewState state) => findDmById(state.conversations, channelId),
      ),
    );
    if (dm == null || !canStartDmCall(dm)) {
      return const SizedBox.shrink();
    }
    final bool inCall = ref.watch(
      voiceSessionProvider.select((VoiceSessionState voice) => voice.isInVoice),
    );
    if (inCall) {
      return const SizedBox.shrink();
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return ColoredBox(
      color: context.colors.backgroundSecondary,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: SeniorActionButton(
                label: l10n.seniorChatCall,
                icon: PhosphorIconsFill.phone,
                tone: SeniorButtonTone.positive,
                onPressed: () =>
                    unawaited(startOutboundDmCall(ref, context, dm)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SeniorActionButton(
                label: l10n.seniorChatVideoCall,
                icon: PhosphorIconsFill.videoCamera,
                tone: SeniorButtonTone.secondary,
                onPressed: () => unawaited(
                  startOutboundDmCall(ref, context, dm, startWithVideo: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
