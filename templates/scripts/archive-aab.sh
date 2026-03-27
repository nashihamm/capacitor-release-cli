#!/bin/bash

# Archive AAB with version and timestamp
# Usage: ./scripts/archive-aab.sh

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}📦 Archiving AAB...${NC}"

# Get version from build.gradle
VERSION_CODE=$(grep "versionCode" android/app/build.gradle | awk '{print $2}')
VERSION_NAME=$(grep "versionName" android/app/build.gradle | awk '{print $2}' | tr -d '"')

# Get timestamp
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
DATE_ONLY=$(date +%Y%m%d)

# Source AAB
SOURCE_AAB="android/app/build/outputs/bundle/release/app-release.aab"

# Check if AAB exists
if [ ! -f "$SOURCE_AAB" ]; then
    echo "❌ Error: AAB not found at $SOURCE_AAB"
    echo "Run 'npm run release:customer' first!"
    exit 1
fi

# Create releases directory
mkdir -p releases/android

# Archive with version and timestamp
ARCHIVE_NAME="drecoffee-v${VERSION_NAME}-build${VERSION_CODE}-${TIMESTAMP}.aab"
ARCHIVE_PATH="releases/android/${ARCHIVE_NAME}"

cp "$SOURCE_AAB" "$ARCHIVE_PATH"

# Also create a "latest" symlink for easy access
LATEST_NAME="drecoffee-v${VERSION_NAME}-build${VERSION_CODE}-latest.aab"
LATEST_PATH="releases/android/${LATEST_NAME}"
cp "$SOURCE_AAB" "$LATEST_PATH"

# Get file size
FILE_SIZE=$(du -h "$ARCHIVE_PATH" | cut -f1)

echo ""
echo -e "${GREEN}✅ AAB Archived Successfully!${NC}"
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
echo "📍 Location: releases/android/"
echo ""
echo "💡 Next steps:"
echo "  1. Upload to Play Console: ${LATEST_PATH}"
echo "  2. Keep archived version for rollback: ${ARCHIVE_NAME}"
echo ""
