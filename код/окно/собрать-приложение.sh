#!/bin/zsh
# Собирает «Синт.app» в ~/Applications.
# Запуск из корня проекта:
#     zsh код/окно/собрать-приложение.sh

set -e
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
DEST="${1:-$HOME/Applications}"
APP="$DEST/Синт.app"

if ! command -v запустить >/dev/null 2>&1; then
    echo "Не найден компилятор Сферы: запустить"
    exit 1
fi

echo "1/3  Собираю окно Синта…"
запустить "код/окно/приложение.код" --только-собрать
запустить "код/окно/иконка.код" --линковать z

echo "2/3  Собираю значок…"
ICONSET="$ROOT/черновики/Синт.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for SIZE in 16 32 64 128 256 512; do
    sips -z $SIZE $SIZE "$ROOT/черновики/зерно.png" --out "$ICONSET/icon_${SIZE}x${SIZE}.png" >/dev/null
    DOUBLE=$((SIZE * 2))
    sips -z $DOUBLE $DOUBLE "$ROOT/черновики/зерно.png" --out "$ICONSET/icon_${SIZE}x${SIZE}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$ROOT/черновики/Синт.icns"

echo "3/3  Кладу приложение в $DEST…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$ROOT/черновики/Синт.icns" "$APP/Contents/Resources/Синт.icns"
cat > "$APP/Contents/MacOS/Синт" <<EOF
#!/bin/zsh
cd "$ROOT" || exit 1
export PATH="\$HOME/Sfera/.sfera/bin:/usr/local/bin:/opt/homebrew/bin:\$PATH"
if [ ! -x "./приложение" ]; then
    запустить "код/окно/приложение.код" --только-собрать
fi
exec "./приложение"
EOF
chmod +x "$APP/Contents/MacOS/Синт"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Синт</string>
  <key>CFBundleDisplayName</key><string>Синт</string>
  <key>CFBundleIdentifier</key><string>ru.sfera.sint</string>
  <key>CFBundleExecutable</key><string>Синт</string>
  <key>CFBundleIconFile</key><string>Синт</string>
  <key>CFBundleVersion</key><string>0.1</string>
  <key>CFBundleShortVersionString</key><string>0.1</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleDevelopmentRegion</key><string>ru</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.productivity</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
xattr -cr "$APP" 2>/dev/null || true
touch "$APP"
echo "Готово: $APP"
