#!/bin/bash
# Runs on a Mac. Builds the projects in tests/out and puts an .ipa of each in "built".
# With "simulator" it starts them in an iPhone simulator instead, and takes a picture.
cd "$(dirname "$0")/.." || exit 1
built="$PWD/built"; failed=0
mkdir -p "$built"
command -v xcodegen > /dev/null || brew install xcodegen
if [ "$1" = simulator ]; then
    sdk=iphonesimulator; config=Debug
    id=$(xcrun simctl list devices available | grep -m1 iPhone | grep -oE '[0-9A-F-]{36}')
    xcrun simctl bootstatus "$id" -b
else sdk=iphoneos; config=Release; fi
for dir in tests/out/project-*; do
    cd "$dir" || exit 1
    xcodegen generate --quiet
    name=$(basename ./*.xcodeproj .xcodeproj)
    if ! xcodebuild -project "$name.xcodeproj" -target "$name" -configuration $config -sdk $sdk SYMROOT="$PWD/build" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build > build.log 2>&1; then
        echo "FAIL $dir"; grep -A4 'error:' build.log | head -60; failed=$((failed + 1))
    elif [ "$1" = simulator ]; then
        app="build/$config-$sdk/$name.app"
        xcrun simctl install "$id" "$app" && xcrun simctl launch "$id" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Info.plist")" || failed=$((failed + 1))
        sleep 15
        xcrun simctl io "$id" screenshot "$built/$name.png"
    else
        rm -rf Payload; mkdir Payload; cp -R "build/$config-$sdk/$name.app" Payload/
        zip -qry "$built/$name.ipa" Payload && echo "ok   $name.ipa"
    fi
    cd - > /dev/null || exit 1
done
exit $failed
