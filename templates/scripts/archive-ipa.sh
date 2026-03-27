#!/bin/bash

# Archive IPA with version and timestamp
# Usage: ./scripts/archive-ipa.sh [path-to-ipa]

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}📦 Archiving IPA...${NC}"

# Get IPA path from argument or find it
if [ -n "$1" ]; then
    SOURCE_IPA="$1"
else
    # Find most recent IPA in typical Xcode export location
    SOURCE_IPA=$(find ~/Desktop -name "*.ipa" -type f -mtime -1 2>/dev/null | head -1)
    
    if [ -z "$SOURCE_IPA" ]; then
        echo "❌ Error: No IPA file found"
        echo "Usage: ./scripts/archive-ipa.sh [path-to-ipa]"
        echo "Or place IPA on Desktop and run within 24 hours"
        exit 1
    fi
fi

# Check if IPA exists
if [ ! -f "$SOURCE_IPA" ]; then
    echo "❌ Error: IPA not found at $SOURCE_IPA"
    exit 1
fi

# Get version from Info.plist (if ios folder exists)
if [ -f "ios/App/App/Info.plist" ]; then
    VERSION_NAME=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" ios/App/App/Info.plist)
    VERSION_CODE=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" ios/App/App/Info.plist)
else
    # Fallback: ask user
    echo -e "${YELLOW}⚠️  Info.plist not found. Please enter version:${NC}"
    read -p "Version (e.g., 1.1.0): " VERSION_NAME
    read -p "Build number (e.g., 2): " VERSION_CODE
fi

# Get timestamp
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
DATE_ONLY=$(date +%Y%m%d)

# Create releases directory
mkdir -p releases/ios

# Archive with version and timestamp
ARCHIVE_NAME="drecoffee-v${VERSION_NAME}-build${VERSION_CODE}-${TIMESTAMP}.ipa"
ARCHIVE_PATH="releases/ios/${ARCHIVE_NAME}"

cp "$SOURCE_IPA" "$ARCHIVE_PATH"

# Also create a "latest" copy for easy access
LATEST_NAME="drecoffee-v${VERSION_NAME}-build${VERSION_CODE}-latest.ipa"
LATEST_PATH="releases/ios/${LATEST_NAME}"
cp "$SOURCE_IPA" "$LATEST_PATH"

# Get file size
FILE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)

echo ""
echo -e "${GREEN}✅ IPA Archived Successfully!${NC}"
echo ""
echo "📋 Details:"
echo "  Version: ${VERSION_NAME} (build ${VERSION_CODE})"
echo "  Size: ${FILE_SIZE}"
echo "  Timestamp: ${TIMESTAMP}"
echo ""
echo "📁 Files created:"
echo "  1. ${ARCHIVE_PATH}"
echo "  2. ${LATEST_PATH}"
echo ""
echo "📍 Location: releases/ios/"
echo ""
echo "💡 Next steps:"
echo "  1. Upload to App Store Connect: ${LATEST_PATH}"
echo "  2. Keep archived version for rollback: ${ARCHIVE_NAME}"
echo ""
echo "📖 See: docs/ios/ios-release-guide.md"
echo ""
