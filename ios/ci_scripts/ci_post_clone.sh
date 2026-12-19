#!/bin/sh
set -e

cd "$CI_PRIMARY_REPOSITORY_PATH"

# Create .env from App Store Connect environment variables
cat > .env << EOF
KEY_APPLICATION_ID=$KEY_APPLICATION_ID
KEY_CLIENT_KEY=$KEY_CLIENT_KEY
KEY_PARSE_SERVER_URL=$KEY_PARSE_SERVER_URL
EOF

# Install Flutter
git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$HOME/flutter"
export PATH="$PATH:$HOME/flutter/bin"

# Use Swift Package Manager, not CocoaPods
flutter config --enable-swift-package-manager

# Prepare the iOS project
flutter precache --ios
flutter pub get
flutter build ios --config-only --release --build-number=$CI_BUILD_NUMBER

exit 0