# Versioning Guide - Dre Coffee

Panduan lengkap untuk version numbering di Android & iOS.

---

## 📱 Android Versioning

### Two Version Numbers

Android menggunakan 2 jenis version di `android/app/build.gradle`:

```gradle
defaultConfig {
    versionCode 2        // Internal (integer)
    versionName "1.1.0"  // User-facing (string)
}
```

### 1. versionCode (Internal)

**Purpose:** Play Store pakai ini untuk tahu mana version yang lebih baru

**Rules:**
- ✅ Must be integer (1, 2, 3, 4...)
- ✅ Must always increment (never decrease)
- ✅ Must be unique per release
- ❌ User tidak lihat ini
- ❌ Tidak bisa skip (e.g., 1 → 3)

**Example:**
```
v1.0.0 → versionCode 1
v1.0.1 → versionCode 2
v1.1.0 → versionCode 3
v1.1.1 → versionCode 4
v2.0.0 → versionCode 5
```

### 2. versionName (User-Facing)

**Purpose:** Yang user lihat di Play Store & app settings

**Format:** Semantic Versioning (Major.Minor.Patch)
```
Major.Minor.Patch
  │     │     │
  │     │     └─ Bug fixes only
  │     └─────── New features (backward compatible)
  └───────────── Breaking changes
```

**Examples:**
```
1.0.0 → Initial release
1.0.1 → Bug fixes
1.1.0 → New features
1.2.0 → More features
2.0.0 → Major changes (breaking)
```

---

## 🎯 Versioning Strategy

### When to Bump What

| Change Type | versionCode | versionName | Example |
|-------------|-------------|-------------|---------|
| Bug fixes only | +1 | X.Y.Z+1 | 1.0.0 → 1.0.1 |
| New features | +1 | X.Y+1.0 | 1.0.1 → 1.1.0 |
| Major changes | +1 | X+1.0.0 | 1.9.0 → 2.0.0 |
| Hotfix | +1 | X.Y.Z+1 | 1.1.0 → 1.1.1 |

**Key Rule:** versionCode ALWAYS +1, regardless of change type!

---

## 📋 Version History - Dre Coffee

| versionCode | versionName | Release Date | Type | Notes |
|-------------|-------------|--------------|------|-------|
| 1 | 1.0.0 | 2026-03-27 | Initial | First release |
| 2 | 1.1.0 | 2026-03-27 | Feature | POS overhaul, coupons, bug fixes |
| 3 | 1.1.1 | TBD | Patch | (Future hotfix if needed) |
| 4 | 1.2.0 | TBD | Feature | (Future feature release) |
| 5 | 2.0.0 | TBD | Major | (Future major release) |

---

## 🔢 Semantic Versioning Explained

### Format: MAJOR.MINOR.PATCH

**MAJOR (1.x.x → 2.x.x)**
- Breaking changes
- Major redesign
- API changes that break compatibility
- Example: Complete app rewrite

**MINOR (x.1.x → x.2.x)**
- New features
- Improvements
- Backward compatible changes
- Example: Add loyalty program

**PATCH (x.x.1 → x.x.2)**
- Bug fixes only
- Security patches
- Performance improvements
- No new features
- Example: Fix crash on Android 12

---

## 📝 How to Update Version

### Step 1: Decide Version Number

Based on changes:
- Bug fixes only? → Patch (1.1.0 → 1.1.1)
- New features? → Minor (1.1.0 → 1.2.0)
- Breaking changes? → Major (1.9.0 → 2.0.0)

### Step 2: Update build.gradle

Edit `android/app/build.gradle`:

```gradle
defaultConfig {
    versionCode 3        // +1 from previous (was 2)
    versionName "1.1.1"  // New version name
}
```

### Step 3: Update Documentation

Update these files:
- `CHANGELOG.md` - Add entry for new version
- `VERSION-HISTORY.md` - Add row
- `release-notes/vX.Y.Z.md` - Create new file

### Step 4: Commit & Tag

```bash
git add android/app/build.gradle
git commit -m "Bump version to 1.1.1"
git tag v1.1.1
git push origin main --tags
```

### Step 5: Build

```bash
npm run release:customer
```

AAB will be created with new version!

---

## 🍎 iOS Versioning

iOS uses similar concept in `ios/App/App.xcodeproj`:

```xml
CFBundleShortVersionString: 1.1.0  (User-facing, like versionName)
CFBundleVersion: 2                  (Build number, like versionCode)
```

**Update via Xcode:**
1. Open project in Xcode
2. Select target "App"
3. General tab
4. Version: 1.1.0
5. Build: 2

**Or update manually:**
Edit `ios/App/App/Info.plist`

---

## 🚀 Release Workflow with Versioning

### Complete Flow:

```bash
# 1. Decide version based on changes
# Bug fixes → 1.1.1
# Features → 1.2.0
# Major → 2.0.0

# 2. Update build.gradle
# versionCode: +1
# versionName: new version

# 3. Update docs
# CHANGELOG.md
# VERSION-HISTORY.md
# release-notes/vX.Y.Z.md

# 4. Commit & tag
git add .
git commit -m "Release v1.1.1"
git tag v1.1.1
git push origin main --tags

# 5. Build
npm run release:customer

# 6. Verify AAB version
# Check Play Console after upload
```

---

## ⚠️ Common Mistakes

### ❌ DON'T:
```gradle
versionCode 1  // Forgot to increment!
versionName "1.1.0"
```
Play Store will reject: "Version code 1 already exists"

### ❌ DON'T:
```gradle
versionCode 5  // Skipped 2, 3, 4
versionName "1.1.0"
```
Not wrong, but confusing. Keep sequential.

### ❌ DON'T:
```gradle
versionCode 2
versionName "1.0"  // Inconsistent format
```
Use full semantic version: "1.0.0"

### ✅ DO:
```gradle
versionCode 2  // +1 from previous
versionName "1.1.0"  // Semantic version
```

---

## 🔍 How to Check Current Version

### In Code:
```bash
cat android/app/build.gradle | grep version
```

### In Play Console:
- Production → Releases
- See "Version code" and "Version name"

### In App:
- Settings → About
- Shows versionName (e.g., "1.1.0")

---

## 📊 Version Naming Examples

### Real-World Scenarios:

**Scenario 1: Bug Fix**
```
Current: 1.1.0 (versionCode 2)
Changes: Fixed login crash
New: 1.1.1 (versionCode 3)
```

**Scenario 2: New Feature**
```
Current: 1.1.1 (versionCode 3)
Changes: Added loyalty program
New: 1.2.0 (versionCode 4)
```

**Scenario 3: Multiple Features**
```
Current: 1.2.0 (versionCode 4)
Changes: Added chat, notifications, dark mode
New: 1.3.0 (versionCode 5)
```

**Scenario 4: Major Redesign**
```
Current: 1.9.0 (versionCode 15)
Changes: Complete UI overhaul, new architecture
New: 2.0.0 (versionCode 16)
```

**Scenario 5: Hotfix**
```
Current: 1.2.0 (versionCode 4)
Changes: Critical payment bug fix
New: 1.2.1 (versionCode 5)
Release: Same day as bug found
```

---

## 🎯 Best Practices

### 1. Always Increment versionCode
Even for internal testing, always increment. Never reuse.

### 2. Use Semantic Versioning
Makes it clear what changed:
- 1.0.0 → 1.0.1 = Small fix
- 1.0.0 → 1.1.0 = New stuff
- 1.0.0 → 2.0.0 = Big changes

### 3. Match Git Tags
```bash
git tag v1.1.0  # Match versionName
```

### 4. Document Everything
Update CHANGELOG.md with every version.

### 5. Test Before Release
Build with new version, test, then upload.

### 6. Consistent Format
Always use "X.Y.Z" format, not "X.Y" or "X.Y.Z.W"

---

## 🔄 Version Rollback

**Important:** You cannot rollback versionCode!

If you need to rollback:
1. Play Console → Rollback to previous version
2. Next release must use NEW versionCode
3. Can reuse versionName if needed

**Example:**
```
v1.1.0 (code 2) → Released
v1.2.0 (code 3) → Released, has bugs
Rollback to v1.1.0 (code 2) → Active again
v1.2.1 (code 4) → Fixed version (NOT code 3!)
```

---

## 📱 Multi-Flavor Versioning (Advanced)

If you have multiple app flavors (customer, kitchen, queue):

**Option A: Shared versionCode**
```gradle
versionCode 2
versionName "1.1.0"
// Same for all flavors
```

**Option B: Separate versionCode**
```gradle
productFlavors {
    customer {
        versionCode 2
        versionName "1.1.0"
    }
    kitchen {
        versionCode 102  // 100 + 2
        versionName "1.1.0"
    }
}
```

For Dre Coffee, use **Option A** (shared) since they're related apps.

---

## 🎓 Quick Reference

### Version Bump Cheat Sheet:

| If you... | Then bump... | Example |
|-----------|--------------|---------|
| Fixed bugs only | PATCH | 1.0.0 → 1.0.1 |
| Added features | MINOR | 1.0.1 → 1.1.0 |
| Breaking changes | MAJOR | 1.9.0 → 2.0.0 |
| Emergency hotfix | PATCH | 1.1.0 → 1.1.1 |

### Always Remember:
- versionCode: +1 (always!)
- versionName: Semantic (X.Y.Z)
- Git tag: Match versionName
- Update docs: CHANGELOG, VERSION-HISTORY

---

## 📞 Questions?

**Q: Can I skip versionCode numbers?**
A: Technically yes, but don't. Keep sequential.

**Q: Can I reuse versionCode?**
A: No! Play Store will reject.

**Q: Can I change versionName format?**
A: Yes, but stay consistent. Use X.Y.Z format.

**Q: What if I forget to bump version?**
A: Build will fail on Play Store upload. Fix and rebuild.

**Q: Do I need to bump version for internal testing?**
A: Yes! Always increment for any build you upload.

---

**Remember:** Version numbers are cheap. When in doubt, bump it! 🚀
