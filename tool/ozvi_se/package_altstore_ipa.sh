#!/usr/bin/env bash
# Packs an unsigned Runner.app into an IPA that AltStore or SideStore can
# install. They sign the app with the user's own Apple ID.
#
# The app extensions are left out. They need an app group, which a sideloaded
# app does not get, and each one would use up one of the three app IDs a free
# Apple ID allows.
set -euo pipefail

usage() {
  echo "usage: tool/ozvi_se/package_altstore_ipa.sh <Runner.app> <output.ipa> [bundle id]" >&2
  exit 2
}

[[ $# -ge 2 ]] || usage
APP="$1"
OUTPUT="$2"
BUNDLE_ID="${3:-io.github.petrleocompel.ozvise}"

[[ -d "${APP}" && -f "${APP}/Info.plist" ]] || {
  echo "error: ${APP} is not an app bundle" >&2
  exit 1
}

WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

mkdir "${WORK}/Payload"
cp -R "${APP}" "${WORK}/Payload/Runner.app"
PACKED="${WORK}/Payload/Runner.app"

rm -rf "${PACKED}/PlugIns" "${PACKED}/_CodeSignature" "${PACKED}/embedded.mobileprovision"
find "${PACKED}" -name "_CodeSignature" -type d -prune -exec rm -rf {} +

/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier ${BUNDLE_ID}" "${PACKED}/Info.plist"

mkdir -p "$(dirname "${OUTPUT}")"
OUTPUT_ABS="$(cd "$(dirname "${OUTPUT}")" && pwd)/$(basename "${OUTPUT}")"
rm -f "${OUTPUT_ABS}"
(cd "${WORK}" && zip -qry "${OUTPUT_ABS}" Payload)

echo "Packed ${OUTPUT_ABS} (${BUNDLE_ID})"
