#!/usr/bin/env python3
"""Writes the AltStore source for one Ozvi se IPA.

The version, the build number and the privacy descriptions are read from the
IPA itself, so the source cannot drift from what is installed.
"""

import argparse
import datetime
import json
import os
import plistlib
import zipfile

REPOSITORY = "petrleocompel/ozvi-se"
RAW = f"https://raw.githubusercontent.com/{REPOSITORY}/main"
TINT = "#E4572E"
SUBTITLE = "A simple chat with a few people, for seniors."
DESCRIPTION = (
    "Ozvi se is a simple chat with a few people, for someone who finds a full "
    "chat app too much. The home screen shows a short list of people as large "
    "tiles. A conversation has large labelled buttons to call, send a photo, "
    "record a voice message and send.\n\n"
    "A helper sets it up in Settings > Accessibility > Senior mode.\n\n"
    "It is an unofficial fork of the Fluxer app and needs a Fluxer account. "
    "It is not affiliated with or endorsed by Fluxer.\n\n"
    "Installed this way, the app gets no push notifications: a message or a "
    "call only shows while the app is open."
)
SCREENSHOTS = [
    "01-people.png",
    "02-chat.png",
    "03-message-actions.png",
    "04-incoming-call.png",
    "05-settings.png",
]


def read_info_plist(ipa_path):
    with zipfile.ZipFile(ipa_path) as archive:
        names = [
            name
            for name in archive.namelist()
            if name.startswith("Payload/")
            and name.endswith(".app/Info.plist")
            and name.count("/") == 2
        ]
        if len(names) != 1:
            raise SystemExit(f"expected one app in {ipa_path}, found {names}")
        return plistlib.loads(archive.read(names[0]))


def build_source(ipa_path, download_url, notes, date):
    info = read_info_plist(ipa_path)
    privacy = {
        key: value
        for key, value in sorted(info.items())
        if key.startswith("NS") and key.endswith("UsageDescription")
    }
    icon = f"{RAW}/assets/images/app_icon.png"
    version = {
        "version": info["CFBundleShortVersionString"],
        "buildVersion": str(info["CFBundleVersion"]),
        "date": date,
        "localizedDescription": notes,
        "downloadURL": download_url,
        "size": os.path.getsize(ipa_path),
        "minOSVersion": info.get("MinimumOSVersion", "16.0"),
    }
    app = {
        "name": info.get("CFBundleDisplayName", "Ozvi se"),
        "bundleIdentifier": info["CFBundleIdentifier"],
        "developerName": "petrleocompel",
        "subtitle": SUBTITLE,
        "localizedDescription": DESCRIPTION,
        "iconURL": icon,
        "tintColor": TINT,
        "category": "social",
        "screenshots": [
            {
                "imageURL": f"{RAW}/fastlane/screenshots/en-US/{name}",
                "width": 1320,
                "height": 2868,
            }
            for name in SCREENSHOTS
        ],
        "versions": [version],
        "appPermissions": {"entitlements": [], "privacy": privacy},
    }
    return {
        "name": "Ozvi se",
        "subtitle": SUBTITLE,
        "description": DESCRIPTION,
        "iconURL": icon,
        "website": f"https://github.com/{REPOSITORY}",
        "tintColor": TINT,
        "featuredApps": [app["bundleIdentifier"]],
        "apps": [app],
        "news": [],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ipa", required=True)
    parser.add_argument("--download-url", required=True)
    parser.add_argument("--notes", default="")
    parser.add_argument("--date", default="")
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    date = args.date or datetime.datetime.now(datetime.timezone.utc).strftime(
        "%Y-%m-%dT%H:%M:%SZ"
    )
    source = build_source(args.ipa, args.download_url, args.notes, date)
    with open(args.output, "w", encoding="utf-8") as output:
        json.dump(source, output, indent=2, ensure_ascii=False)
        output.write("\n")
    app = source["apps"][0]
    latest = app["versions"][0]
    print(
        f"{app['bundleIdentifier']} {latest['version']} "
        f"({latest['buildVersion']}), {latest['size']} bytes"
    )


if __name__ == "__main__":
    main()
