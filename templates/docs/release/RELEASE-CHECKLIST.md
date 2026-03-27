# Release Checklist

Ikuti checklist ini untuk setiap release ke production.

---

## Pre-Release (Sebelum Build)

### 1. Code & Dependencies
- [ ] Pull latest code dari Lovable: `git pull origin main`
- [ ] Check no uncommitted changes: `git status`
- [ ] Dependencies up to date: `npm install`
- [ ] No security vulnerabilities: `npm audit`

### 2. Version Bump
- [ ] Update `android/app/build.gradle`:
  - [ ] Increment `versionCode` (e.g., 1 → 2)
  - [ ] Update `versionName` (e.g., "1.0.0" → "1.0.1")
- [ ] Update `ios/App/App.xcodeproj` (if iOS release)
- [ ] Update `CHANGELOG.md` dengan changes
- [ ] Commit version bump: `git commit -m "Bump version to X.Y.Z"`

### 3. Build
- [ ] Clean previous build: `cd android && ./gradlew clean`
- [ ] Build release: `npm run release:customer`
- [ ] Verify AAB created: Check `android/app/build/outputs/bundle/release/`
- [ ] Check file size (should be reasonable, not bloated)

---

## Testing (5 Menit QA)

### Critical Path Testing
- [ ] Install APK on physical device
- [ ] App launches without crash
- [ ] Splash screen displays correctly
- [ ] Login works (test account)
- [ ] Main feature works (browse menu, add to cart)
- [ ] Checkout flow works
- [ ] Payment integration works (test mode)
- [ ] No obvious UI bugs
- [ ] No console errors (if using dev tools)

### Device Testing (if time permits)
- [ ] Test on Android 12+
- [ ] Test on different screen sizes
- [ ] Test on low-end device (if available)

---

## Upload to Play Store

### 1. Prepare Release Notes
- [ ] Write release notes (see `release-notes/` folder)
- [ ] Translate if needed (EN, MY, etc.)
- [ ] Keep it concise (3-5 bullet points)

### 2. Upload AAB
- [ ] Login to [Play Console](https://play.google.com/console)
- [ ] Navigate to: Production → Create new release
- [ ] Upload AAB file
- [ ] Verify version code is correct
- [ ] Add release notes
- [ ] Set rollout percentage: **10%** (staged rollout)

### 3. Review & Submit
- [ ] Review all details
- [ ] Check no warnings/errors
- [ ] Click "Review release"
- [ ] Click "Start rollout to Production"

---

## Post-Release Monitoring

### Day 1 (First 24 Hours)
- [ ] Check Firebase Crashlytics for crashes
- [ ] Monitor Play Console for ANRs (App Not Responding)
- [ ] Check user reviews (respond if needed)
- [ ] Verify crash-free rate > 99%
- [ ] If OK → Increase rollout to 50%
- [ ] If NOT OK → Halt rollout & investigate

### Day 2 (24-48 Hours)
- [ ] Check crash reports again
- [ ] Monitor user feedback
- [ ] Verify no major issues
- [ ] If OK → Increase rollout to 100%
- [ ] If NOT OK → Consider rollback

### Day 3+ (Ongoing)
- [ ] Monitor for 1 week
- [ ] Track key metrics (DAU, retention, etc.)
- [ ] Document any issues in CHANGELOG
- [ ] Update VERSION-HISTORY.md

---

## Documentation

### Update These Files:
- [ ] `CHANGELOG.md` - Add release entry
- [ ] `VERSION-HISTORY.md` - Add version row
- [ ] `release-notes/vX.Y.Z.md` - Save release notes
- [ ] Git tag: `git tag vX.Y.Z && git push --tags`

### Backup Important Files:
- [ ] Copy AAB to backup location
- [ ] Save release notes
- [ ] Screenshot Play Console release page
- [ ] Document any issues encountered

---

## Rollback Procedure (If Needed)

If critical bug found:
1. [ ] Play Console → Production → Halt rollout
2. [ ] Click "Rollback" to previous version
3. [ ] Notify team & boss
4. [ ] Document issue in CHANGELOG
5. [ ] Fix bug locally
6. [ ] Prepare hotfix release
7. [ ] Follow this checklist again

---

## iOS Release (Additional Steps)

### Pre-Release
- [ ] Update version in Xcode
- [ ] Generate iOS assets: `npm run generate:ios-assets`
- [ ] Build: `npm run build:ios`
- [ ] Archive in Xcode
- [ ] Upload to App Store Connect

### App Store Connect
- [ ] Create new version
- [ ] Upload build
- [ ] Add release notes
- [ ] Submit for review
- [ ] Wait for approval (1-3 days typically)

### Post-Release
- [ ] Monitor TestFlight feedback
- [ ] Check App Store reviews
- [ ] Verify no crashes in Xcode Organizer

---

## Quick Reference

### Commands
```bash
# Pull latest
git pull origin main

# Build Android
npm run release:customer

# Build iOS
npm run build:ios

# Check version
cat android/app/build.gradle | grep version
```

### Important Links
- [Play Console](https://play.google.com/console)
- [App Store Connect](https://appstoreconnect.apple.com)
- [Firebase Console](https://console.firebase.google.com)

### Emergency Contacts
- Developer: [Nama temanmu]
- Boss: [Nama boss]
- Support: [Email support]

---

## Notes

- Always use staged rollout (10% → 50% → 100%)
- Never skip testing, even if "small change"
- Document everything, future you will thank you
- When in doubt, ask for second opinion
- Better safe than sorry!
