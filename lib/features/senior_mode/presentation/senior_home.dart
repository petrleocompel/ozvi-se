import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/channels/utils/navigation/navigate_to_channel_content.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/presentation/widgets/dm_list_message_preview_row.dart';
import 'package:fluxer_app/features/dm/presentation/widgets/dm_list_skeleton.dart';
import 'package:fluxer_app/features/dm/presentation/widgets/group_dm_avatar.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/dm/providers/sorted_dm_conversations_provider.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_action_button.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_modal.dart';
import 'package:fluxer_app/features/shell/navigation/chat_back.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/nagbar_container.dart';
import 'package:fluxer_app/features/ui/avatar/fluxer_avatar.dart';
import 'package:fluxer_app/features/ui/badge/fluxer_badge.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_tappable.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/pages/add_friend_page.dart';

List<DmConversation> seniorSelectableConversations(
  List<DmConversation> conversations, {
  required String? currentUserId,
}) => <DmConversation>[
  for (final DmConversation conversation in conversations)
    if (!conversation.isPersonalNotes &&
        !shouldExcludeFromDmConversationList(
          type: conversation.type,
          channelId: conversation.id,
          currentUserId: currentUserId,
        ))
      conversation,
];

/// The people senior mode shows: the chosen ones, or everyone when none are
/// chosen.
List<DmConversation> watchSeniorPeople(WidgetRef ref) =>
    selectSeniorPeople<DmConversation>(
      seniorSelectableConversations(
        ref.watch(sortedDmConversationsProvider),
        currentUserId: ref.watch(currentUserIdProvider),
      ),
      ref.watch(seniorPeopleProvider),
      (DmConversation conversation) => conversation.id,
    );

class SeniorHome extends ConsumerWidget {
  const SeniorHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final FluxerColorTheme colors = context.colors;
    final bool loaded = ref.watch(
      dmViewModelProvider.select(
        (DmViewState state) => state.hasReceivedInitialConversations,
      ),
    );
    final List<DmConversation> people = watchSeniorPeople(ref);
    // A list beside the conversation marks whose conversation is open; a
    // phone shows one or the other, so nothing is marked there.
    final String? openChannelId = shellShowsConcurrentChannelList(context)
        ? ref.watch(activeChannelIdProvider)
        : null;

    final Widget body;
    if (!loaded) {
      body = const DmListSkeleton();
    } else if (people.isEmpty) {
      body = const _SeniorHomeEmpty();
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: people.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) => SeniorPersonTile(
          key: ValueKey<String>(people[index].id),
          conversation: people[index],
          selected: people[index].id == openChannelId,
        ),
      );
    }

    return ColoredBox(
      color: colors.channelSidebarBackground,
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const NagbarContainer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.dmListMessagesTitle,
                  style: context.textStyles.heading.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(child: body),
            Divider(height: 1, color: colors.borderColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: SeniorActionButton(
                label: l10n.userSettingsTitle,
                icon: PhosphorIconsFill.gear,
                tone: SeniorButtonTone.secondary,
                onPressed: () => unawaited(UserSettingsModal.show(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeniorHomeEmpty extends StatelessWidget {
  const _SeniorHomeEmpty();

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.seniorHomeEmptyTitle,
            textAlign: TextAlign.center,
            style: context.textStyles.heading,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.seniorHomeEmptyDescription,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium,
          ),
          const SizedBox(height: 24),
          SeniorActionButton(
            label: l10n.seniorHomeAddPerson,
            icon: PhosphorIconsFill.userPlus,
            onPressed: () => unawaited(AddFriendPage.show(context)),
          ),
        ],
      ),
    );
  }
}

/// Fills the conversation side of a tablet while no conversation is open.
class SeniorChoosePersonHint extends ConsumerWidget {
  const SeniorChoosePersonHint({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool loaded = ref.watch(
      dmViewModelProvider.select(
        (DmViewState state) => state.hasReceivedInitialConversations,
      ),
    );
    if (!loaded || watchSeniorPeople(ref).isEmpty) {
      return const SizedBox.shrink();
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final FluxerColorTheme colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              PhosphorIcon(
                PhosphorIconsFill.chatCircleText,
                size: 72,
                color: colors.textTertiary,
              ),
              const SizedBox(height: 20),
              Text(
                l10n.seniorHomeChoosePersonTitle,
                textAlign: TextAlign.center,
                style: context.textStyles.heading.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.seniorHomeChoosePersonDescription,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SeniorPersonTile extends ConsumerWidget {
  const SeniorPersonTile({
    required this.conversation,
    this.selected = false,
    super.key,
  });

  final DmConversation conversation;

  /// Whether this person's conversation is the one open beside the list.
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final FluxerColorTheme colors = context.colors;
    final DmConversation c = conversation;
    final String? currentUserId = ref.watch(currentUserIdProvider);
    final String displayName = c.displayNameWith(
      c.isGroup ? null : ref.watch(friendNicknameProvider(c.recipientId)).value,
      l10n: l10n,
      currentUserId: currentUserId,
    );
    final bool hasUnread = c.unreadCount > 0;
    final String unreadLabel = l10n.seniorHomeNewMessages(c.unreadCount);
    final BorderRadius radius = context.layout.radiusXxl;

    return FluxerTappable(
      onTap: () => unawaited(
        navigateToDmChannelContent(context: context, ref: ref, channelId: c.id),
      ),
      button: true,
      selected: selected,
      semanticLabel: displayName,
      semanticValue: hasUnread ? unreadLabel : null,
      excludeChildSemantics: true,
      focusRingRadius: radius,
      builder: (BuildContext context, Set<WidgetState> states) => Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? colors.listItemPressedBg
              : selected
              ? Color.alphaBlend(
                  colors.brandPrimary.withValues(alpha: 0.14),
                  colors.backgroundPrimary,
                )
              : colors.backgroundPrimary,
          borderRadius: radius,
          border: Border.all(
            color: hasUnread || selected
                ? colors.brandPrimary
                : colors.borderColor,
            width: hasUnread || selected ? 3 : 2,
          ),
        ),
        child: Row(
          children: <Widget>[
            if (c.isGroup)
              GroupDmAvatar.conversation(c, size: kSeniorAvatarSize)
            else
              FluxerAvatar.userPresence(
                fallbackText: displayName,
                userId: c.recipientId,
                imageUrl: FluxerMediaUrl.userAvatar(
                  userId: c.recipientId,
                  hash: c.recipientAvatar,
                ),
                showStatus: shouldShowDmRecipientPresence(c),
                size: kSeniorAvatarSize,
              ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.heading,
                  ),
                  const SizedBox(height: 2),
                  if (hasUnread)
                    Text(
                      unreadLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    DmListTileSubtext(
                      conversation: c,
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.textTertiary,
                      ),
                      hasUnread: false,
                      currentUserId: currentUserId,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (hasUnread)
              FluxerBadge.count(count: c.unreadCount)
            else
              PhosphorIcon(
                PhosphorIconsBold.caretRight,
                size: 24,
                color: colors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class SeniorHomeSwitch extends ConsumerWidget {
  const SeniorHomeSwitch({
    required this.location,
    required this.child,
    super.key,
  });

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (seniorHomeReplacesSidebar(ref, location)) {
      return const SeniorHome();
    }
    return child;
  }
}

class SeniorBottomNavSwitch extends ConsumerWidget {
  const SeniorBottomNavSwitch({
    required this.currentIndex,
    required this.child,
    super.key,
  });

  final int currentIndex;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (seniorModeHidesTabs(ref, currentIndex: currentIndex)) {
      return ColoredBox(
        color: context.colors.channelSidebarBackground,
        child: const SafeArea(
          top: false,
          child: SizedBox(width: double.infinity),
        ),
      );
    }
    return child;
  }
}

/// How wide the people list is beside a conversation: wider than the regular
/// sidebar where there is room, because its names and buttons are larger.
double seniorPeoplePanelWidth(Size size) => (size.width * 0.36).clamp(
  kSeniorPeoplePanelMinWidth,
  kSeniorPeoplePanelMaxWidth,
);

/// Whether the people list stands in for the DM sidebar at [location].
bool seniorHomeReplacesSidebar(WidgetRef ref, String location) =>
    ref.watch(seniorModeProvider) && location.startsWith('/channels/@me');

bool seniorModeHidesTabs(WidgetRef ref, {required int currentIndex}) =>
    currentIndex == 0 && ref.watch(seniorModeProvider);
