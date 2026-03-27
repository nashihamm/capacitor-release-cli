#!/bin/bash

# Dre Coffee - iOS Automated Release Script
# Usage: ./scripts/release-ios-auto.sh [version] [build]
# Example: ./scripts/release-ios-auto.sh 1.1.0 2

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

VERSION=$1
BUILD_NUMBER=$2

# Validate inputs
if [ -z "$VERSION" ]; then
    echo -e "${RED}❌ Error: Version required${NC}"
    echo "Usage: ./scripts/release-ios-auto.sh [version] [build]"
    echo "Example: ./scripts/release-ios-auto.sh 1.1.0 2"
    exit 1
fi

if [ -z "$BUILD_NUMBER" ]; then
    echo -e "${RED}❌ Error: Build number required${NC}"
    echo "Usage: ./scripts/release-ios-auto.sh [version] [build]"
    echo "Example: ./scripts/release-ios-auto.sh 1.1.0 2"
    exit 1
fi

echo -e "${BLUE}🚀 Starting iOS Automated Release v${VERSION} (${BUILD_NUMBER})${NC}"
echo ""

# Step 1: Pull latest
echo -e "${BLUE}📥 Step 1/8: Pulling latest code...${NC}"
git pull origin main
echo -e "${GREEN}✅ Code updated${NC}"
echo ""

# Step 2: Check if iOS project exists
echo -e "${BLUE}📋 Step 2/8: Checking iOS project...${NC}"
if [ ! -d "ios" ]; then
    echo -e "${YELLOW}⚠️  iOS project not initialized${NC}"
    echo "Initializing iOS project..."
    npm run build
    npx cap add ios
    echo -e "${GREEN}✅ iOS project created${NC}"
else
    echo -e "${GREEN}✅ iOS project exists${NC}"
fi
echo ""

# Step 3: Get current version
echo -e "${BLUE}📋 Step 3/8: Checking current version...${NC}"
if [ -f "ios/App/App/Info.plist" ]; then
    CURRENT_VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" ios/App/App/Info.plist)
    CURRENT_BUILD=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" ios/App/App/Info.plist)
    echo "  Current: v${CURRENT_VERSION} (build ${CURRENT_BUILD})"
    echo "  New:     v${VERSION} (build ${BUILD_NUMBER})"
else
    echo "  New:     v${VERSION} (build ${BUILD_NUMBER})"
fi
echo ""

# Step 4: Update version in Info.plist
echo -e "${BLUE}🔢 Step 4/8: Updating version...${NC}"
if [ -f "ios/App/App/Info.plist" ]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" ios/App/App/Info.plist
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${BUILD_NUMBER}" ios/App/App/Info.plist
    echo -e "${GREEN}✅ Version updated in Info.plist${NC}"
else
    echo -e "${YELLOW}⚠️  Info.plist not found, will update in Xcode${NC}"
fi
echo ""

# Step 5: Generate iOS assets
echo -e "${BLUE}🎨 Step 5/8: Generating iOS assets...${NC}"
npm run generate:ios-assets
echo -e "${GREEN}✅ Icons and splash screens generated${NC}"
echo ""

# Step 6: Build and sync
echo -e "${BLUE}🔨 Step 6/8: Building and syncing to iOS...${NC}"
npm run build
npx cap sync ios
echo -e "${GREEN}✅ Build synced to iOS${NC}"
echo ""

# Step 7: Generate changelog summary
echo -e "${BLUE}📝 Step 7/8: Generating changelog summary...${NC}"
./scripts/git-changes-summary.sh > /tmp/git-changes-ios.txt
echo -e "${GREEN}✅ Changelog generated${NC}"
echo ""

# Step 8: Summary
echo -e "${BLUE}📊 Step 8/8: Release Summary${NC}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ iOS Project Ready for Archive!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Version Details:"
echo "  Version: ${VERSION}"
echo "  Build: ${BUILD_NUMBER}"
echo ""
echo "📝 Next Steps (Manual in Xcode):"
echo ""
echo "  1. 🔓 OPEN XCODE:"
echo "     npx cap open ios"
echo ""
echo "  2. ✅ VERIFY VERSION:"
echo "     - Select 'App' target"
echo "     - General tab → Version: ${VERSION}, Build: ${BUILD_NUMBER}"
echo ""
echo "  3. 🔐 SIGNING:"
echo "     - Signing & Capabilities tab"
echo "     - Select your Team"
echo "     - Verify Bundle Identifier: com.drecoffee"
echo ""
echo "  4. 📦 ARCHIVE:"
echo "     - Select 'Any iOS Device (arm64)' as destination"
echo "     - Product → Archive (⌘+B to build first)"
echo "     - Wait for archive to complete (~5-10 min)"
echo ""
echo "  5. 📤 DISTRIBUTE:"
echo "     - Window → Organizer"
echo "     - Select your archive"
echo "     - Click 'Distribute App'"
echo "     - Choose 'App Store Connect'"
echo "     - Upload"
echo ""
echo "  6. 💾 ARCHIVE IPA:"
echo "     - After export, run:"
echo "     ./scripts/archive-ipa.sh ~/Desktop/YourApp.ipa"
echo ""
echo "  7. 📤 PUSH TO GIT:"
echo "     git add ios/App/App/Info.plist"
echo "     git commit -m \"iOS Release v${VERSION} (${BUILD_NUMBER})\""
echo "     git tag \"ios-v${VERSION}\""
echo "     git push origin main --tags"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT:${NC}"
echo "  - Archive must be done in Xcode (no CLI automation)"
echo "  - Ensure proper code signing before archive"
echo "  - Test on physical device before upload"
echo "  - Start with TestFlight before production"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${BLUE}📖 Full guide: docs/ios/ios-release-guide.md${NC}"
echo -e "${BLUE}📖 Archive checklist: docs/ios/IOS-ARCHIVE-CHECKLIST.md${NC}"
echo ""
