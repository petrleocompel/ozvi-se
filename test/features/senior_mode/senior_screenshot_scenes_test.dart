import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_item.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_action_button.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_home.dart';
import 'package:fluxer_app/features/senior_mode/presentation/senior_settings_section.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../integration_test/screenshots/senior_mode_scenes.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(440, 956);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _tablet(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const Size _tabletPortrait = Size(820, 1180);
const Size _tabletLandscape = Size(1180, 820);

void main() {
  for (final (String name, Size size) in const [
    ('portrait', _tabletPortrait),
    ('landscape', _tabletLandscape),
  ]) {
    group('senior screenshot scenes on a tablet in $name', () {
      testWidgets('people list sits beside the hint to pick a person', (
        tester,
      ) async {
        _tablet(tester, size);
        await pumpSeniorScene(
          tester,
          SeniorScene.people,
          locale: const Locale('en'),
          brightness: Brightness.light,
        );
        expect(find.byType(SeniorPersonTile), findsNWidgets(4));
        expect(find.byType(SeniorChoosePersonHint), findsOneWidget);
        expect(find.text('Who do you want to write to?'), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(SeniorChoosePersonHint)).dx,
          greaterThanOrEqualTo(tester.getTopRight(find.byType(SeniorHome)).dx),
        );
        await disposeSeniorScene(tester);
      });

      testWidgets('conversation opens beside the list and marks its person', (
        tester,
      ) async {
        _tablet(tester, size);
        await pumpSeniorScene(
          tester,
          SeniorScene.chat,
          locale: const Locale('en'),
          brightness: Brightness.light,
        );
        expect(find.byType(SeniorPersonTile), findsNWidgets(4));
        expect(find.byType(MessageItem), findsNWidgets(4));
        expect(find.byType(SeniorChoosePersonHint), findsNothing);
        final List<SeniorPersonTile> tiles = tester
            .widgetList<SeniorPersonTile>(find.byType(SeniorPersonTile))
            .toList();
        expect(tiles.map((SeniorPersonTile tile) => tile.selected), <bool>[
          true,
          false,
          false,
          false,
        ]);
        // The same labelled buttons as on a phone: no desktop composer.
        expect(find.text('Send'), findsOneWidget);
        expect(find.text('Photo'), findsOneWidget);
        await disposeSeniorScene(tester);
      });

      testWidgets('long press offers the short list of message actions', (
        tester,
      ) async {
        _tablet(tester, size);
        await pumpSeniorScene(
          tester,
          SeniorScene.messageActions,
          locale: const Locale('en'),
          brightness: Brightness.light,
        );
        expect(find.text('Reply'), findsOneWidget);
        expect(find.text('Delete message'), findsOneWidget);
        // The sheet ends under its last action instead of filling half the
        // screen.
        expect(
          size.height - tester.getBottomLeft(find.text('Delete message')).dy,
          lessThan(120),
        );
        await disposeSeniorScene(tester);
      });

      testWidgets('incoming call shows accept and decline', (tester) async {
        _tablet(tester, size);
        await pumpSeniorScene(
          tester,
          SeniorScene.incomingCall,
          locale: const Locale('en'),
          brightness: Brightness.light,
        );
        expect(find.text('Accept'), findsOneWidget);
        expect(find.text('Reject'), findsOneWidget);
        // Once in the list and once on the call, not also as its title.
        expect(find.text('Jane (daughter)'), findsNWidgets(2));
        expect(
          size.height - tester.getBottomLeft(find.text('Reject')).dy,
          lessThan(120),
        );
        await disposeSeniorScene(tester);
      });

      testWidgets('settings open over the two sides', (tester) async {
        _tablet(tester, size);
        await pumpSeniorScene(
          tester,
          SeniorScene.settings,
          locale: const Locale('en'),
          brightness: Brightness.light,
        );
        expect(find.byType(SeniorModeSettingsSection), findsOneWidget);
        expect(find.byType(SeniorPeoplePicker), findsOneWidget);
        await disposeSeniorScene(tester);
      });
    });
  }

  for (final (Locale locale, Brightness brightness) in const [
    (Locale('en'), Brightness.light),
    (Locale('cs'), Brightness.dark),
  ]) {
    group('senior screenshot scenes in ${locale.languageCode}', () {
      testWidgets('people list shows the four sample people', (tester) async {
        _phone(tester);
        await pumpSeniorScene(
          tester,
          SeniorScene.people,
          locale: locale,
          brightness: brightness,
        );
        expect(find.byType(SeniorPersonTile), findsNWidgets(4));
        await disposeSeniorScene(tester);
      });

      testWidgets('chat shows the conversation with labelled buttons', (
        tester,
      ) async {
        _phone(tester);
        await pumpSeniorScene(
          tester,
          SeniorScene.chat,
          locale: locale,
          brightness: brightness,
        );
        expect(find.byType(MessageItem), findsNWidgets(4));
        expect(find.byType(SeniorActionButton), findsAtLeastNWidgets(4));
        await disposeSeniorScene(tester);
      });

      testWidgets('long press offers the short list of message actions', (
        tester,
      ) async {
        _phone(tester);
        await pumpSeniorScene(
          tester,
          SeniorScene.messageActions,
          locale: locale,
          brightness: brightness,
        );
        expect(find.byType(MessageItem), findsWidgets);
        await disposeSeniorScene(tester);
      });

      testWidgets('incoming call shows accept and decline', (tester) async {
        _phone(tester);
        await pumpSeniorScene(
          tester,
          SeniorScene.incomingCall,
          locale: locale,
          brightness: brightness,
        );
        expect(find.byType(SeniorActionButton), findsAtLeastNWidgets(2));
        await disposeSeniorScene(tester);
      });

      testWidgets('settings start with the senior mode section', (
        tester,
      ) async {
        _phone(tester);
        await pumpSeniorScene(
          tester,
          SeniorScene.settings,
          locale: locale,
          brightness: brightness,
        );
        expect(find.byType(SeniorModeSettingsSection), findsOneWidget);
        expect(find.byType(SeniorPeoplePicker), findsOneWidget);
        await disposeSeniorScene(tester);
      });
    });
  }
}
