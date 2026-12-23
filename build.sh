#!/bin/bash
# Builds the Sleep Screen kiosk app for old iPads (iOS 12 and up).
#
# Why a script instead of an Xcode project: Xcode 27's build system refuses
# deployment targets below iOS 15. The compiler and linker underneath still
# build fine for iOS 12, so this script calls them directly.
#
#   ./build.sh                          unsigned test build -> build/Payload/SleepScreen.app
#   ./build.sh path/to/profile.mobileprovision
#                                       signed build        -> build/SleepScreen.ipa
#
# The app's bundle ID is read from the profile, so there is nothing to edit.
# Only a wildcard profile needs one: BUNDLE_ID=com.you.SleepScreen ./build.sh ...
#
# Install the .ipa with Apple Configurator (Add > Apps). See docs/SETUP.md.
set -euo pipefail
cd "$(dirname "$0")"

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
BUNDLE_ID="${BUNDLE_ID:-}"
MIN_IOS="12.0"
VERSION="1.2"
BUILD_NUMBER="$(date +%Y%m%d%H%M)"   # always increases, so reinstalls replace the old copy
PROFILE="${1:-}"

if [ ! -d "$DEVELOPER_DIR" ]; then
  echo "Xcode not found at $DEVELOPER_DIR. Install it from the Mac App Store," >&2
  echo "or set DEVELOPER_DIR to its Contents/Developer folder." >&2
  exit 1
fi
if [ -n "$PROFILE" ] && [ ! -f "$PROFILE" ]; then
  echo "No such profile: $PROFILE" >&2
  exit 1
fi

OUT="build"
APP="$OUT/Payload/SleepScreen.app"
rm -rf "$OUT"
mkdir -p "$APP"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"

if [ -n "$PROFILE" ]; then
  echo "==> Reading profile"
  security cms -D -i "$PROFILE" > "$OUT/profile.plist"

  # Get the bundle ID from the profile, build minimal entitlements, find the
  # keychain identity whose certificate the profile contains, and work out
  # when this build stops working. Prints: identity, bundle ID, three dates.
  INFO="$(python3 -I - "$OUT/profile.plist" "$BUNDLE_ID" "$OUT/entitlements.plist" <<'PY'
import hashlib, plistlib, subprocess, sys, time
from datetime import datetime
profile_path, bundle_id, ent_path = sys.argv[1:4]
with open(profile_path, 'rb') as f:
    p = plistlib.load(f)
profile_ends = p['ExpirationDate']            # UTC, no timezone attached
if profile_ends < datetime(*time.gmtime()[:6]):
    sys.exit('This profile expired on %s. See docs/RENEWING.md.' % profile_ends.date())

team = p['TeamIdentifier'][0]
ents = p['Entitlements']
app_id = ents['application-identifier']       # <prefix>.<bundle id>, or <prefix>.*
prefix, allowed = app_id.split('.', 1)
if allowed.endswith('*'):
    if not bundle_id:
        sys.exit('This is a wildcard profile. Choose an ID, for example:\n'
                 '  BUNDLE_ID=com.yourname.SleepScreen ./build.sh <profile>')
    if not bundle_id.startswith(allowed[:-1]):
        sys.exit('Profile allows %s, not %s.' % (allowed, bundle_id))
elif bundle_id and bundle_id != allowed:
    sys.exit('Profile is for %s, not %s.' % (allowed, bundle_id))
else:
    bundle_id = allowed

with open(ent_path, 'wb') as f:
    plistlib.dump({
        'application-identifier': prefix + '.' + bundle_id,
        'com.apple.developer.team-identifier': team,
        'get-task-allow': bool(ents.get('get-task-allow', False)),
    }, f)

certs = {hashlib.sha1(c).hexdigest().upper(): c for c in p['DeveloperCertificates']}
found = subprocess.run(['security', 'find-identity', '-v', '-p', 'codesigning'],
                       stdout=subprocess.PIPE, universal_newlines=True).stdout
for line in found.splitlines():
    parts = line.split()
    if len(parts) > 1 and parts[1] in certs:
        identity = parts[1]
        break
else:
    sys.exit('None of the certificates in this profile are valid in your keychain.\n'
             'Either the certificate expired, or its private key is on another Mac.\n'
             'See Troubleshooting in docs/SETUP.md.')

end = subprocess.run(['/usr/bin/openssl', 'x509', '-inform', 'DER', '-noout', '-enddate'],
                     input=certs[identity], stdout=subprocess.PIPE, check=True).stdout.decode()
cert_ends = datetime.strptime(end.strip().split('=', 1)[1], '%b %d %H:%M:%S %Y %Z')
print(identity, bundle_id, profile_ends.date(), cert_ends.date(),
      min(profile_ends, cert_ends).date())
PY
)"
  read -r IDENTITY BUNDLE_ID PROFILE_ENDS CERT_ENDS RENEW_BY <<< "$INFO"
fi
BUNDLE_ID="${BUNDLE_ID:-com.example.SleepScreen}"   # unsigned test builds only

echo "==> Compiling for iOS $MIN_IOS"
# -Werror + unguarded-availability: fail if the code uses any API newer than iOS 12.
xcrun --sdk iphoneos clang \
  -target "arm64-apple-ios$MIN_IOS" -isysroot "$SDK" \
  -fobjc-arc -fmodules -Os -Wall -Wunguarded-availability -Werror \
  SleepScreen/*.m \
  -framework UIKit -framework WebKit \
  -o "$APP/SleepScreen"

echo "==> Launch screen"
xcrun ibtool --compile "$APP/LaunchScreen.storyboardc" \
  --minimum-deployment-target "$MIN_IOS" --target-device ipad \
  SleepScreen/LaunchScreen.storyboard

echo "==> Page"
cp index.html "$APP/index.html"

echo "==> Info.plist"
# Fill in the $(...) placeholders that Xcode would normally substitute.
sed -e 's/$(EXECUTABLE_NAME)/SleepScreen/' \
    -e "s/\$(PRODUCT_BUNDLE_IDENTIFIER)/$BUNDLE_ID/" \
    -e 's/$(PRODUCT_NAME)/SleepScreen/' \
    SleepScreen/Info.plist > "$APP/Info.plist"
plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP/Info.plist"
plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$APP/Info.plist"
plutil -replace MinimumOSVersion -string "$MIN_IOS" "$APP/Info.plist"
plutil -replace CFBundleSupportedPlatforms -json '["iPhoneOS"]' "$APP/Info.plist"
plutil -replace UIDeviceFamily -json '[2]' "$APP/Info.plist"
plutil -replace DTPlatformName -string iphoneos "$APP/Info.plist"
plutil -replace DTSDKName -string "iphoneos$(xcrun --sdk iphoneos --show-sdk-version)" "$APP/Info.plist"
plutil -convert binary1 "$APP/Info.plist"
printf 'APPL????' > "$APP/PkgInfo"

if [ -z "$PROFILE" ]; then
  echo "==> Unsigned build done: $APP"
  echo "    Pass a .mobileprovision to sign and package an .ipa."
  exit 0
fi

echo "==> Signing with $PROFILE"
cp "$PROFILE" "$APP/embedded.mobileprovision"

codesign --force --timestamp=none --sign "$IDENTITY" \
  --entitlements "$OUT/entitlements.plist" "$APP"
codesign --verify --strict "$APP"

(cd "$OUT" && zip -qry SleepScreen.ipa Payload)
echo "==> Signed: $OUT/SleepScreen.ipa"
echo "    Bundle ID:           $BUNDLE_ID"
echo "    Profile expires:     $PROFILE_ENDS"
echo "    Certificate expires: $CERT_ENDS"
echo "    ** Renew before $RENEW_BY (put it in your calendar; see docs/RENEWING.md)"
