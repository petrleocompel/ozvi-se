<p align="center">
  <img alt="Ozvi se logo: a speech bubble with a heart" src="docs/media/ozvi-se-icon.svg" width="120">
</p>

<h1 align="center">Ozvi se</h1>

<p align="center">
  <b>A simple chat with a few people, for seniors.</b><br>
  An unofficial fork of the <a href="https://github.com/fluxerapp/flutter_client">Fluxer app for iOS and Android</a>.
</p>

<p align="center">
  <img alt="Home screen with four people as large tiles and a Settings button" src="fastlane/screenshots/en-US/01-people.png" width="230">
  <img alt="Conversation with large Call, Video call, Photo, Record and Send buttons" src="fastlane/screenshots/en-US/02-chat.png" width="230">
  <img alt="Incoming call with large Accept and Reject buttons" src="fastlane/screenshots/en-US/04-incoming-call.png" width="230">
</p>

<p align="center">
  <img alt="On a tablet the list of people sits beside the open conversation" src="fastlane/screenshots/en-US/ipad-landscape-02-chat.png" width="720">
</p>

> **Česky:** „Ozvi se“ je jednoduchý chat s pár blízkými lidmi pro seniory. Je to neoficiální fork aplikace Fluxer, který skryje vše kromě krátkého seznamu lidí, psaní, fotek, hlasových zpráv a hovorů. Co člověk uvidí, nastaví pomocník v **Nastavení → Přístupnost → Režim pro seniory**.

## Why this fork exists

Fluxer is built for communities: tabs, a list of communities, channels, search, reactions and a long menu on every message. That is too much for an older person who only wants to write to or call a few family members. One wrong tap takes them somewhere they can't get back from.

This fork hides everything except those few people. *Ozvi se* is Czech for "get in touch".

It is a fork, not a setting in the official app, because its builds start in the simple mode and it is meant to become a separate app with its own name. The official app stays a full community client.

The account, messages and calls are still Fluxer's. The person needs a Fluxer account, and the family can keep using the official Fluxer app.

## What it adds

With senior mode on, a phone shows:

- A home screen with only a short list of people as large tiles, and a Settings button. No tabs, community list, search or promotions.
- In a conversation, large labelled **Call** and **Video call** buttons, and a message box with labelled **Photo**, **Record** and **Send** buttons.
- A short message menu (Reply, Copy text, Delete), and no swipe or double-tap actions on messages.
- Large **Accept** and **Reject** buttons for an incoming call, which can't be swiped away by mistake.
- Larger text and switches, and higher-contrast text and borders.

A tablet shows the list of people beside the open conversation, upright and sideways. Senior mode keeps this touch layout at every window size and with a mouse or trackpad attached, so the app never turns into the desktop one.

A helper sets it up in **Settings → Accessibility → Senior mode**: turn it on or off, pick the text size, choose which people appear on the home screen, and allow or hide calls, photos and voice messages. The choices are saved on the device only.

The fork also changes:

- The name under the icon on iOS and Android, to "Ozvi se".
- The app icon, the launch logo, the notification icon and the logo on the call screen, to a speech bubble with a heart. The sources are `docs/media/ozvi-se-icon.svg` and `docs/media/ozvi-se-symbol.svg`.
- The build defaults, so builds made with the files in `tool/dart_defines/` start with senior mode on (`SENIOR_MODE_DEFAULT`).
- Fastlane, which gets a lane that takes the screenshots above.

The code is in `lib/features/senior_mode/`, with tests in `test/features/senior_mode/`.

## Status

- This fork is not affiliated with or endorsed by Fluxer.
- There is an unsigned build for iPhone and iPad that you install with AltStore, see [Install on an iPhone or iPad](#install-on-an-iphone-or-ipad). There is no Android build yet.
- The name and the default icon are its own. The app identifiers, the text inside the app, the other icons you can pick in **Settings → App icon** and the desktop icons are still Fluxer's. Fluxer's [name and marks policy](https://fluxer.com/governance#name-and-marks) asks a distributed fork to use its own name and logo, so replace those before you give a build to anyone.
- It has been run on iOS simulators with sample people, on a phone and a tablet. It has not been used with a real account on a device yet. The Android and desktop builds are untried.

## Install on an iPhone or iPad

The app is not in the App Store. You install it with [AltStore](https://altstore.io) or [SideStore](https://sidestore.io), which sign it with your own Apple ID.

In AltStore, open **Sources**, tap **+** and add:

```
https://github.com/petrleocompel/ozvi-se/releases/latest/download/altstore-source.json
```

Or download `ozvi-se.ipa` from the [latest release](https://github.com/petrleocompel/ozvi-se/releases/latest) and open it with AltStore or SideStore.

An app installed this way has limits:

- It gets no push notifications. A message or a call only shows while the app is open.
- You can't share into it from other apps, and it can't share the phone's screen.
- With a free Apple ID it has to be refreshed every 7 days, which AltStore does when it can reach your computer.

To make a new build, run the **Ozvi se AltStore IPA** workflow in the Actions tab. It builds the IPA on GitHub and publishes it as a release with the AltStore source. It needs no certificate or secret.

## Screenshots

To take the screenshots of senior mode on an iOS simulator, run:

```bash
bundle exec fastlane ios senior_screenshots
```

It shows each screen with sample people and saves the pictures to `fastlane/screenshots/<language>/`. It needs no account. Pass `device:"iPhone 17"`, `locales:"cs,en"` or `appearance:dark` to change the simulator, the languages or the theme.

For a tablet, pass an iPad, e.g. `device:"iPad Pro 13-inch (M5)"`. Its files start with `ipad-`. To capture it sideways, rotate the booted simulator first (**Controls → Rotate Left**) and run the lane again; those files start with `ipad-landscape-`.

## Development

You need Flutter 3.50.4 on the stable channel and [rustup](https://rustup.rs). This runs the canary app on Android:

```sh
git clone --recurse-submodules https://github.com/petrleocompel/ozvi-se.git
cd ozvi-se
flutter config --enable-native-assets
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
bash tool/install_hooks.sh
dart tool/configure_build.dart && flutter pub get
dart run build_runner build
tool/dev.sh unifiedpush
```

For an iOS simulator, add the Rust targets with `rustup target add aarch64-apple-ios aarch64-apple-ios-sim`. The screenshot lane above builds and runs the app there; `tool/dev.sh apns` is the upstream way to run it.

## Branches

- `main` is this fork: upstream `canary` plus senior mode.
- `canary`, `beta` and `stable` mirror [fluxerapp/flutter_client](https://github.com/fluxerapp/flutter_client) and carry no changes.

## Contributing

- Changes to senior mode are welcome as pull requests against `main`
- Fixes to anything else belong upstream, in [fluxerapp/flutter_client](https://github.com/fluxerapp/flutter_client). Read its [contributing guide](CONTRIBUTING.md) first
- Sign off every commit ([DCO](DCO))

## Licence

- Code is [AGPL-3.0](LICENSE) with an [app store exception](LICENSE-APPSTORE-EXCEPTION), the same as upstream
- Fluxer and its logo belong to Fluxer; see the [name and marks policy](https://fluxer.com/governance#name-and-marks)
