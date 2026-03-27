#!/bin/bash

# Dre Coffee - Automated Release Script (Level 1)
# Usage: ./scripts/release-auto.sh [version] [type]
# Example: ./scripts/release-auto.sh 1.1.0 minor

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

VERSION=$1
RELEASE_TYPE=$2

# Validate inputs
if [ -z "$VERSION" ]; then
    echo -e "${RED}❌ Error: Version required${NC}"
    echo "Usage: ./scripts/release-auto.sh [version] [type]"
    echo "Example: ./scripts/release-auto.sh 1.1.0 minor"
    exit 1
fi

if [ -z "$RELEASE_TYPE" ]; then
    RELEASE_TYPE="minor"
fi

echo -e "${BLUE}🚀 Starting Automated Release v${VERSION}${NC}"
echo ""

# Step 1: Pull latest
echo -e "${BLUE}📥 Step 1/7: Pulling latest code...${NC}"
git pull origin main
echo -e "${GREEN}✅ Code updated${NC}"
echo ""

# Step 2: Get current version
echo -e "${BLUE}📋 Step 2/7: Checking current version...${NC}"
CURRENT_VERSION_CODE=$(grep "versionCode" android/app/build.gradle | awk '{print $2}')
CURRENT_VERSION_NAME=$(grep "versionName" android/app/build.gradle | awk '{print $2}' | tr -d '"')
NEW_VERSION_CODE=$((CURRENT_VERSION_CODE + 1))

echo "  Current: v${CURRENT_VERSION_NAME} (build ${CURRENT_VERSION_CODE})"
echo "  New:     v${VERSION} (build ${NEW_VERSION_CODE})"
echo ""

# Step 3: Update version
echo -e "${BLUE}🔢 Step 3/7: Updating version...${NC}"

# Backup build.gradle
cp android/app/build.gradle android/app/build.gradle.bak

# Update version
sed -i.tmp "s/versionCode ${CURRENT_VERSION_CODE}/versionCode ${NEW_VERSION_CODE}/" android/app/build.gradle
sed -i.tmp "s/versionName \"${CURRENT_VERSION_NAME}\"/versionName \"${VERSION}\"/" android/app/build.gradle
rm android/app/build.gradle.tmp

echo -e "${GREEN}✅ Version updated${NC}"
echo ""

# Step 4: Generate changelog summary
echo -e "${BLUE}📝 Step 4/7: Generating changelog summary...${NC}"
./scripts/git-changes-summary.sh > /tmp/git-changes.txt
echo -e "${GREEN}✅ Changelog generated${NC}"
echo ""

# Step 5: Build AAB
echo -e "${BLUE}🔨 Step 5/7: Building signed AAB...${NC}"
npm run release:customer

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Build failed!${NC}"
    echo "Restoring backup..."
    mv android/app/build.gradle.bak android/app/build.gradle
    exit 1
fi

rm android/app/build.gradle.bak
echo -e "${GREEN}✅ AAB built successfully${NC}"
echo ""

# Step 6: Git commit & tag
echo -e "${BLUE}📦 Step 6/7: Committing to git...${NC}"

git add android/app/build.gradle
git add releases/

# Create commit message
COMMIT_MSG="Release v${VERSION}

Version: ${VERSION} (build ${NEW_VERSION_CODE})
Type: ${RELEASE_TYPE}

Changes:
$(cat /tmp/git-changes.txt | head -20)

See release-notes/v${VERSION}.md for details"

git commit -m "$COMMIT_MSG"
git tag "v${VERSION}"

echo -e "${GREEN}✅ Committed and tagged${NC}"
echo ""

# Step 7: Summary
echo -e "${BLUE}📊 Step 7/7: Release Summary${NC}"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo -e "${GREEN}✅ Release v${VERSION} Ready!${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Version Details:"
echo "  Version Name: ${VERSION}"
echo "  Version Code: ${NEW_VERSION_CODE}"
echo "  Release Type: ${RELEASE_TYPE}"
echo ""
echo "📁 AAB Location:"
echo "  releases/android/drecoffee-v${VERSION}-build${NEW_VERSION_CODE}-latest.aab"
echo ""
echo "📝 Next Steps:"
echo "  1. ⚠️  REVIEW: Check release-notes/v${VERSION}.md"
echo "  2. 🧪 TEST: Run smoke tests (5 min minimum)"
echo "  3. 📤 PUSH: git push origin main --tags"
echo "  4. 🚀 UPLOAD: Upload AAB to Play Console (10% rollout)"
echo "  5. 👀 MONITOR: Check Firebase Crashlytics"
echo ""
echo -e "${YELLOW}⚠️  IMPORTANT:${NC}"
echo "  - Review generated documentation before upload"
echo "  - Test AAB on physical device"
echo "  - Start with 10% rollout on Play Store"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo -e "${BLUE}📖 Full workflow: docs/release/workflow-complete.md${NC}"
echo ""
