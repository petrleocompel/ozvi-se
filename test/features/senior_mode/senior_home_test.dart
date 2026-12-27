// Root ProviderScope built by a helper; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/providers/theme_preference_provider.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/presentation/widgets/dm_list_skeleton.dart';
import 'package:fluxer_app/features/dm/providers/dm_mute_provider.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/dm/providers/pinned_provider.dart';
import 'package:fluxer_app/features/dm/providers/unread_dm_provider.dart';
import 'package:fluxer_app/features/favorites/providers/channels_provider.dart';
import 'package:fluxer_app/features/friends/providers/blocked_user_ids_provider.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/profile/providers/user_settings_status_provider.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_home.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/shell/domain/nagbar_state.dart';
import 'package:fluxer_app/features/shell/providers/nagbar/nagbar_providers.dart';
import 'package:fluxer_app/l10n/fluxer_localizations_delegates.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/open_test_database.dart';
import '../../helpers/open_test_device_database.dart';

DmConversation _person(String id, String name, {int unreadCount = 0}) =>
    DmConversation(
      id: id,
      type: 1,
      recipientId: 'user-$id',
      recipientName: name,
      lastMessage: 'Hello from $name',
      lastMessageAuthorId: 'user-$id',
      lastMessageAuthorName: name,
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: unreadCount,
    );

class _FakeUnreadDmChannels extends UnreadDmChannels {
  @override
  UnreadDmState build() => const UnreadDmState();
}

class _TestAppearancePreferences extends AppearancePreferences {
  @override
  AppearancePreferencesState build() => const AppearancePreferencesState();
}

class _EmptyGuildListViewModel extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(guilds: <Guild>[]);
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required List<DmConversation> conversations,
  required String location,
  bool seniorMode = true,
  List<String> people = const <String>[],
  bool loaded = true,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final GoRouter router = GoRouter(
    initialLocation: '/channels/@me',
    routes: <RouteBase>[
      GoRoute(
        path: '/channels/@me',
        builder: (BuildContext context, GoRouterState state) => Scaffold(
          body: SeniorHomeSwitch(
            location: location,
            child: const Text('Regular sidebar'),
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  final ProviderContainer container = ProviderContainer(
    overrides: [
      deviceDatabaseProvider.overrideWithValue(openTestDeviceDatabase()),
      fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
      fluxerRouterProvider.overrideWithValue(router),
      visibleNagbarsProvider.overrideWith(
        (ref) => Future<List<NagbarState>>.value(<NagbarState>[]),
      ),
      unreadDmChannelsProvider.overrideWith(_FakeUnreadDmChannels.new),
      blockedUserIdsProvider.overrideWithValue(const <String>{}),
      themePreferenceProvider.overrideWithValue(ThemePreferenceState()),
      userSettingsStatusProvider.overrideWithValue(null),
      appearancePreferencesProvider.overrideWith(
        _TestAppearancePreferences.new,
      ),
      currentUserIdProvider.overrideWithValue('1'),
      dmViewModelProvider.overrideWithValue(
        DmViewState(
          conversations: conversations,
          friendsList: const [],
          activeTab: FriendsTab.online,
          searchQuery: '',
          hasReceivedInitialConversations: loaded,
        ),
      ),
      pinnedDmChannelIdsProvider.overrideWith(
        (ref) => Stream.value(const <String>{}),
      ),
      pinnedDmChannelOrderProvider.overrideWith(
        (ref) => Stream.value(const <String>[]),
      ),
      mutedDmChannelIdsProvider.overrideWith(
        (ref) => Stream.value(const <String>{}),
      ),
      friendsListProvider.overrideWith((ref) => Stream.value(const [])),
      friendNicknameProvider.overrideWith((ref, userId) => Stream.value(null)),
      allChannelsProvider.overrideWith(
        (ref) => Stream<List<Channel>>.value(const <Channel>[]),
      ),
      guildListViewModelProvider.overrideWith(_EmptyGuildListViewModel.new),
      favoriteChannelsProvider.overrideWith((ref) => Stream.value(const [])),
    ],
  );
  addTearDown(container.dispose);
  final LocalSettingsStore store = container.read(localSettingsStoreProvider)
    ..write(LocalSettingKeys.seniorModeEnabled, seniorMode)
    ..write(LocalSettingKeys.seniorModePeople, people);
  await tester.runAsync(store.flush);

  final FluxerColorTheme colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(senior: true),
        ),
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  final List<DmConversation> family = <DmConversation>[
    _person('100', 'Jana'),
    _person('200', 'Petr', unreadCount: 2),
    _person('300', 'Marie'),
  ];

  testWidgets('keeps the regular sidebar when senior mode is off', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      conversations: family,
      location: '/channels/@me',
      seniorMode: false,
    );
    expect(find.text('Regular sidebar'), findsOneWidget);
    expect(find.byType(SeniorHome), findsNothing);
  });

  testWidgets('keeps the regular sidebar outside direct messages', (
    tester,
  ) async {
    await _pumpHome(tester, conversations: family, location: '/channels/42/7');
    expect(find.text('Regular sidebar'), findsOneWidget);
    expect(find.byType(SeniorHome), findsNothing);
  });

  testWidgets('shows everyone with a settings button when nobody is chosen', (
    tester,
  ) async {
    await _pumpHome(tester, conversations: family, location: '/channels/@me');
    expect(find.text('Regular sidebar'), findsNothing);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.byType(SeniorPersonTile), findsNWidgets(3));
    expect(find.text('Jana'), findsOneWidget);
    expect(find.text('Petr'), findsOneWidget);
    expect(find.text('Marie'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('shows only the chosen people, in the chosen order', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      conversations: family,
      location: '/channels/@me',
      people: <String>['300', '100'],
    );
    expect(find.byType(SeniorPersonTile), findsNWidgets(2));
    expect(find.text('Petr'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Marie')).dy,
      lessThan(tester.getTopLeft(find.text('Jana')).dy),
    );
  });

  testWidgets('says how many new messages a person sent', (tester) async {
    await _pumpHome(tester, conversations: family, location: '/channels/@me');
    expect(find.text('2 new messages'), findsOneWidget);
  });

  testWidgets('person tiles are large enough to tap easily', (tester) async {
    await _pumpHome(tester, conversations: family, location: '/channels/@me');
    for (final Element tile in find.byType(SeniorPersonTile).evaluate()) {
      expect(tile.size!.height, greaterThanOrEqualTo(88));
    }
    expect(tester.getSize(find.text('Settings')).height, greaterThan(0));
  });

  testWidgets('offers to add a person when there are no conversations', (
    tester,
  ) async {
    await _pumpHome(
      tester,
      conversations: const <DmConversation>[],
      location: '/channels/@me',
    );
    expect(find.text('Nobody here yet'), findsOneWidget);
    expect(find.text('Add a person'), findsOneWidget);
  });

  testWidgets('shows a placeholder until conversations load', (tester) async {
    await _pumpHome(
      tester,
      conversations: const <DmConversation>[],
      location: '/channels/@me',
      loaded: false,
    );
    expect(find.byType(DmListSkeleton), findsOneWidget);
    expect(find.text('Nobody here yet'), findsNothing);
  });
}
