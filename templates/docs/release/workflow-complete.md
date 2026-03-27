# Complete Release Workflow - End to End

Dokumentasi lengkap workflow dari development di Lovable sampai AAB ready untuk Play Store.

---

## 📋 Overview

```
Lovable Development → Git Pull → Extract Changes → Documentation → 
Version Bump → Build → Test → Archive → Upload
```

**Total Time:** ~30-45 menit per release  
**Frequency:** 3x per week (recommended)

---

## 🔄 Complete Workflow

### Phase 1: Get Latest Code (5 menit)

#### 1.1 Pull dari Lovable
```bash
cd ~/bbunch/drecoffeenew
git pull origin main
```

**Output:**
```
Updating a1b2c3d..e4f5g6h
Fast-forward
 src/pages/CustomerHome.tsx | 45 ++++++++++++++++++++++++++++++++++++++++++
 src/hooks/useCoupons.ts    | 23 ++++++++++++++++++++
 2 files changed, 68 insertions(+)
```

#### 1.2 Check What Changed
```bash
# Quick summary
./scripts/git-changes-summary.sh

# Or manual
git log --oneline -10
git diff HEAD~10 --stat
```

---

### Phase 2: Extract Changes dari Lovable (10 menit)

#### 2.1 Open Lovable Chat

Go to Lovable project → Open chat

#### 2.2 Paste Prompt

Open `LOVABLE-CHANGES-PROMPT.md` dan copy prompt ini:

```
Saya perlu dokumentasi lengkap untuk semua perubahan yang dilakukan pada project Dre Coffee dalam 48 jam terakhir (kemarin dan hari ini).

Tolong analisa git history dan codebase, lalu berikan informasi berikut dalam format terstruktur:

## 1. FEATURES BARU
Untuk setiap feature baru yang ditambahkan:
- Nama feature
- Deskripsi singkat (1-2 kalimat)
- File-file yang terlibat
- User-facing impact (apa yang user lihat/rasakan)

## 2. BUG FIXES
Untuk setiap bug yang diperbaiki:
- Bug description (apa masalahnya)
- Root cause (kenapa terjadi)
- Solution (bagaimana diperbaiki)
- File-file yang diubah
- Impact (siapa yang terpengaruh)

## 3. IMPROVEMENTS
Untuk setiap improvement/enhancement:
- Apa yang di-improve
- Sebelum vs Sesudah
- Benefit untuk user
- File-file yang diubah

## 4. TECHNICAL CHANGES
Perubahan yang tidak user-facing tapi penting:
- Dependency updates
- Configuration changes
- Performance optimizations
- Code refactoring

## 5. UI/UX CHANGES
Perubahan visual atau user experience:
- Component yang berubah
- Before vs After description
- Reason untuk perubahan

## 6. BREAKING CHANGES
Perubahan yang bisa affect existing functionality:
- Apa yang berubah
- Migration needed (jika ada)

## 7. KNOWN ISSUES
Issues yang masih ada atau introduced:
- Issue description
- Workaround (jika ada)

## 8. GIT COMMITS
List semua commits dalam 48 jam terakhir:
- Commit hash (short)
- Commit message
- Timestamp

## 9. FILES CHANGED
Summary file changes:
- Total files changed
- Files added/modified/deleted
- Lines added/removed

## 10. TESTING NOTES
Apa yang perlu di-test untuk changes ini:
- Critical paths to test
- Edge cases to check
- Devices to test on

Format output dalam Markdown yang clean dan easy to read.
Prioritaskan user-facing changes di atas.
Gunakan emoji untuk readability (✨ features, 🐛 bugs, 🔧 improvements, etc.)
```

#### 2.3 Save Lovable Output

Lovable akan return detailed changelog. Save ke file:

```bash
# Lovable output → Copy → Paste ke file
nano dre-coffee-changelog-$(date +%Y%m%d).md
# Paste output
# Ctrl+X, Y, Enter
```

**Example Output:** `dre-coffee-changelog-48h.md` (yang kamu punya)

---

### Phase 3: Create Documentation (10 menit)

#### 3.1 Decide Version Number

Based on changes dari Lovable:

| Changes | Version Bump | Example |
|---------|--------------|---------|
| Bug fixes only | Patch | 1.0.0 → 1.0.1 |
| New features | Minor | 1.0.1 → 1.1.0 |
| Breaking changes | Major | 1.9.0 → 2.0.0 |

**For v1.1.0:**
- 8 new features
- 10 bug fixes
- 6 improvements
→ **Minor version bump** (1.0.0 → 1.1.0)

#### 3.2 Update CHANGELOG.md

```bash
# Open CHANGELOG.md
nano CHANGELOG.md
```

Add entry:
```markdown
## [1.1.0] - 2026-03-27

### Added
- Welcome Coupon System
- NoCap Charge Deduplication
- Flat-Rate Discount Type
- [etc...]

### Changed
- Barista POS UI overhaul
- [etc...]

### Fixed
- Staff login infinite loop
- [etc...]
```

**Source:** Extract dari Lovable output

#### 3.3 Create Release Notes

```bash
# Copy template
cp release-notes/TEMPLATE.md release-notes/v1.1.0.md

# Edit
nano release-notes/v1.1.0.md
```

Fill in:
- Version & date
- Features (from Lovable)
- Improvements (from Lovable)
- Bug fixes (from Lovable)
- Play Store description (short version)
- Technical details

**Source:** Lovable output → Summarize untuk user-friendly

#### 3.4 Update VERSION-HISTORY.md

```bash
nano VERSION-HISTORY.md
```

Add row:
```markdown
| 1.1.0 | 2 | 2026-03-27 | 🚧 Pending | Major update |
```

#### 3.5 Create Release Summary

```bash
# Optional tapi helpful
nano RELEASE-v1.1.0-SUMMARY.md
```

Include:
- Quick stats (commits, files changed)
- High risk areas
- Testing checklist
- Rollout plan
- Communication templates

---

### Phase 4: Version Bump (2 menit)

#### 4.1 Update build.gradle

```bash
nano android/app/build.gradle
```

Change:
```gradle
versionCode 2        // +1 from previous (was 1)
versionName "1.1.0"  // New version
```

**Rules:**
- versionCode: ALWAYS +1
- versionName: Semantic (Major.Minor.Patch)

#### 4.2 Verify Changes

```bash
cat android/app/build.gradle | grep version
```

Output:
```
versionCode 2
versionName "1.1.0"
```

---

### Phase 5: Build AAB (5 menit)

#### 5.1 Clean Previous Build

```bash
cd android
./gradlew clean
cd ..
```

#### 5.2 Build Signed AAB

```bash
npm run release:customer
```

**What Happens:**
1. `npm run build:customer` - Build web assets
2. `cap sync android` - Sync to Android
3. `./gradlew bundleRelease` - Build signed AAB
4. `./scripts/archive-aab.sh` - Auto-archive with version

**Output:**
```
✅ AAB Archived Successfully!

📋 Details:
  Version: 1.1.0 (build 2)
  Size: 15.2M
  Timestamp: 20260327-143052

📁 Files created:
  1. releases/android/drecoffee-v1.1.0-build2-20260327-143052.aab
  2. releases/android/drecoffee-v1.1.0-build2-latest.aab
```

#### 5.3 Verify AAB Signed

```bash
jarsigner -verify android/app/build/outputs/bundle/release/app-release.aab
```

Output:
```
jar verified.
```

---

### Phase 6: Testing (5-15 menit)

#### 6.1 Quick Smoke Test (5 min - MINIMUM)

**Critical Paths:**
- [ ] App launches
- [ ] Login works
- [ ] Main feature works
- [ ] Payment works
- [ ] No crashes

**How to Test:**
```bash
# Install APK (not AAB) for testing
cd android
./gradlew assembleRelease
adb install app/build/outputs/apk/release/app-release.apk

# Or use bundletool to test AAB
```

#### 6.2 Comprehensive Test (15 min - RECOMMENDED)

Based on Lovable changes, test:
- All new features
- All bug fixes
- High risk areas (POS UI, Auth, Payment)
- Different devices/OS versions

**Use:** `RELEASE-CHECKLIST.md` testing section

---

### Phase 7: Documentation Finalization (3 menit)

#### 7.1 Commit Changes

```bash
git add .
git commit -m "Release v1.1.0

- Updated version to 1.1.0 (build 2)
- Added release notes and documentation
- Updated CHANGELOG.md

Changes:
- 8 new features
- 10 bug fixes
- 6 improvements

See release-notes/v1.1.0.md for details"
```

#### 7.2 Create Git Tag

```bash
git tag v1.1.0
git push origin main --tags
```

#### 7.3 Backup AAB

```bash
# Optional: Backup to cloud
cp releases/android/drecoffee-v1.1.0-build2-*.aab ~/Google\ Drive/Backups/
```

---

### Phase 8: Upload to Play Store (5 menit)

#### 8.1 Login to Play Console

https://play.google.com/console

#### 8.2 Create New Release

1. Select app: "Dre Coffee"
2. Production → Create new release
3. Upload AAB: `releases/android/drecoffee-v1.1.0-build2-latest.aab`

#### 8.3 Add Release Notes

Copy from `release-notes/v1.1.0.md`:

**English:**
```
🎉 Major Update v1.1.0!

✨ NEW
• Welcome Coupons - Auto-applied for new customers
• Special Price Discounts
• Referral Network
• Reprint Receipts

🔧 IMPROVED
• Touch-Friendly POS
• Smarter Discounts
• Better Receipts

🐛 FIXED
• Staff login issues
• Order numbering
• DuitNow receipt display
• 10+ more fixes

Update now!
```

#### 8.4 Set Rollout Percentage

**IMPORTANT:** Start with 10%!

- Rollout: 10% (staged rollout)
- Countries: All
- Devices: All

#### 8.5 Review & Submit

- Review all details
- Click "Review release"
- Click "Start rollout to Production"

---

### Phase 9: Post-Release Monitoring (Ongoing)

#### 9.1 Day 1 (First 24 hours)

**Monitor:**
- Firebase Crashlytics (crash-free rate)
- Play Console (ANR reports)
- User reviews
- Team feedback

**Check every 2-4 hours**

**Success Criteria:**
- Crash-free rate >99%
- No critical bugs
- No payment issues

**If OK:** Prepare to increase to 50%  
**If NOT OK:** Halt rollout, investigate

#### 9.2 Day 2

**Morning:**
- Review overnight metrics
- Check crash reports
- Read user reviews

**Decision:**
- ✅ Increase to 50%
- ⚠️ Stay at 10%, fix issues
- ❌ Rollback (see ROLLBACK-PROCEDURE.md)

#### 9.3 Day 3

**Morning:**
- Final metrics review
- Confirm stability

**Decision:**
- ✅ Increase to 100%
- ⚠️ Stay at 50%
- ❌ Rollback

#### 9.4 Update Documentation

After 100% rollout:

```bash
# Update VERSION-HISTORY.md
nano VERSION-HISTORY.md
# Change status: 🚧 Pending → ✅ Live

# Update release notes with results
nano release-notes/v1.1.0.md
# Add post-release notes section
```

---

## 📊 Complete Timeline

| Phase | Time | Cumulative |
|-------|------|------------|
| 1. Get Latest Code | 5 min | 5 min |
| 2. Extract Changes | 10 min | 15 min |
| 3. Create Documentation | 10 min | 25 min |
| 4. Version Bump | 2 min | 27 min |
| 5. Build AAB | 5 min | 32 min |
| 6. Testing | 5-15 min | 37-47 min |
| 7. Finalization | 3 min | 40-50 min |
| 8. Upload | 5 min | 45-55 min |
| 9. Monitoring | Ongoing | - |

**Total Active Time:** ~45-55 minutes  
**Monitoring:** 3 days (5-10 min per day)

---

## 🎯 Automation Opportunities

### Currently Automated:
- ✅ AAB archiving (auto-named with version)
- ✅ Keystore signing (auto-configured)
- ✅ Build process (single command)

### Can Be Automated:
- ⚠️ Version bump (manual edit needed)
- ⚠️ CHANGELOG update (manual from Lovable)
- ⚠️ Release notes creation (manual from Lovable)
- ⚠️ Git commit & tag (manual commands)

### Should Stay Manual:
- ❌ Testing (requires human judgment)
- ❌ Play Store upload (requires review)
- ❌ Rollout decisions (requires metrics analysis)

---

## 🔧 Tools & Scripts

### Available Scripts:

```bash
# Prepare release (creates files from template)
./scripts/prepare-release.sh 1.1.0

# Get git changes summary
./scripts/git-changes-summary.sh

# Build & archive AAB
npm run release:customer

# Archive existing AAB manually
./scripts/archive-aab.sh
```

### Key Files:

| File | Purpose |
|------|---------|
| `LOVABLE-CHANGES-PROMPT.md` | Prompt untuk extract changes |
| `CHANGELOG.md` | Version history |
| `VERSION-HISTORY.md` | Quick reference table |
| `release-notes/vX.Y.Z.md` | Detailed release notes |
| `RELEASE-CHECKLIST.md` | Step-by-step checklist |
| `android/key.properties` | Keystore credentials |
| `android/app/build.gradle` | Version configuration |

---

## ✅ Quality Checklist

Before upload, verify:

- [ ] Lovable changes extracted & documented
- [ ] CHANGELOG.md updated
- [ ] VERSION-HISTORY.md updated
- [ ] release-notes/vX.Y.Z.md created
- [ ] Version bumped in build.gradle
- [ ] AAB built successfully
- [ ] AAB signed correctly
- [ ] AAB archived with proper name
- [ ] Testing completed (minimum 5 min)
- [ ] Git committed & tagged
- [ ] Release notes ready for Play Store
- [ ] Rollout plan decided (10% → 50% → 100%)
- [ ] Monitoring tools ready (Crashlytics, Play Console)

---

## 🚨 Common Issues & Solutions

### Issue 1: Lovable Output Too Long
**Solution:** Ask Lovable to summarize in sections, or focus on specific areas

### Issue 2: Version Conflict
**Solution:** Check Play Console for last uploaded versionCode, increment from there

### Issue 3: Build Failed
**Solution:** Check `android/key.properties` exists and keystore path correct

### Issue 4: AAB Not Signed
**Solution:** Verify keystore password in `android/key.properties`

### Issue 5: Testing Takes Too Long
**Solution:** Focus on critical paths only (5 min), full test can be done at 10% rollout

---

## 📈 Metrics to Track

### Per Release:
- Time spent (target: <1 hour)
- Bugs found in testing
- Bugs found in production
- Rollback needed? (target: 0)

### Over Time:
- Release frequency (target: 3x/week)
- Average crash-free rate (target: >99%)
- Time to 100% rollout (target: 3 days)
- User rating trend

---

## 🎓 Tips for Efficiency

1. **Use Templates:** Don't start from scratch, copy TEMPLATE.md
2. **Batch Similar Tasks:** Update all docs at once
3. **Automate What You Can:** Use scripts for repetitive tasks
4. **Test While Building:** Start testing while AAB is building
5. **Prepare Release Notes Early:** Write during development, not at release time
6. **Keep Lovable Prompt Handy:** Bookmark LOVABLE-CHANGES-PROMPT.md
7. **Use Staged Rollout:** Catch issues early at 10%
8. **Document As You Go:** Don't wait until release day

---

## 🔄 Continuous Improvement

After each release, ask:
- What took longest?
- What could be automated?
- What mistakes were made?
- What can be improved?

Update this workflow document accordingly!

---

**Last Updated:** March 27, 2026  
**Next Review:** After 5 releases or 1 month
