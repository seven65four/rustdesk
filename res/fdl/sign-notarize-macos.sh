#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."

: "${APPLE_SIGN_IDENTITY:?Developer ID Application identity is required}"
: "${APPLE_TEAM_ID:?Apple Team ID is required}"
: "${APPLE_NOTARY_KEY_ID:?App Store Connect team key ID is required}"
: "${APPLE_NOTARY_ISSUER_ID:?App Store Connect issuer ID is required}"
: "${APPLE_NOTARY_KEY_P8_B64:?App Store Connect team private key is required}"
: "${RUNNER_TEMP:?A private temporary directory is required}"

case "$APPLE_SIGN_IDENTITY" in
  "Developer ID Application: "*" ($APPLE_TEAM_ID)") ;;
  *) echo "The signing identity must be Developer ID Application from the configured Apple team." >&2; exit 1 ;;
esac

arch=$(uname -m)
source_app="flutter/build/macos/Build/Products/Release/RustDesk.app"
scratch=$(mktemp -d "$RUNNER_TEMP/fdl-macos.XXXXXX")
trap 'rm -r "$scratch"' EXIT
mkdir -p "$scratch/image" dist/signed
app="$scratch/image/FDL QuickSupport.app"
ditto "$source_app" "$app"
ln -s /Applications "$scratch/image/Applications"

bash .github/scripts/sign-macos-app.sh "$app" "$APPLE_SIGN_IDENTITY" flutter/macos/Runner/Release.entitlements
app_signature=$(codesign --display --verbose=4 "$app" 2>&1)
grep -Fxq "Authority=$APPLE_SIGN_IDENTITY" <<<"$app_signature"
grep -Fxq "TeamIdentifier=$APPLE_TEAM_ID" <<<"$app_signature"

dmg="dist/signed/FDL-QuickSupport-1.5.3-$arch.dmg"
hdiutil create -quiet -volname "FDL QuickSupport" -srcfolder "$scratch/image" -format UDZO "$dmg"
codesign --force --timestamp --sign "$APPLE_SIGN_IDENTITY" "$dmg"
codesign --verify --strict "$dmg"

key="$scratch/AuthKey.p8"
printf '%s' "$APPLE_NOTARY_KEY_P8_B64" | base64 -D > "$key"
unset APPLE_NOTARY_KEY_P8_B64
response="$scratch/notary.json"
xcrun notarytool submit "$dmg" --key "$key" --key-id "$APPLE_NOTARY_KEY_ID" \
  --issuer "$APPLE_NOTARY_ISSUER_ID" --wait --timeout 45m --output-format json > "$response"
status=$(plutil -extract status raw "$response")
submission_id=$(plutil -extract id raw "$response")
printf 'Apple notarization %s: %s\n' "$submission_id" "$status"
test "$status" = Accepted
xcrun stapler staple "$dmg"
xcrun stapler validate "$dmg"
spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
(cd dist/signed && shasum -a 256 "FDL-QuickSupport-1.5.3-$arch.dmg" > SHA256SUMS.txt)
