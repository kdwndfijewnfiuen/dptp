#!/bin/bash
set -e
SDK=$(xcrun --sdk iphoneos --show-sdk-path)
clang -arch arm64 -isysroot "$SDK" -miphoneos-version-min=13.0   -dynamiclib -O2 -framework Foundation   -install_name /Library/MobileSubstrate/DynamicLibraries/nerdsakuraforliapp.dylib   -o nerdsakuraforliapp.dylib LiappBypass.m fishhook.c
echo OK nerdsakuraforliapp.dylib
