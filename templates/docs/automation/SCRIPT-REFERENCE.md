# Script Reference Guide

Complete reference untuk semua automation scripts di project.

---

## 📋 Scripts Overview

### Android Release Scripts

#### 1. release-auto.sh ⭐ (RECOMMENDED)
**Path:** `scripts/release-auto.sh`  
**Purpose:** Full automated Android release workflow (Level 1 - 60% automated)  
**Usage:**
```bash
./scripts/release-auto.sh [version] [type]
./scripts/release-auto.sh 1.1.0 minor
```

**What it does:**
1. ✅ Pull latest code from git
2. ✅ Read current version from build.gradle
3. ✅ Update version (versionCode +1, versionName)
4. ✅ Generate changelog summary
5. ✅ Build signed AAB
6. ✅ Archive AAB with timestamp
7. ✅ Commit & tag to git
8. ✅ Show release summary

**Dependencies:**
- git-changes-summary.sh (for changelog)
- npm run release:customer (which calls archive-aab.sh)

**When to use:** 
- ✅ Regular releases (recommended)
- ✅ When you want automation
- ❌ First-time setup (use manual)

---

#### 2. archive-aab.sh
**Path:** `scripts/archive-aab.sh`  
**Purpose:** Archive AAB files with version and timestamp  
**Usage:**
```bash
./scripts/archive-aab.sh
```

**What it does:**
1. Read version from build.gradle
2. Create releases/android/ directory
3. Copy AAB with timestamp: `drecoffee-v1.1.0-build2-20260327-202635.aab`
4. Create "latest" copy: `drecoffee-v1.1.0-build2-latest.aab`
5. Show file details

**Called by:**
- npm run release:customer
- npm run release:kitchen
- npm run release:queue
- release-auto.sh (indirectly)

**When to use:**
- ✅ Automatically called by npm scripts
- ✅ Manual archiving after build
- ❌ Don't call directly (use npm scripts)

---

#### 3. prepare-release.sh
**Path:** `scripts/prepare-release.sh`  
**Purpose:** Manual release preparation (creates templates only)  
**Usage:**
```bash
./scripts/prepare-release.sh [version]
./scripts/prepare-release.sh 1.1.0
```

**What it does:**
1. Check git status
2. Pull latest code
3. Show recent commits
4. Create release notes from template
5. Show manual release checklist

**When to use:**
- ✅ First-time release setup
- ✅ When you want manual control
- ✅ Just to create release notes template
- ❌ Regular releases (use release-auto.sh)

**Note:** This is complementary to release-auto.sh, not a replacement.

---

### iOS Scripts

#### 7. release-ios-auto.sh ⭐ (RECOMMENDED)
**Path:** `scripts/release-ios-auto.sh`  
**Purpose:** Automated iOS release preparation (Level 1 - 50% automated)  
**Usage:**
```bash
./scripts/release-ios-auto.sh [version] [build]
./scripts/release-ios-auto.sh 1.1.0 2
```

**What it does:**
1. Pull latest code
2. Check/initialize iOS project
3. Update version in Info.plist
4. Generate iOS assets (icons & splash)
5. Build and sync to iOS
6. Generate changelog summary
7. Prepare for Xcode archive

**When to use:**
- ✅ Every iOS release
- ✅ Before opening Xcode
- ❌ Can't fully automate (Xcode required for archive)

**Note:** After running this, you must manually archive in Xcode.

---

#### 8. archive-ipa.sh
**Path:** `scripts/archive-ipa.sh`  
**Purpose:** Archive IPA files with version and timestamp  
**Usage:**
```bash
# Auto-detect IPA on Desktop
./scripts/archive-ipa.sh

# Or specify path
./scripts/archive-ipa.sh ~/Desktop/YourApp.ipa
```

**What it does:**
1. Read version from Info.plist (or ask user)
2. Create releases/ios/ directory
3. Copy IPA with timestamp: `drecoffee-v1.1.0-build2-20260327-203045.ipa`
4. Create "latest" copy: `drecoffee-v1.1.0-build2-latest.ipa`
5. Show file details

**When to use:**
- ✅ After exporting IPA from Xcode
- ✅ Before uploading to App Store Connect
- ✅ For backup and rollback

---

### Utility Scripts

#### 4. git-changes-summary.sh
**Path:** `scripts/git-changes-summary.sh`  
**Purpose:** Generate git changes summary for documentation  
**Usage:**
```bash
./scripts/git-changes-summary.sh [days]
./scripts/git-changes-summary.sh 7  # Last 7 days
```

**What it does:**
1. Show commits (last N days, default 2)
2. Show files changed
3. Show statistics (insertions, deletions)
4. Show contributors
5. Show most changed files

**Called by:**
- release-auto.sh (for changelog)
- Manual use for documentation

**When to use:**
- ✅ Generate changelog content
- ✅ Review recent changes
- ✅ Fill release notes
- ✅ Team reports

---

### iOS Scripts

#### 5. generate-ios-icons.js
**Path:** `scripts/generate-ios-icons.js`  
**Purpose:** Generate all iOS app icon sizes from source  
**Usage:**
```bash
npm run generate:ios-icons
# or
node scripts/generate-ios-icons.js
```

**What it does:**
1. Read source icon from public/icons/icon.png
2. Generate all required iOS icon sizes
3. Create AppIcon.appiconset with Contents.json
4. Save to ios/App/App/Assets.xcassets/

**When to use:**
- ✅ After updating app icon
- ✅ Before iOS build
- ✅ First-time iOS setup

---

#### 6. generate-ios-splash.js
**Path:** `scripts/generate-ios-splash.js`  
**Purpose:** Generate iOS splash screen images  
**Usage:**
```bash
npm run generate:ios-splash
# or
node scripts/generate-ios-splash.js
```

**What it does:**
1. Read source splash from public/icons/splash.png
2. Generate splash screens for different devices
3. Save to ios/App/App/Assets.xcassets/

**When to use:**
- ✅ After updating splash screen
- ✅ Before iOS build
- ✅ First-time iOS setup

---

## 🔄 Workflow Comparison

### Android Automated Workflow (Recommended)
```bash
# One command does everything
./scripts/release-auto.sh 1.1.0 minor

# Then just:
# 1. Test AAB (5 min)
# 2. Push: git push origin main --tags
# 3. Upload to Play Console
```

**Time:** ~5 minutes (mostly build time)  
**Automation:** 60%  
**Best for:** Regular releases, experienced users

---

### iOS Automated Workflow (Recommended)
```bash
# Step 1: Automated preparation
./scripts/release-ios-auto.sh 1.1.0 2

# Step 2: Manual archive in Xcode
npx cap open ios
# Product → Archive (5-10 min)
# Distribute to App Store Connect

# Step 3: Archive IPA locally
./scripts/archive-ipa.sh ~/Desktop/YourApp.ipa

# Step 4: Push to git
git push origin main --tags
```

**Time:** ~20-30 minutes total  
**Automation:** 50%  
**Best for:** Regular releases, requires Xcode

---

### Android Manual Workflow
```bash
# One command does everything
./scripts/release-auto.sh 1.1.0 minor

# Then just:
# 1. Test AAB (5 min)
# 2. Push: git push origin main --tags
# 3. Upload to Play Console
```

**Time:** ~5 minutes (mostly build time)  
**Automation:** 60%  
**Best for:** Regular releases, experienced users

---

### Manual Workflow
```bash
# 1. Prepare templates
./scripts/prepare-release.sh 1.1.0

# 2. Update version manually
# Edit android/app/build.gradle

# 3. Update docs manually
# Edit CHANGELOG.md, release-notes/v1.1.0.md

# 4. Build
npm run release:customer

# 5. Commit & tag
git add .
git commit -m "Release v1.1.0"
git tag v1.1.0
git push origin main --tags

# 6. Upload to Play Console
```

**Time:** ~15-20 minutes  
**Automation:** 30%  
**Best for:** First-time, learning, special cases

---

### iOS Manual Workflow
```bash
# 1. Update version manually in Xcode
# 2. Generate assets
npm run generate:ios-assets

# 3. Build and sync
npm run build
npx cap sync ios

# 4. Open Xcode and archive
npx cap open ios

# 5. Distribute to App Store Connect
# 6. Archive IPA
./scripts/archive-ipa.sh ~/Desktop/YourApp.ipa

# 7. Commit & push
git add .
git commit -m "iOS Release v1.1.0"
git tag ios-v1.1.0
git push origin main --tags
```

**Time:** ~30-40 minutes  
**Automation:** 20%  
**Best for:** First-time, learning, special cases

---

## 📊 Script Dependencies

```
release-auto.sh (MAIN)
├── git pull
├── git-changes-summary.sh
├── npm run release:customer
│   ├── npm run build:customer
│   ├── cd android && ./gradlew bundleRelease
│   └── archive-aab.sh
├── git commit
└── git tag

prepare-release.sh (STANDALONE)
├── git pull
└── cp release-notes/TEMPLATE.md

generate-ios-icons.js (STANDALONE)
└── Reads: public/icons/icon.png

generate-ios-splash.js (STANDALONE)
└── Reads: public/icons/splash.png
```

---

## ⚠️ Important Notes

### Script Execution Order
1. ✅ CORRECT: `./scripts/release-auto.sh 1.1.0 minor`
2. ❌ WRONG: Run archive-aab.sh directly (use npm scripts)
3. ❌ WRONG: Mix automated and manual workflows

### Version Management
- versionCode: Auto-incremented by release-auto.sh
- versionName: Provided as argument
- Format: MAJOR.MINOR.PATCH (e.g., 1.1.0)

### Git Operations
- release-auto.sh commits and tags automatically
- Always review changes before pushing
- Use `git push origin main --tags` to push

### AAB Archiving
- Automatic via npm scripts
- Creates timestamped copy for history
- Creates "latest" copy for easy access
- Location: releases/android/

---

## 🐛 Troubleshooting

### Script Permission Denied
```bash
chmod +x scripts/*.sh
```

### Git Changes Summary Shows Nothing
```bash
# Increase days
./scripts/git-changes-summary.sh 7
```

### AAB Not Found
```bash
# Build first
npm run release:customer
```

### iOS Scripts Fail
```bash
# Check source files exist
ls -la public/icons/icon.png
ls -la public/icons/splash.png
```

---

## 📖 Related Documentation

- [Automation Analysis](AUTOMATION-ANALYSIS.md) - Current automation level
- [Automation Roadmap](roadmap.md) - Future automation plans
- [Release Checklist](../release/RELEASE-CHECKLIST.md) - Step-by-step guide
- [Workflow Complete](../release/workflow-complete.md) - Full workflow

---

## 🎯 Quick Reference

| Task | Command | Time |
|------|---------|------|
| **Android** | | |
| Automated Release | `./scripts/release-auto.sh 1.1.0 minor` | 5 min |
| Manual Prep | `./scripts/prepare-release.sh 1.1.0` | 1 min |
| Archive AAB | `npm run release:customer` | 3 min |
| **iOS** | | |
| Automated Prep | `./scripts/release-ios-auto.sh 1.1.0 2` | 3 min |
| Archive (Xcode) | `npx cap open ios` → Archive | 10 min |
| Archive IPA | `./scripts/archive-ipa.sh ~/Desktop/App.ipa` | 10 sec |
| iOS Icons | `npm run generate:ios-icons` | 30 sec |
| iOS Splash | `npm run generate:ios-splash` | 30 sec |
| **Utilities** | | |
| Git Summary | `./scripts/git-changes-summary.sh 7` | 10 sec |

---

## ✅ Best Practices

1. **Use release-auto.sh for regular releases**
   - Faster, consistent, less error-prone

2. **Review before pushing**
   - Check git log before `git push --tags`

3. **Test AAB before upload**
   - Always do 5-min smoke test

4. **Keep scripts updated**
   - Update when workflow changes

5. **Document custom changes**
   - Add comments if you modify scripts

---

**Last Updated:** March 27, 2026  
**Script Version:** Level 1 (60% automated)  
**Next Level:** See [roadmap.md](roadmap.md)
