// Scenes are pumped under one container built here; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/core/synced_preferences/engine/synced_preference_field.dart';
import 'package:fluxer_app/core/synced_preferences/engine/synced_preferences_store.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/providers/theme_preference_provider.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/core/theme/themes/light.dart';
import 'package:fluxer_app/features/accessibility/domain/text_scale.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_list_view_model.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_item.dart';
import 'package:fluxer_app/features/chat/providers/channel/message_permissions_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/message_list_read_state_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/length_limits_provider.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/presentation/dm_layout.dart';
import 'package:fluxer_app/features/dm/providers/dm_mute_provider.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/dm/providers/pinned_provider.dart';
import 'package:fluxer_app/features/dm/providers/unread_dm_provider.dart';
import 'package:fluxer_app/features/favorites/providers/channels_provider.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/friends/providers/blocked_user_ids_provider.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/mature_content/domain/mature_content_types.dart';
import 'package:fluxer_app/features/mature_content/providers/sensitive_content_provider.dart';
import 'package:fluxer_app/features/profile/providers/user_settings_status_provider.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_color_theme.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_home.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';
import 'package:fluxer_app/features/settings/domain/user_settings_section.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_modal.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/user_accessibility.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/shell/domain/nagbar_state.dart';
import 'package:fluxer_app/features/shell/presentation/resizable_shell_sidebar_layout.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/features/shell/providers/drawer/reveal_side_provider.dart';
import 'package:fluxer_app/features/shell/providers/layout/popup_overlay_provider.dart';
import 'package:fluxer_app/features/shell/providers/nagbar/nagbar_providers.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/incoming_call_sheet.dart';
import 'package:fluxer_app/features/voice/providers/pending_incoming_calls_provider.dart';
import 'package:fluxer_app/l10n/fluxer_localizations_delegates.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart' hide SensitiveContent;
import 'package:fluxer_app/shared/providers/input_modality_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../test/helpers/fake_well_known.dart';
import '../../test/helpers/instance_runtime_config_override.dart';
import '../../test/helpers/mature_region_blur_override.dart';
import '../../test/helpers/message_list_unread_ack_test_helpers.dart';
import '../../test/helpers/open_test_database.dart';
import '../../test/helpers/open_test_device_database.dart';

/// The screens of senior mode that the store listing and the README show.
enum SeniorScene {
  people('01-people'),
  chat('02-chat'),
  messageActions('03-message-actions'),
  incomingCall('04-incoming-call'),
  settings('05-settings');

  const SeniorScene(this.fileName);

  final String fileName;

  bool get showsConversation => this == chat || this == messageActions;
}

const String _me = '900000000000000001';
const String _daughterChannel = '100000000000000001';
const String _daughter = '200000000000000001';

/// Sample text for one screenshot language.
enum _SceneCopy {
  czech(
    daughter: 'Jana (dcera)',
    son: 'Petr (syn)',
    granddaughter: 'Anička',
    doctor: 'MUDr. Novák',
    previews: <String>[
      'V neděli přijedeme na oběd.',
      'Zavolám ti večer.',
      'Babi, děkuju za svetr!',
      'Kontrola je ve středu v 9:30.',
    ],
    conversation: <String>[
      'Ahoj mami, jak se dnes máš?',
      'Dobře, byla jsem na procházce.',
      'To je skvělé. V neděli přijedeme na oběd.',
      'To mám radost! Upeču bábovku.',
    ],
  ),
  english(
    daughter: 'Jane (daughter)',
    son: 'Peter (son)',
    granddaughter: 'Annie',
    doctor: 'Dr. Novak',
    previews: <String>[
      'We are coming for lunch on Sunday.',
      'I will call you tonight.',
      'Grandma, thank you for the sweater!',
      'Your check-up is on Wednesday at 9:30.',
    ],
    conversation: <String>[
      'Hi Mum, how are you today?',
      'Fine, I went for a walk.',
      'Lovely. We are coming for lunch on Sunday.',
      'That makes me happy! I will bake a cake.',
    ],
  );

  const _SceneCopy({
    required this.daughter,
    required this.son,
    required this.granddaughter,
    required this.doctor,
    required this.previews,
    required this.conversation,
  });

  final String daughter;
  final String son;
  final String granddaughter;
  final String doctor;
  final List<String> previews;

  /// Alternating lines, starting with the daughter.
  final List<String> conversation;

  static _SceneCopy of(Locale locale) =>
      locale.languageCode == 'cs' ? czech : english;
}

List<DmConversation> _people(_SceneCopy copy, {required int daughterUnread}) {
  DmConversation person(
    int index,
    String name, {
    required Duration ago,
    int unreadCount = 0,
  }) {
    final String channelId = index == 0
        ? _daughterChannel
        : '10000000000000000${index + 1}';
    final String userId = index == 0
        ? _daughter
        : '20000000000000000${index + 1}';
    return DmConversation(
      id: channelId,
      type: 1,
      recipientId: userId,
      recipientName: name,
      recipientStatus: index < 2 ? 'online' : 'offline',
      lastMessage: copy.previews[index],
      lastMessageAuthorId: userId,
      lastMessageAuthorName: name,
      lastMessageTime: DateTime.now().subtract(ago),
      unreadCount: unreadCount,
    );
  }

  return <DmConversation>[
    person(
      0,
      copy.daughter,
      unreadCount: daughterUnread,
      ago: const Duration(minutes: 4),
    ),
    person(1, copy.son, ago: const Duration(hours: 2)),
    person(2, copy.granddaughter, ago: const Duration(hours: 5)),
    person(3, copy.doctor, ago: const Duration(days: 1)),
  ];
}

List<Message> _conversation(_SceneCopy copy) {
  final DateTime now = DateTime.now();
  final DateTime start = DateTime(now.year, now.month, now.day, 9, 12);
  return <Message>[
    for (int i = 0; i < copy.conversation.length; i++)
      Message(
        id: '30000000000000000${i + 1}',
        channelId: _daughterChannel,
        authorId: i.isEven ? _daughter : _me,
        authorName: i.isEven ? copy.daughter : 'Marie',
        content: copy.conversation[i],
        timestamp: start.add(Duration(minutes: i * 3)),
      ),
  ];
}

class _NoUnreadDmChannels extends UnreadDmChannels {
  @override
  UnreadDmState build() => const UnreadDmState();
}

class _DefaultAppearancePreferences extends AppearancePreferences {
  @override
  AppearancePreferencesState build() => const AppearancePreferencesState();
}

class _NoGuilds extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(guilds: <Guild>[]);
}

class _AdultSensitive extends SensitiveContent {
  @override
  SensitiveContentState build() =>
      const SensitiveContentState(access: MatureAccess.allowed);
}

class _TouchPrimary extends InputModalityNotifier {
  @override
  bool build() => true;
}

class _InertSyncedPreferencesStore extends SyncedPreferencesStore {
  // Test stub does not use super parameters.
  // ignore: use_super_parameters
  _InertSyncedPreferencesStore(Ref ref) : super(ref);

  @override
  void markDirty(SyncedPreferenceField field) {}

  @override
  void scheduleFlush() {}
}

class _SceneUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: _me,
    username: 'marie',
    displayName: 'Marie',
    discriminator: '0',
    avatar: null,
    avatarColor: null,
    memberSince: null,
    status: 'online',
    messageDisplayCompact: false,
    developerMode: false,
    trustedDomains: <String>[],
  );
}

class _SceneChatViewModel extends ChatViewModel {
  _SceneChatViewModel(this._messages);

  final List<Message> _messages;

  ChatViewState _loaded(String channelId) => ChatViewState(
    channelId: channelId,
    messages: channelId == _daughterChannel ? _messages : const <Message>[],
    replyingTo: null,
    replyMentioning: false,
    editingMessage: null,
    messageText: '',
    scrollToBottomSignal: 0,
    isLoading: false,
    isSyncingMessages: false,
    isLoadingMore: false,
    isLoadingNewer: false,
    hasMoreMessages: false,
    hasMoreNewerMessages: false,
    errorMessage: null,
  );

  @override
  ChatViewState build() {
    ref
        .read(chatReadViewportProvider.notifier)
        .setActiveChannel(_daughterChannel);
    return _loaded(_daughterChannel);
  }

  @override
  Future<void> switchChannel(
    String channelId, {
    String? targetMessageId,
    bool loadMessages = true,
  }) async {
    ref.read(chatReadViewportProvider.notifier).setActiveChannel(channelId);
    state = _loaded(channelId);
  }

  @override
  void clearStickyUnreadAfterBuildForCurrentChannel() {}
}

List<Override> _overrides({
  required SeniorScene scene,
  required _SceneCopy copy,
  required GoRouter router,
}) {
  final bool inChat = scene.showsConversation;
  // A tablet shows the list beside the open conversation, whose messages are
  // read by then.
  final List<DmConversation> people = _people(
    copy,
    daughterUnread: inChat ? 0 : 2,
  );
  return <Override>[
    instanceRuntimeConfigOverride(),
    matureRegionBlurOverride(),
    deviceDatabaseProvider.overrideWithValue(openTestDeviceDatabase()),
    fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
    fluxerRouterProvider.overrideWithValue(router),
    wellKnownProvider.overrideWith(FakeWellKnown.new),
    currentUserIdProvider.overrideWithValue(_me),
    visibleNagbarsProvider.overrideWith(
      (ref) => Future<List<NagbarState>>.value(<NagbarState>[]),
    ),
    unreadDmChannelsProvider.overrideWith(_NoUnreadDmChannels.new),
    blockedUserIdsProvider.overrideWithValue(const <String>{}),
    themePreferenceProvider.overrideWithValue(ThemePreferenceState()),
    userSettingsStatusProvider.overrideWithValue(null),
    appearancePreferencesProvider.overrideWith(
      _DefaultAppearancePreferences.new,
    ),
    chatPreferencesProvider.overrideWithValue(const ChatPreferencesState()),
    userSettingsViewModelProvider.overrideWith(_SceneUserSettings.new),
    syncedPreferencesStoreProvider.overrideWith(
      _InertSyncedPreferencesStore.new,
    ),
    inputModalityProvider.overrideWith(_TouchPrimary.new),
    sensitiveContentProvider.overrideWith(_AdultSensitive.new),
    dmViewModelProvider.overrideWithValue(
      DmViewState(
        conversations: people,
        friendsList: const <Friend>[],
        activeTab: FriendsTab.online,
        searchQuery: '',
        hasReceivedInitialConversations: true,
      ),
    ),
    pinnedDmChannelIdsProvider.overrideWith(
      (ref) => Stream<Set<String>>.value(const <String>{}),
    ),
    pinnedDmChannelOrderProvider.overrideWith(
      (ref) => Stream<List<String>>.value(const <String>[]),
    ),
    mutedDmChannelIdsProvider.overrideWith(
      (ref) => Stream<Set<String>>.value(const <String>{}),
    ),
    friendsListProvider.overrideWith((ref) => Stream.value(const [])),
    friendNicknameProvider.overrideWith((ref, userId) => Stream.value(null)),
    allChannelsProvider.overrideWith(
      (ref) => Stream<List<Channel>>.value(const <Channel>[]),
    ),
    channelByIdProvider(
      _daughterChannel,
    ).overrideWith((ref) => Stream<Channel?>.value(null)),
    guildListViewModelProvider.overrideWith(_NoGuilds.new),
    favoriteChannelsProvider.overrideWith((ref) => Stream.value(const [])),
    activeChannelIdProvider.overrideWithValue(inChat ? _daughterChannel : null),
    shellHasPopupOverlayProvider.overrideWithValue(false),
    currentRevealSideProvider.overrideWithValue(RevealSide.main),
    chatViewModelProvider.overrideWith(
      () => _SceneChatViewModel(_conversation(copy)),
    ),
    maxMessageLengthProvider.overrideWithValue(2000),
    channelMessagePermissionsProvider(
      _daughterChannel,
    ).overrideWith((ref) => ChannelMessagePermissions.all),
    messageListReadStateProvider(
      _daughterChannel,
    ).overrideWith((ref) => messageListUnreadAckStream()),
    channelListViewModelProvider.overrideWithValue(
      const ChannelListState(
        guild: null,
        categories: <ChannelCategory>[],
        selectedChannelId: _daughterChannel,
      ),
    ),
    pendingIncomingVoiceChannelIdsProvider.overrideWithValue(
      scene == SeniorScene.incomingCall
          ? const <String>[_daughterChannel]
          : const <String>[],
    ),
  ];
}

/// The slice of `FluxerApp` that senior mode changes: its colors, its larger
/// controls and its text size.
class _SceneApp extends ConsumerWidget {
  const _SceneApp({
    required this.router,
    required this.locale,
    required this.brightness,
  });

  final GoRouter router;
  final Locale locale;
  final Brightness brightness;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool senior = ref.watch(seniorModeProvider);
    final bool dark = brightness == Brightness.dark;
    final base = dark ? buildDarkColorTheme() : buildLightColorTheme();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: fluxerLocalizationsDelegates,
      supportedLocales: FluxerLocalizations.supportedLocales,
      theme: cachedFluxerTheme(
        colorTheme: senior ? seniorColorTheme(base) : base,
        brightness: brightness,
        senior: senior,
      ),
      routerConfig: router,
      builder: (BuildContext context, Widget? child) =>
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: dark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: FluxerAppTextScale(
              boost: ref.watch(seniorTextScaleBoostProvider),
              child: HandheldLayoutScope(
                enabled: senior,
                child: DesktopPointerUiScope(forceTouch: senior, child: child!),
              ),
            ),
          ),
    );
  }
}

class _RefHolder extends ConsumerStatefulWidget {
  const _RefHolder({required this.child});

  final Widget child;

  @override
  ConsumerState<_RefHolder> createState() => _RefHolderState();
}

class _RefHolderState extends ConsumerState<_RefHolder> {
  @override
  Widget build(BuildContext context) => widget.child;
}

class _SceneBody extends StatelessWidget {
  const _SceneBody(this.scene);

  final SeniorScene scene;

  @override
  Widget build(BuildContext context) {
    if (isPinnedSidebarLayout(context)) {
      // The two sides `PinnedMobileShellScaffold` gives a tablet: the people
      // list, and the open conversation or the hint to pick one.
      return ResizableShellSidebarLayout(
        leftPanelWidthOverride: seniorPeoplePanelWidth(
          MediaQuery.sizeOf(context),
        ),
        leftPanel: const SeniorHome(),
        rightChild: DMLayout(
          channelId: scene.showsConversation ? _daughterChannel : null,
        ),
      );
    }
    return switch (scene) {
      SeniorScene.people || SeniorScene.incomingCall => const SeniorHomeSwitch(
        location: '/channels/@me',
        child: SizedBox.shrink(),
      ),
      SeniorScene.chat ||
      SeniorScene.messageActions => const DMLayout(channelId: _daughterChannel),
      SeniorScene.settings => const SafeArea(
        bottom: false,
        child: UserAccessibility(),
      ),
    };
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Shows [scene] in senior mode with sample people, ready to be captured.
Future<void> pumpSeniorScene(
  WidgetTester tester,
  SeniorScene scene, {
  required Locale locale,
  required Brightness brightness,
}) async {
  final _SceneCopy copy = _SceneCopy.of(locale);
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/channels/@me',
    routes: <RouteBase>[
      GoRoute(
        path: '/channels/@me',
        builder: (BuildContext context, GoRouterState state) => Scaffold(
          resizeToAvoidBottomInset: false,
          body: _RefHolder(child: _SceneBody(scene)),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final ProviderContainer container = ProviderContainer(
    overrides: _overrides(scene: scene, copy: copy, router: router),
  );
  addTearDown(container.dispose);
  // Registered last so it runs first: the tree must go before its container.
  addTearDown(() => disposeSeniorScene(tester));
  final LocalSettingsStore store = container.read(localSettingsStoreProvider)
    ..write(LocalSettingKeys.seniorModeEnabled, true)
    ..write(LocalSettingKeys.seniorModeTextSize, SeniorTextSize.large.index)
    ..write(
      LocalSettingKeys.seniorModePeople,
      scene == SeniorScene.settings
          ? const <String>[_daughterChannel, '100000000000000002']
          : const <String>[],
    );
  await tester.runAsync(store.flush);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _SceneApp(router: router, locale: locale, brightness: brightness),
    ),
  );
  await _settle(tester);

  switch (scene) {
    case SeniorScene.people || SeniorScene.chat:
      break;
    case SeniorScene.settings:
      // A phone shows the settings page itself; a tablet opens it over the two
      // sides, the way the Settings button does.
      final BuildContext context = navigatorKey.currentContext!;
      if (isPinnedSidebarLayoutSize(
        MediaQuery.sizeOf(context),
        handheldOnly: true,
      )) {
        unawaited(
          UserSettingsModal.show(
            context,
            initialSection: UserSettingsSection.accessibility,
            sectionOnly: true,
          ),
        );
        await _settle(tester);
      }
    case SeniorScene.messageActions:
      await tester.longPress(find.byType(MessageItem).at(2));
      await _settle(tester);
    case SeniorScene.incomingCall:
      final WidgetRef ref = tester
          .state<ConsumerState<_RefHolder>>(find.byType(_RefHolder))
          .ref;
      unawaited(
        showIncomingVoiceCallSheet(
          navigatorKey.currentContext!,
          ref: ref,
          channelId: _daughterChannel,
        ),
      );
      await _settle(tester);
  }
}

/// Takes the scene off screen so the next one starts from a clean tree.
Future<void> disposeSeniorScene(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 1));
}
