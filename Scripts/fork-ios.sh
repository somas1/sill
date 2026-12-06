#!/bin/bash
# Builds the fork's iOS app as "Sill Extended", with the amber icon, beside the App Store's Sill.
#
#   Scripts/fork-ios.sh                    build for a device (Debug), print the app's path
#   Scripts/fork-ios.sh --install DEVICE   …then install it on DEVICE (a name or UDID devicectl knows)
#
# Everything that makes it the fork's is a command-line override, so the project stays as upstream
# has it: the name under the icon, the icon set (AppIconExtended, from design/AppIcon-Extended.svg),
# the team and the bundle identifier. Its own identifier means its own settings, saved Macs and
# device key: it pairs with a Mac on its own.
#
#   SILL_FORK_TEAM     the signing team (default 227FKZG73J)
#   SILL_FORK_BUNDLE   the bundle identifier (default com.somas1.sill)
#   SILL_FORK_NAME     the name under the icon (default "Sill Extended")
#   DEVELOPER_DIR      Xcode (default /Applications/Xcode.app, since xcode-select may name the
#                      Command Line Tools)
set -euo pipefail
cd "$(dirname "$0")/.."

install_on=""
while [ $# -gt 0 ]; do
    case "$1" in
        --install) install_on="${2:?--install needs a device name or UDID}"; shift 2 ;;
        *) echo "usage: Scripts/fork-ios.sh [--install DEVICE]" >&2; exit 2 ;;
    esac
done

export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
team="${SILL_FORK_TEAM:-227FKZG73J}"
bundle="${SILL_FORK_BUNDLE:-com.somas1.sill}"
name="${SILL_FORK_NAME:-Sill Extended}"
derived="${SILL_FORK_DERIVED:-.build/fork-ios}"   # the checks point it at a folder of their own

# xcodebuild's own status decides, not the app's folder: after a build that failed, the app of an
# earlier build is still there (Tests/checks/fork-ios).
set +e
xcodebuild -project iOSClient/Sill.xcodeproj -scheme Sill -configuration Debug \
    -destination 'generic/platform=iOS' -derivedDataPath "$derived" -allowProvisioningUpdates \
    DEVELOPMENT_TEAM="$team" PRODUCT_BUNDLE_IDENTIFIER="$bundle" \
    INFOPLIST_KEY_CFBundleDisplayName="$name" ASSETCATALOG_COMPILER_APPICON_NAME=AppIconExtended \
    build | grep -E '^(error|warning: .*(sign|provision)|\*\* )|: error:'
built=${PIPESTATUS[0]}
set -e
[ "$built" -eq 0 ] || { echo "error: the build failed (xcodebuild exit $built); nothing was installed" >&2; exit 1; }

app="$derived/Build/Products/Debug-iphoneos/Sill.app"
[ -d "$app" ] || { echo "error: no app at $app; the build failed" >&2; exit 1; }
plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$app/Info.plist"; }
[ "$(plist CFBundleDisplayName)" = "$name" ] || { echo "error: the app is named '$(plist CFBundleDisplayName)', not '$name'" >&2; exit 1; }
[ "$(plist CFBundleIdentifier)" = "$bundle" ] || { echo "error: the app's identifier is '$(plist CFBundleIdentifier)', not '$bundle'" >&2; exit 1; }
[ "$(plist CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName)" = AppIconExtended ] || { echo "error: the app does not carry the AppIconExtended icon" >&2; exit 1; }
echo "Built $app: \"$name\" ($bundle), $(plist CFBundleShortVersionString) ($(plist CFBundleVersion))"

if [ -n "$install_on" ]; then
    xcrun devicectl device install app --device "$install_on" "$app"
fi
