#!/bin/bash
# Run on a Mac with Xcode 15+ and `brew install xcodegen`
set -e
xcodegen generate
xcodebuild archive -project TinyTwenty.xcodeproj -scheme TinyTwenty \
  -destination 'generic/platform=iOS' -archivePath build/Tiny.xcarchive -allowProvisioningUpdates
cat > build/ExportOptions.plist <<P
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict>
<key>method</key><string>development</string></dict></plist>
P
xcodebuild -exportArchive -archivePath build/Tiny.xcarchive \
  -exportOptionsPlist build/ExportOptions.plist -exportPath build/ipa -allowProvisioningUpdates
echo "IPA: build/ipa/TinyTwenty.ipa"
