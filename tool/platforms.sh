#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ -e android ] || [ -e ios ]; then
  echo 'A native runner already exists. Existing files were left intact.' >&2
  exit 1
fi
workspace=$(mktemp -d)
trap 'rm -rf "$workspace"' EXIT
flutter create --platforms=android,ios --no-pub --org dev.demetrius --project-name survey_mobile "$workspace/project"
cp -R "$workspace/project/android" "$workspace/project/ios" .
manifest=android/app/src/main/AndroidManifest.xml
awk '{ print } /<manifest / {print "    <uses-permission android:name=\"android.permission.INTERNET\" />"}' "$manifest" > "$workspace/manifest"
mv "$workspace/manifest" "$manifest"
flutter pub get
