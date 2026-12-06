#!/bin/bash
# Scripts/fork-ios.sh against stand-ins for xcodebuild and xcrun: what it builds, refuses and installs.
# Nothing is built, signed or installed; everything it writes is under .build/checks/fork-ios.
#   Tests/checks/fork-ios/run.sh
here="$(cd "$(dirname "$0")" && pwd)"
source "$here/../common.sh"

bin="$out/bin"; derived="$out/derived"; calls="$out/calls"
app="$derived/Build/Products/Debug-iphoneos/Sill.app"
rm -rf "$out"; mkdir -p "$bin"

# The stand-in build: STUB_BUILD=ok writes an app as the overrides ask (STUB_NAME changes its name),
# fail writes nothing and exits 65, as xcodebuild does for a build that failed.
cat > "$bin/xcodebuild" <<'STUB'
#!/bin/bash
echo "xcodebuild" >> "$STUB_CALLS"
[ "$STUB_BUILD" = ok ] || { echo "** BUILD FAILED **"; exit 65; }
app="$STUB_DERIVED/Build/Products/Debug-iphoneos/Sill.app"
mkdir -p "$app"
rm -f "$app/Info.plist"
pb() { /usr/libexec/PlistBuddy -c "$1" "$app/Info.plist" >/dev/null; }
pb "Add :CFBundleDisplayName string ${STUB_NAME:-Sill Extended}"
pb "Add :CFBundleIdentifier string com.somas1.sill"
pb "Add :CFBundleShortVersionString string 0.0"
pb "Add :CFBundleVersion string 1"
pb "Add :CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName string AppIconExtended"
echo "** BUILD SUCCEEDED **"
STUB
cat > "$bin/xcrun" <<'STUB'
#!/bin/bash
echo "xcrun $*" >> "$STUB_CALLS"
[ "${STUB_INSTALL:-ok}" = ok ]
STUB
chmod +x "$bin/xcodebuild" "$bin/xcrun"

failed=0; total=0
# try NAME WANT(ok|fail) BUILDS(0|1) INSTALLS(0|1) -- [ENV=V…] -- ARGS…
try() {
    local label="$1" want="$2" builds="$3" installs="$4"; shift 5
    local env=()
    while [ "$1" != -- ]; do env+=("$1"); shift; done; shift
    : > "$calls"
    local status=0
    env PATH="$bin:$PATH" STUB_CALLS="$calls" STUB_DERIVED="$derived" SILL_FORK_DERIVED="$derived" \
        ${env[@]+"${env[@]}"} Scripts/fork-ios.sh "$@" > "$out/last.log" 2>&1 || status=$?
    local got=ok; [ "$status" -eq 0 ] || got=fail
    local b i
    b="$(grep -c '^xcodebuild' "$calls" || true)"; i="$(grep -c '^xcrun devicectl device install' "$calls" || true)"
    total=$((total + 1))
    if [ "$got" = "$want" ] && [ "$b" = "$builds" ] && [ "$i" = "$installs" ]; then
        echo "  ok    $label"
    else
        echo "  FAIL  $label: exit $status (wanted $want), $b builds (wanted $builds), $i installs (wanted $installs)"
        failed=$((failed + 1))
    fi
}

try "an unknown argument stops before any build"        fail 0 0 -- STUB_BUILD=ok -- --frobnicate
try "--install without a device stops before any build" fail 0 0 -- STUB_BUILD=ok -- --install
rm -rf "$derived"
try "a build that fails, no app: the script fails"      fail 1 0 -- STUB_BUILD=fail -- --install Pad
try "a good build with no --install installs nothing"   ok   1 0 -- STUB_BUILD=ok --
# The app of the good build above is still there: a failed build must not pass it off as its own.
try "a build that fails over an earlier app: fails, installs nothing" fail 1 0 -- STUB_BUILD=fail -- --install Pad
try "an app with another name is refused, not installed" fail 1 0 -- STUB_BUILD=ok STUB_NAME=Sill -- --install Pad
try "a good build with --install installs once"         ok   1 1 -- STUB_BUILD=ok -- --install Pad
grep -q "^xcrun devicectl device install app --device Pad $app\$" "$calls" || { echo "  FAIL  the install names the device and the built app"; failed=$((failed + 1)); }
total=$((total + 1))
try "an install that fails is the script's failure"     fail 1 1 -- STUB_BUILD=ok STUB_INSTALL=no -- --install Pad

echo "$name: $((total - failed)) of $total hold"
[ "$failed" -eq 0 ]
