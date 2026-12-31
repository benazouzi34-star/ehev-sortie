#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
SDK_DIR="${ANDROID_HOME:-/usr/lib/android-sdk}"
PLATFORM_DIR="$SDK_DIR/platforms/android-23"
BUILD_TOOLS_DIR="$SDK_DIR/build-tools/debian"
WORK_DIR="$(mktemp -d)"
OUTPUT_APK="$ROOT_DIR/dist/EHEV-Sortie-Android.apk"
KEYSTORE_DIR="$ROOT_DIR/.android"
KEYSTORE_PATH="$KEYSTORE_DIR/debug.keystore"
export PATH="$BUILD_TOOLS_DIR:$PATH"

cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

for tool in aapt zipalign apksigner keytool smali; do
  command -v "$tool" >/dev/null || {
    echo "Missing required Android build tool: $tool" >&2
    exit 1
  }
done

test -f "$PLATFORM_DIR/android.jar" || {
  echo "Missing Android API 23 platform at $PLATFORM_DIR" >&2
  exit 1
}

mkdir -p "$WORK_DIR/assets" "$(dirname "$OUTPUT_APK")"
cp "$ROOT_DIR/index.html" "$WORK_DIR/assets/index.html"
sed -i 's/window\.print();/window.EHEV \&\& window.EHEV.print ? window.EHEV.print() : window.print();/' "$WORK_DIR/assets/index.html"

aapt package \
  -f \
  -M "$ROOT_DIR/android-local/AndroidManifest.xml" \
  -I "$PLATFORM_DIR/android.jar" \
  -A "$WORK_DIR/assets" \
  -F "$WORK_DIR/app-unsigned.apk"

smali assemble \
  "$ROOT_DIR/android-local/smali" \
  -o "$WORK_DIR/classes.dex"
cd "$WORK_DIR"
zip -q -u app-unsigned.apk classes.dex

zipalign -f 4 app-unsigned.apk app-aligned.apk

if [[ ! -f "$KEYSTORE_PATH" ]]; then
  mkdir -p "$KEYSTORE_DIR"
  keytool -genkeypair \
    -keystore "$KEYSTORE_PATH" \
    -storepass android \
    -keypass android \
    -alias androiddebugkey \
    -dname "CN=EHEV Sortie Local Debug,O=EHEV,C=US" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 >/dev/null 2>&1
  chmod 600 "$KEYSTORE_PATH"
fi

apksigner sign \
  --ks "$KEYSTORE_PATH" \
  --ks-key-alias androiddebugkey \
  --ks-pass pass:android \
  --key-pass pass:android \
  --out "$OUTPUT_APK" \
  app-aligned.apk

apksigner verify --verbose "$OUTPUT_APK"
aapt dump badging "$OUTPUT_APK" | head -n 3
echo "APK created: $OUTPUT_APK"
