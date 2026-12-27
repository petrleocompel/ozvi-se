import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/device_flag_provider.dart';
import 'package:fluxer_app/core/local_settings/local_setting_keys.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/features/senior_mode/domain/senior_mode.dart';

final Provider<bool> seniorModeProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(deviceFlagProvider(LocalSettingKeys.seniorModeEnabled)),
);

final Provider<bool> seniorCallsEnabledProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(deviceFlagProvider(LocalSettingKeys.seniorModeCallsEnabled)),
);

final Provider<bool> seniorPhotosEnabledProvider = Provider<bool>(
  (Ref ref) =>
      ref.watch(deviceFlagProvider(LocalSettingKeys.seniorModePhotosEnabled)),
);

final Provider<bool> seniorVoiceMessagesEnabledProvider = Provider<bool>(
  (Ref ref) => ref.watch(
    deviceFlagProvider(LocalSettingKeys.seniorModeVoiceMessagesEnabled),
  ),
);

final NotifierProvider<SeniorTextSizeSetting, SeniorTextSize>
seniorTextSizeProvider =
    NotifierProvider<SeniorTextSizeSetting, SeniorTextSize>(
      SeniorTextSizeSetting.new,
    );

class SeniorTextSizeSetting extends Notifier<SeniorTextSize> {
  @override
  SeniorTextSize build() {
    final LocalSettingsStore store = ref.watch(localSettingsStoreProvider);
    SeniorTextSize read() => SeniorTextSize.fromIndex(
      store.read(LocalSettingKeys.seniorModeTextSize),
    );
    void sync() => state = read();
    store.addListener(sync);
    ref.onDispose(() => store.removeListener(sync));
    return read();
  }

  void set(SeniorTextSize size) => ref
      .read(localSettingsStoreProvider)
      .write(LocalSettingKeys.seniorModeTextSize, size.index);
}

final Provider<double> seniorTextScaleBoostProvider = Provider<double>(
  (Ref ref) => ref.watch(seniorModeProvider)
      ? ref.watch(seniorTextSizeProvider).scale
      : 1,
);

final NotifierProvider<SeniorPeopleSetting, List<String>> seniorPeopleProvider =
    NotifierProvider<SeniorPeopleSetting, List<String>>(
      SeniorPeopleSetting.new,
    );

class SeniorPeopleSetting extends Notifier<List<String>> {
  @override
  List<String> build() {
    final LocalSettingsStore store = ref.watch(localSettingsStoreProvider);
    void sync() => state = store.read(LocalSettingKeys.seniorModePeople);
    store.addListener(sync);
    ref.onDispose(() => store.removeListener(sync));
    return store.read(LocalSettingKeys.seniorModePeople);
  }

  @override
  bool updateShouldNotify(List<String> previous, List<String> next) =>
      !listEquals(previous, next);

  void toggle(String channelId) {
    final List<String> next = state.contains(channelId)
        ? <String>[
            for (final String id in state)
              if (id != channelId) id,
          ]
        : <String>[...state, channelId];
    ref
        .read(localSettingsStoreProvider)
        .write(LocalSettingKeys.seniorModePeople, next);
  }

  void clear() => ref
      .read(localSettingsStoreProvider)
      .write(LocalSettingKeys.seniorModePeople, const <String>[]);
}
