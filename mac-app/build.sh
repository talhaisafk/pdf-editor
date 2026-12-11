#!/bin/zsh
# Builds "PDF Editor.app" next to this script.
set -e
cd "$(dirname "$0")"
APP="PDF Editor.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -o "$APP/Contents/MacOS/PDFEditor" main.swift -framework Cocoa -framework WebKit -target arm64-apple-macos12
cp -R ../docs "$APP/Contents/Resources/web"
rm -f "$APP/Contents/Resources/web/.nojekyll"
sed -i "" "s/Everything stays on your device\./Everything stays on this Mac./" "$APP/Contents/Resources/web/index.html"
cp PDFEditor.icns "$APP/Contents/Resources/PDFEditor.icns"
cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>PDF Editor</string>
<key>CFBundleDisplayName</key><string>PDF Editor</string>
<key>CFBundleIdentifier</key><string>local.pdfeditor</string>
<key>CFBundleExecutable</key><string>PDFEditor</string>
<key>CFBundleIconFile</key><string>PDFEditor</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>CFBundleDocumentTypes</key><array><dict>
  <key>CFBundleTypeName</key><string>PDF document</string>
  <key>CFBundleTypeRole</key><string>Editor</string>
  <key>LSHandlerRank</key><string>Alternate</string>
  <key>LSItemContentTypes</key><array><string>com.adobe.pdf</string></array>
</dict></array>
</dict></plist>
PL
codesign --force --deep -s - "$APP"
echo built
