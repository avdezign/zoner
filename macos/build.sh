#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
MACOS_DIR="$ROOT_DIR/macos"
BUILD_TMP="/tmp/zoner_build_tmp"
STAGE_APP="$BUILD_TMP/ZONER.app"
APP_BUNDLE="$ROOT_DIR/ZONER.app"

rm -rf "$BUILD_TMP" "$APP_BUNDLE"
mkdir -p "$BUILD_TMP/AppIcon.iconset"
mkdir -p "$STAGE_APP/Contents/MacOS"
mkdir -p "$STAGE_APP/Contents/Resources"

MOD_CACHE="/tmp/zoner_swift_modcache"
mkdir -p "$MOD_CACHE"

echo "[1/5] Generating 1024x1024 ZONER app icon..."
swiftc -O -module-cache-path "$MOD_CACHE" -framework AppKit -framework CoreGraphics "$MACOS_DIR/make_icon.swift" -o "$BUILD_TMP/make_icon"
"$BUILD_TMP/make_icon" "$BUILD_TMP/icon_1024.png"

echo "[2/5] Packaging multi-resolution AppIcon.icns..."
ICONSET="$BUILD_TMP/AppIcon.iconset"
for sz in 16 32 64 128 256 512 1024; do
  sips -z "$sz" "$sz" "$BUILD_TMP/icon_1024.png" --out "$ICONSET/icon_${sz}.png" >/dev/null
done
python3 - "$ICONSET" "$STAGE_APP/Contents/Resources/AppIcon.icns" << 'PYEOF'
import os, struct, sys

iconset_dir, out_icns = sys.argv[1], sys.argv[2]
# Standard Apple PNG-encoded ICNS OSTypes
entries = [
    (b'icp4', 'icon_16.png'),
    (b'icp5', 'icon_32.png'),
    (b'ic11', 'icon_32.png'),   # 16x16@2x
    (b'icp6', 'icon_64.png'),
    (b'ic12', 'icon_64.png'),   # 32x32@2x
    (b'ic07', 'icon_128.png'),
    (b'ic13', 'icon_256.png'),  # 128x128@2x
    (b'ic08', 'icon_256.png'),
    (b'ic14', 'icon_512.png'),  # 256x256@2x
    (b'ic09', 'icon_512.png'),
    (b'ic10', 'icon_1024.png'), # 512x512@2x
]
chunks = []
for ostype, fname in entries:
    with open(os.path.join(iconset_dir, fname), 'rb') as f:
        data = f.read()
    chunks.append(ostype + struct.pack('>I', len(data) + 8) + data)
body = b''.join(chunks)
with open(out_icns, 'wb') as f:
    f.write(b'icns' + struct.pack('>I', len(body) + 8) + body)
print(f"Wrote {out_icns} ({len(body) + 8} bytes)")
PYEOF

echo "[3/5] Compiling native Swift macOS application..."
swiftc -O \
  -module-cache-path "$MOD_CACHE" \
  -framework AppKit \
  -framework WebKit \
  "$MACOS_DIR/ZonerApp.swift" \
  -o "$STAGE_APP/Contents/MacOS/ZONER"

echo "[4/5] Copying ZONER.html & writing Info.plist..."
cp -X "$ROOT_DIR/ZONER.html" "$STAGE_APP/Contents/Resources/ZONER.html"

cat > "$STAGE_APP/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>ZONER</string>
  <key>CFBundleExecutable</key>
  <string>ZONER</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>com.zoner.arcade</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>ZONER</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.arcade-games</string>
  <key>LSMinimumSystemVersion</key>
  <string>12.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSPrincipalClass</key>
  <string>NSApplication</string>
</dict>
</plist>
EOF

echo "[5/5] Stripping extended attributes & ad-hoc code signing ZONER.app..."
xattr -cr "$STAGE_APP"
codesign --force --deep --sign - "$STAGE_APP"
codesign --verify --deep --strict "$STAGE_APP"
cp -R -X "$STAGE_APP" "$APP_BUNDLE"

rm -rf "$BUILD_TMP"
echo "Successfully built: $APP_BUNDLE"
