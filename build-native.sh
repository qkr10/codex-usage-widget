#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"
if [[ ! "${DEVELOPMENT_TEAM:-}" =~ '^[A-Z0-9]{10}$' ]]; then
  print -u2 '본인의 Apple Team ID를 지정하세요: DEVELOPMENT_TEAM=YOUR_TEAM_ID ./build-native.sh'
  exit 1
fi
mkdir -p build
# Xcode build caches may record environment variables. Pass only build essentials.
env -i HOME="$HOME" PATH="/usr/bin:/bin:/usr/sbin:/sbin" \
  TMPDIR="${TMPDIR:-/tmp}" DEVELOPER_DIR="$(xcode-select -p)" \
  xcodebuild -quiet -project NativeWidget/CodexUsage.xcodeproj \
  -scheme 'Codex Usage Native' -configuration Debug \
  -derivedDataPath build/Native CODE_SIGN_STYLE=Automatic \
  DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" -allowProvisioningUpdates build > build/native-build.log 2>&1
print "빌드 완료: $PWD/build/Native/Build/Products/Debug/Codex Usage Native.app"
