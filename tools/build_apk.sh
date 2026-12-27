#!/usr/bin/env bash
# Telefona kurulabilir imzalı APK: build/android/CokenDiyar.apk (arm64). Şablonu tools/build.sh indirir.
# İmza herkesçe bilinen deneme anahtarıdır; mağaza sürümü ayrı ve gizli bir anahtar ister.
set -euo pipefail
cd "$(dirname "$0")/.."
SDK="${ANDROID_HOME:?ANDROID_HOME gerekli}"
JAVA="$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")"
VERSION="$(tr -d '[:space:]' < version.txt)"
IFS=. read -r A B C <<<"$VERSION"
CODE=$((A * 10000 + B * 100 + C))
SETTINGS="$HOME/.config/godot/editor_settings-4.7.tres"
mkdir -p "$(dirname "$SETTINGS")" build/android; touch build/.gdignore
[ -f "$SETTINGS" ] || printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n' > "$SETTINGS"
sed -i '/^export\/android\/\(android\|java\)_sdk_path/d' "$SETTINGS"
sed -i "s|^\[resource\]\$|[resource]\nexport/android/android_sdk_path = \"$SDK\"\nexport/android/java_sdk_path = \"$JAVA\"|" "$SETTINGS"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PWD/tools/android/debug.keystore"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
# Sürüm tek kaynaktan: version.txt. Ayar dosyası sonra eski hâline döner.
cp export_presets.cfg build/presets.bak
trap 'mv build/presets.bak export_presets.cfg' EXIT
sed -i "s|^version/code=.*|version/code=$CODE|; s|^version/name=.*|version/name=\"$VERSION\"|" export_presets.cfg
rm -f build/android/CokenDiyar.apk
godot --headless --export-release Android build/android/CokenDiyar.apk 2>&1 | tail -8
SIGNER="$(ls -d "$SDK"/build-tools/*/apksigner | sort -V | tail -1)"
"$SIGNER" verify build/android/CokenDiyar.apk
LIST="$(unzip -l build/android/CokenDiyar.apk)"
grep -q "assets/version.txt" <<<"$LIST" && grep -q "assets/data/id_registry.json" <<<"$LIST"
echo "APK TAMAM: $VERSION ($CODE), $(du -h build/android/CokenDiyar.apk | cut -f1)"
