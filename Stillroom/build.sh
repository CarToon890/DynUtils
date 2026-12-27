#!/bin/bash
# Usage: build.sh [--install]
#   --install  also copy the signed app to ~/Applications
# CODESIGN_IDENTITY picks the signing certificate. See README.
set -euo pipefail

case "${1:-}" in
    ""|--install) ;;
    *) echo "usage: $0 [--install]" >&2; exit 2 ;;
esac

cd "$(dirname "$0")"
app="$PWD/build/DynUtils.app"

# Sign outside the checkout: in folders that iCloud or another file provider manages, such as
# Desktop, macOS keeps adding Finder metadata to the bundle and codesign refuses it.
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
staged="$stage/DynUtils.app"
mkdir -p "$staged/Contents/MacOS" "$staged/Contents/Resources" build
cp -X Info.plist "$staged/Contents/"
cp -X Resources/*.png "$staged/Contents/Resources/"
cp -RX Resources/th.lproj "$staged/Contents/Resources/"
arch="$(uname -m)"
xcrun swiftc -module-cache-path "$PWD/build/ModuleCache" -swift-version 6 -target "$arch-apple-macosx14.0" -O \
    Sources/*.swift -o "$staged/Contents/MacOS/DynUtils"
xattr -cr "$staged"

# An ad-hoc signature changes whenever the code does, so macOS forgets the app's Accessibility grant.
# A certificate that stays the same keeps it.
identity="${CODESIGN_IDENTITY:-}"
if [[ -z "$identity" ]]; then
    if security find-identity -p codesigning | grep -q '"DynUtils Dev"'; then
        identity="DynUtils Dev"
    else
        identity="-"
    fi
fi
codesign --force --sign "$identity" "$staged" >&2
codesign --verify --strict "$staged"

publish() {
    rm -rf "$1"
    ditto --norsrc --noextattr --noqtn "$staged" "$1"
}
publish "$app"
if [[ "${1:-}" == --install ]]; then
    mkdir -p "$HOME/Applications"
    app="$HOME/Applications/DynUtils.app"
    publish "$app"
    codesign --verify --strict "$app"
fi
printf '%s\n' "$app"
