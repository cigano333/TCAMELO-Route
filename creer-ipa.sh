#!/bin/bash
# Fabrique TCAMELO-Route.ipa (non signée). Nécessite Xcode 27 ou plus récent.
set -euo pipefail
cd "$(dirname "$0")"
xcodebuild -version
xcodebuild clean archive -project StikDebug.xcodeproj -scheme StikDebug \
  -configuration Release -archivePath build/Route.xcarchive \
  -destination 'generic/platform=iOS' \
  CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
rm -rf build/Payload TCAMELO-Route.ipa
mkdir -p build/Payload
cp -R build/Route.xcarchive/Products/Applications/StikDebug.app build/Payload/
(cd build && zip -qry ../TCAMELO-Route.ipa Payload)
echo "IPA prête : $(pwd)/TCAMELO-Route.ipa"
