#!/bin/bash
# Makes the Swift Student Challenge copy of FretQuest: a ZIP that any judge's Xcode can open and run.
#
#   Scripts/make-submission.sh [output folder]     (default: build/Submission)
#
# The copy differs from the App Store project in four ways:
#   - no iCloud entitlement, and no development team: it is set to "Sign to Run Locally";
#   - the SUBMISSION flag is on, which turns off iCloud sync (judging is offline) and the
#     "Free on the App Store" line on the share card (the app isn't on the store yet);
#   - store notes, plans and build products are left out.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/build/Submission}"
copy="$out/FretQuest"

rm -rf "$copy" "$out/FretQuest.zip"
mkdir -p "$copy"
rsync -a --exclude '.git' --exclude 'build' --exclude 'xcuserdata' --exclude '*.xcworkspace/xcuserdata' \
      --exclude 'AppStore' --exclude 'Scripts' --exclude '*.md' --exclude '.DS_Store' \
      --exclude 'FretQuest.entitlements' "$root/" "$copy/"

project="$copy/FretQuest.xcodeproj/project.pbxproj"
# The app target's entitlements line becomes the SUBMISSION flag; every team line goes; signing runs locally.
sed -i '' \
    -e 's/^\([[:space:]]*\)CODE_SIGN_ENTITLEMENTS = FretQuest.entitlements;/\1SWIFT_ACTIVE_COMPILATION_CONDITIONS = "$(inherited) SUBMISSION";/' \
    -e '/DEVELOPMENT_TEAM = /d' \
    -e 's/^\([[:space:]]*\)CODE_SIGN_STYLE = Automatic;/\1CODE_SIGN_STYLE = Manual;\
\1CODE_SIGN_IDENTITY = "-";/' \
    "$project"

if grep -q "DEVELOPMENT_TEAM\|CODE_SIGN_ENTITLEMENTS\|ubiquity" -r "$copy" --include=*.pbxproj --include=*.entitlements; then
    echo "error: the submission copy still has a team or iCloud setting" >&2
    exit 1
fi

(cd "$out" && ditto -c -k --keepParent FretQuest FretQuest.zip)
echo "Submission copy: $copy"
echo "ZIP for upload:  $out/FretQuest.zip ($(du -h "$out/FretQuest.zip" | cut -f1))"
