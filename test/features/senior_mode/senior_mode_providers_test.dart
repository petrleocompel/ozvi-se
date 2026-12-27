import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/local_settings/device_flag_provider.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';
import 'package:fluxer_app/features/senior_mode/providers/senior_mode_provider.dart';

import '../../helpers/open_test_device_database.dart';

void main() {
  late DeviceDatabase device;

  setUp(() => device = openTestDeviceDatabase());

  Future<ProviderContainer> start() async {
    final ProviderContainer container = ProviderContainer(
      overrides: [deviceDatabaseProvider.overrideWithValue(device)],
    );
    addTearDown(container.dispose);
    await container.read(localSettingsStoreProvider).load();
    return container;
  }

  test('is off unless the build or the user turns it on', () async {
    final ProviderContainer container = await start();
    expect(container.read(seniorModeProvider), isFalse);
    expect(container.read(seniorTextScaleBoostProvider), 1);
  });

  test('turning it on boosts text by the chosen size', () async {
    final ProviderContainer container = await start();
    container
        .read(deviceFlagProvider(LocalSettingKeys.seniorModeEnabled).notifier)
        .set(value: true);
    expect(container.read(seniorModeProvider), isTrue);
    expect(
      container.read(seniorTextScaleBoostProvider),
      SeniorTextSize.larger.scale,
    );

    container.read(seniorTextSizeProvider.notifier).set(SeniorTextSize.largest);
    expect(
      container.read(seniorTextScaleBoostProvider),
      SeniorTextSize.largest.scale,
    );
  });

  test('calls, photos and voice messages are allowed by default', () async {
    final ProviderContainer container = await start();
    expect(container.read(seniorCallsEnabledProvider), isTrue);
    expect(container.read(seniorPhotosEnabledProvider), isTrue);
    expect(container.read(seniorVoiceMessagesEnabledProvider), isTrue);

    container
        .read(
          deviceFlagProvider(LocalSettingKeys.seniorModeCallsEnabled).notifier,
        )
        .set(value: false);
    expect(container.read(seniorCallsEnabledProvider), isFalse);
  });

  test('chosen people are toggled in order and survive a restart', () async {
    final ProviderContainer container = await start();
    expect(container.read(seniorPeopleProvider), isEmpty);

    container.read(seniorPeopleProvider.notifier)
      ..toggle('200')
      ..toggle('100')
      ..toggle('300')
      ..toggle('100');
    expect(container.read(seniorPeopleProvider), <String>['200', '300']);
    await container.read(localSettingsStoreProvider).flush();

    final ProviderContainer restarted = await start();
    expect(restarted.read(seniorPeopleProvider), <String>['200', '300']);

    restarted.read(seniorPeopleProvider.notifier).clear();
    expect(restarted.read(seniorPeopleProvider), isEmpty);
  });
}
