#!/bin/zsh
# Experimental direct-download build: no Apple account or Developer ID required.
set -euo pipefail
cd "${0:A:h}"
mkdir -p build/direct share
readonly output="$PWD/build/direct/Build/Products/Release/Codex Usage Native.app"
env -i HOME="$HOME" PATH="/usr/bin:/bin:/usr/sbin:/sbin" \
  TMPDIR="${TMPDIR:-/tmp}" DEVELOPER_DIR="$(xcode-select -p)" \
  xcodebuild -quiet -project NativeWidget/CodexUsage.xcodeproj \
  -scheme 'Codex Usage Native' -configuration Release \
  -derivedDataPath build/direct CODE_SIGNING_ALLOWED=NO CODE_SIGN_ENTITLEMENTS= \
  DEVELOPMENT_TEAM= 'ARCHS=arm64 x86_64' ONLY_ACTIVE_ARCH=NO \
  SWIFT_ACTIVE_COMPILATION_CONDITIONS=DIRECT_DOWNLOAD \
  DEBUG_INFORMATION_FORMAT=dwarf-with-dsym build > build/direct-build.log 2>&1
readonly widget="$output/Contents/PlugIns/CodexUsageWidget.appex"
for bundle in "$output" "$widget"; do
  /usr/bin/plutil -replace UsageStorageMode -string widgetContainer "$bundle/Contents/Info.plist"
  /usr/bin/plutil -replace UsageWidgetIdentifier -string local.codexusage.widget "$bundle/Contents/Info.plist"
done
cat > build/direct-widget.entitlements <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.app-sandbox</key><true/></dict></plist>
PLIST
# Strip debug information before signing. Sign nested code before the containing app.
/usr/bin/strip -S "$widget/Contents/MacOS/CodexUsageWidget"
/usr/bin/strip -S "$output/Contents/MacOS/Codex Usage Native"
/usr/bin/codesign --force --sign - --entitlements build/direct-widget.entitlements "$widget"
/usr/bin/codesign --force --sign - "$output"
/usr/bin/ditto -c -k --keepParent --norsrc --noextattr "$output" share/Codex-Usage-Widget-experimental-universal.zip
print '시험용 설치 파일: share/Codex-Usage-Widget-experimental-universal.zip'
print '공증되지 않은 시험본입니다. 다른 Mac의 위젯 등록 및 데이터 접근 동작은 별도 확인이 필요합니다.'
