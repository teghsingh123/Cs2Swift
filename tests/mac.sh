#!/bin/bash
# Runs on a Mac. Compiles every file in tests/out for iOS 16, and runs the ones that have expected output.
cd "$(dirname "$0")"
failed=0
work=$(mktemp -d)
for f in out/*.swift; do
    name=$(basename "$f" .swift)
    if ! xcrun -sdk iphoneos swiftc -typecheck -parse-as-library -swift-version 5 -target arm64-apple-ios16.0 "$f" > "$work/log" 2>&1; then
        echo "FAIL $name: does not compile for iOS"; grep -A4 'error:' "$work/log" | head -700; failed=$((failed + 1)); continue
    fi
    if [ ! -f "expected/$name.txt" ]; then echo "ok   $name (compiled only)"; continue; fi
    mkdir -p "$work/$name"
    cp "$f" "$work/$name/Converted.swift"
    sed -n 's|^// To start it: ||p' "$f" | head -1 > "$work/$name/main.swift"
    if ! swiftc -swift-version 5 "$work/$name/Converted.swift" "$work/$name/main.swift" -o "$work/$name/run" > "$work/log" 2>&1; then
        echo "FAIL $name: does not compile for running on the Mac"; grep -A4 'error:' "$work/log" | head -60; failed=$((failed + 1)); continue
    fi
    typed="input-${name%%-*}.txt"; [ -f "$typed" ] || typed=/dev/null
    "$work/$name/run" < "$typed" > "$work/$name/out.txt" 2> "$work/$name/err.txt"
    code=$?
    if [ $code -ne 0 ]; then echo "FAIL $name: stopped with code $code"; head -5 "$work/$name/err.txt"; fi
    if diff "expected/$name.txt" "$work/$name/out.txt" > "$work/log"; then [ $code -eq 0 ] && echo "ok   $name" || failed=$((failed + 1))
    else echo "FAIL $name: prints something else (< C#, > Swift)"; head -40 "$work/log"; failed=$((failed + 1)); fi
done
if [ $failed -gt 0 ]; then echo "$failed failed"; exit 1; fi
echo "Everything compiles for iOS 16 and prints the same as the C#."
