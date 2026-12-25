#!/bin/bash
# Signed archive and TestFlight upload. Never enables xtrace. Never prints secret values.
set -eo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_GROUP="group.com.keremsekerci.toll"
KEYCHAIN_PATH="${RUNNER_TEMP}/toll.keychain-db"
KEYCHAIN_PASSWORD="$(openssl rand -base64 32)"
READY=1
REASONS=()

cleanup() {
  security delete-keychain "$KEYCHAIN_PATH" >/dev/null 2>&1 || true
  rm -f "${RUNNER_TEMP}/dist.p12"
  rm -rf "${HOME}/.private_keys" "${HOME}/private_keys" "${HOME}/.appstoreconnect"
  find "${RUNNER_TEMP}" -name '*.mobileprovision' -delete 2>/dev/null || true
  find "${RUNNER_TEMP}" -name 'AuthKey_*.p8' -delete 2>/dev/null || true
  rm -f "${RUNNER_TEMP}"/profile-*.plist "${RUNNER_TEMP}/ExportOptions.plist"
}
trap cleanup EXIT

mask() {
  if [ -n "${1:-}" ]; then
    printf '%s\n' "::add-mask::${1}"
  fi
}

mask "${IOS_DIST_P12_PASSWORD:-}"
mask "$KEYCHAIN_PASSWORD"
mask "${ASC_KEY_P8_BASE64:-}"
mask "${IOS_DIST_P12_BASE64:-}"

note_missing() {
  READY=0
  REASONS+=("$1")
  echo "$1"
}

require_present() {
  local name="$1"
  if [ -z "${!name:-}" ]; then
    note_missing "Missing GitHub Actions secret: ${name}"
  fi
}

for secret in \
  IOS_DIST_P12_BASE64 IOS_DIST_P12_PASSWORD \
  PROFILE_APP_BASE64 PROFILE_MONITOR_BASE64 PROFILE_SHIELDACTION_BASE64 PROFILE_SHIELDCONFIG_BASE64 PROFILE_WIDGETS_BASE64 \
  ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8_BASE64 APPLE_TEAM_ID
do
  require_present "$secret"
done

decode_profile() {
  local label="$1"
  local b64_name="$2"
  local expected_bundle="$3"
  local xc_key="$4"
  local prov="${RUNNER_TEMP}/${label}.mobileprovision"
  local plist="${RUNNER_TEMP}/profile-${label}.plist"
  if [ -z "${!b64_name:-}" ]; then
    return
  fi
  if ! printf '%s' "${!b64_name}" | base64 --decode > "$prov"; then
    note_missing "${label}: could not decode the provisioning profile secret."
    return
  fi
  if ! security cms -D -i "$prov" > "$plist" 2>/dev/null; then
    note_missing "${label}: the profile could not be read as a signed plist."
    return
  fi
  local name bundle fc group group_ok fc_ok
  name="$(/usr/libexec/PlistBuddy -c 'Print Name' "$plist" 2>/dev/null || true)"
  bundle="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:application-identifier' "$plist" 2>/dev/null || true)"
  bundle="${bundle#*.}"
  fc="$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:com.apple.developer.family-controls' "$plist" 2>/dev/null || true)"
  fc_ok=0
  case "$fc" in
    true|TRUE|YES|yes|1) fc_ok=1 ;;
  esac
  group_ok=0
  local index=0
  while true; do
    group="$(/usr/libexec/PlistBuddy -c "Print :Entitlements:com.apple.security.application-groups:${index}" "$plist" 2>/dev/null || true)"
    if [ -z "$group" ]; then
      break
    fi
    if [ "$group" = "$APP_GROUP" ]; then
      group_ok=1
    fi
    index=$((index + 1))
  done
  echo "Profile ${label}: name='${name}' bundle='${bundle}' family-controls=${fc_ok} app-group=${group_ok}"
  if [ "$bundle" != "$expected_bundle" ]; then
    note_missing "${label}: bundle id is '${bundle}', expected ${expected_bundle}."
  fi
  # The widget extension does not touch Screen Time, so its profile needs only the app group.
  if [ "$fc_ok" -ne 1 ] && [ "$label" != "widgets" ]; then
    note_missing "${label}: com.apple.developer.family-controls is missing. Enable Family Controls (Distribution) on the App ID and regenerate this App Store profile."
  fi
  if [ "$group_ok" -ne 1 ]; then
    note_missing "${label}: app group ${APP_GROUP} is missing."
  fi
  case "$name" in
    ""|*[!A-Za-z0-9\ ._-]*)
      note_missing "${label}: profile name is empty or has characters this workflow will not embed."
      ;;
    *)
      printf -v "$xc_key" '%s' "$name"
      local uuid dest
      uuid="$(/usr/libexec/PlistBuddy -c 'Print UUID' "$plist" 2>/dev/null || true)"
      if [ -n "$uuid" ]; then
        dest="${HOME}/Library/MobileDevice/Provisioning Profiles"
        mkdir -p "$dest"
        cp "$prov" "${dest}/${uuid}.mobileprovision"
      fi
      ;;
  esac
}

NAME_APP=""
NAME_MONITOR=""
NAME_SHIELDACTION=""
NAME_SHIELDCONFIG=""
NAME_WIDGETS=""

if [ "$READY" -eq 1 ]; then
  decode_profile "app" PROFILE_APP_BASE64 "com.keremsekerci.toll" NAME_APP
  decode_profile "monitor" PROFILE_MONITOR_BASE64 "com.keremsekerci.toll.monitor" NAME_MONITOR
  decode_profile "shieldaction" PROFILE_SHIELDACTION_BASE64 "com.keremsekerci.toll.shieldaction" NAME_SHIELDACTION
  decode_profile "shieldconfig" PROFILE_SHIELDCONFIG_BASE64 "com.keremsekerci.toll.shieldconfig" NAME_SHIELDCONFIG
  decode_profile "widgets" PROFILE_WIDGETS_BASE64 "com.keremsekerci.toll.widgets" NAME_WIDGETS
fi

# Run number x 100 + attempt: always rises, also across re-runs (run 7 attempt 3 was uploaded as 73 under the old
# scheme, so every later number has to be above that; run 9 becomes 901).
BUILD_NUMBER=$(( ${GITHUB_RUN_NUMBER:-1} * 100 + ${GITHUB_RUN_ATTEMPT:-1} ))
echo "Build number ${BUILD_NUMBER}"

unsigned_archive() {
  echo "Compiling an unsigned archive so the project is proven to build."
  xcodebuild archive \
    -project Toll.xcodeproj \
    -scheme Toll \
    -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath "${RUNNER_TEMP}/Toll-unsigned.xcarchive" \
    -derivedDataPath "${RUNNER_TEMP}/DerivedDataUnsigned" \
    CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    DEVELOPMENT_TEAM=""
}

if [ "$READY" -ne 1 ]; then
  unsigned_archive
  echo "========================================"
  echo "ARCHIVE SUCCEEDED (unsigned)."
  echo "UPLOAD WAS NOT ATTEMPTED."
  echo "========================================"
  echo "Preflight failed:"
  for reason in "${REASONS[@]}"; do
    echo " - ${reason}"
  done
  cat <<'EOF'

The profiles installed in GitHub Actions do not yet authorize this archive to be signed for TestFlight.
Family Controls (Distribution) has to be present on the four Screen Time App Store profiles (app, monitor, shield action, shield config), and the app group group.com.keremsekerci.toll on all five (the widgets profile needs only the app group).

What to do:
1. In Certificates, Identifiers & Profiles, open all four App IDs and confirm Family Controls (Distribution) is enabled under Additional Capabilities.
2. Create the App ID com.keremsekerci.toll.widgets with App Groups (group.com.keremsekerci.toll) and an App Store profile for it.
3. Regenerate the App Store profiles and update PROFILE_APP_BASE64, PROFILE_MONITOR_BASE64, PROFILE_SHIELDACTION_BASE64, PROFILE_SHIELDCONFIG_BASE64 and PROFILE_WIDGETS_BASE64.
4. Re-run this workflow.
EOF
  exit 1
fi

install_certificate() {
  printf '%s' "$IOS_DIST_P12_BASE64" | base64 --decode > "${RUNNER_TEMP}/dist.p12"
  security create-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH"
  security set-keychain-settings -lut 21600 "$KEYCHAIN_PATH"
  security unlock-keychain -p "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH"
  security import "${RUNNER_TEMP}/dist.p12" \
    -k "$KEYCHAIN_PATH" \
    -P "$IOS_DIST_P12_PASSWORD" \
    -f pkcs12 \
    -T /usr/bin/codesign \
    -T /usr/bin/security
  security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$KEYCHAIN_PASSWORD" "$KEYCHAIN_PATH"
  security list-keychains -d user -s "$KEYCHAIN_PATH"
  security default-keychain -s "$KEYCHAIN_PATH"
}

write_signing_config() {
  cat > Config/Signing.xcconfig <<EOF
TOLL_PROFILE_APP = ${NAME_APP}
TOLL_PROFILE_MONITOR = ${NAME_MONITOR}
TOLL_PROFILE_SHIELDACTION = ${NAME_SHIELDACTION}
TOLL_PROFILE_SHIELDCONFIG = ${NAME_SHIELDCONFIG}
TOLL_PROFILE_WIDGETS = ${NAME_WIDGETS}
EOF
}

write_export_options() {
  cat > "${RUNNER_TEMP}/ExportOptions.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>signingStyle</key>
	<string>manual</string>
	<key>teamID</key>
	<string>${APPLE_TEAM_ID}</string>
	<key>uploadSymbols</key>
	<true/>
	<key>destination</key>
	<string>export</string>
	<key>provisioningProfiles</key>
	<dict>
		<key>com.keremsekerci.toll</key>
		<string>${NAME_APP}</string>
		<key>com.keremsekerci.toll.monitor</key>
		<string>${NAME_MONITOR}</string>
		<key>com.keremsekerci.toll.shieldaction</key>
		<string>${NAME_SHIELDACTION}</string>
		<key>com.keremsekerci.toll.shieldconfig</key>
		<string>${NAME_SHIELDCONFIG}</string>
		<key>com.keremsekerci.toll.widgets</key>
		<string>${NAME_WIDGETS}</string>
	</dict>
</dict>
</plist>
EOF
}

install_certificate
write_signing_config
write_export_options

echo "Archiving with manual signing."
xcodebuild archive \
  -project Toll.xcodeproj \
  -scheme Toll \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "${RUNNER_TEMP}/Toll.xcarchive" \
  -derivedDataPath "${RUNNER_TEMP}/DerivedData" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="Apple Distribution"

echo "Exporting the App Store package."
rm -rf "${RUNNER_TEMP}/export"
xcodebuild -exportArchive \
  -archivePath "${RUNNER_TEMP}/Toll.xcarchive" \
  -exportPath "${RUNNER_TEMP}/export" \
  -exportOptionsPlist "${RUNNER_TEMP}/ExportOptions.plist"

IPA="$(find "${RUNNER_TEMP}/export" -name '*.ipa' -print -quit)"
if [ -z "$IPA" ]; then
  echo "Export did not produce an ipa."
  exit 1
fi

if [ -z "${ASC_APP_ID:-}" ]; then
  echo "The signed archive is built, but ASC_APP_ID is not set."
  echo "Add the Apple ID of the Toll app record (Toll: Pay to Scroll, bundle com.keremsekerci.toll) as the ASC_APP_ID secret, then re-run."
  exit 1
fi
echo "ASC_APP_ID is set. Uploading build ${BUILD_NUMBER}."

mkdir -p "${HOME}/.private_keys"
printf '%s' "$ASC_KEY_P8_BASE64" | base64 --decode > "${HOME}/.private_keys/AuthKey_${ASC_KEY_ID}.p8"
chmod 600 "${HOME}/.private_keys/AuthKey_${ASC_KEY_ID}.p8"

if ! xcrun altool --upload-app -f "$IPA" -t ios --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"; then
  echo "Upload failed."
  echo "If Apple reports that no application record was found, confirm Toll: Pay to Scroll exists for bundle com.keremsekerci.toll."
  echo "If Apple reports an invalid profile or a missing entitlement, regenerate the four App Store profiles after Family Controls (Distribution) is enabled and update the PROFILE_* secrets."
  exit 1
fi

echo "Upload accepted for build ${BUILD_NUMBER}. App Store Connect still has to finish processing before the build appears in TestFlight."
