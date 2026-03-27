# How It Works - Capacitor Release CLI

Panduan lengkap cara kerja library ini dari install sampai release.

---

## 🎯 Konsep Dasar

Library ini adalah **CLI tool** yang:
1. Install secara global di komputer kamu
2. Copy automation scripts ke project kamu
3. Jalankan automation dari project kamu

**Analogi:** Seperti `create-react-app` atau `vue-cli` - install sekali, pakai di banyak project.

---

## 📦 Cara Kerja Step-by-Step

### Scenario: Kamu punya 3 project Capacitor

```
~/projects/
├── app-toko/          # Project 1
├── app-restoran/      # Project 2
└── app-delivery/      # Project 3
```

---

## Step 1: Install Library (Sekali Saja)

```bash
# Install global
pnpm add -g @nashihamm/capacitor-release-cli

# Atau npm
npm install -g @nashihamm/capacitor-release-cli
```

**Apa yang terjadi:**
- Library terinstall di sistem kamu
- Command `cap-release` tersedia di terminal
- Bisa dipakai di semua project

**Lokasi install:**
- macOS/Linux: `/usr/local/lib/node_modules/@nashihamm/capacitor-release-cli`
- Windows: `C:\Users\YourName\AppData\Roaming\npm\node_modules\@nashihamm\capacitor-release-cli`

---

## Step 2: Initialize di Project Pertama

```bash
cd ~/projects/app-toko
cap-release init
```

**Apa yang terjadi:**

1. **CLI bertanya:**
   ```
   ? What is your app name? (myapp) 
   ```
   Kamu jawab: `app-toko`

2. **CLI bertanya lagi:**
   ```
   ? Copy documentation files? (Y/n)
   ```
   Kamu jawab: `Y`

3. **CLI copy files ke project:**
   ```
   app-toko/
   ├── scripts/                    # ← COPIED
   │   ├── release-auto.sh
   │   ├── release-ios-auto.sh
   │   ├── archive-aab.sh
   │   ├── archive-ipa.sh
   │   ├── git-changes-summary.sh
   │   ├── generate-ios-icons.js
   │   └── generate-ios-splash.js
   ├── docs/                       # ← COPIED
   │   ├── automation/
   │   └── release/
   └── releases/                   # ← CREATED
       ├── android/
       └── ios/
   ```

4. **CLI update .gitignore:**
   ```gitignore
   # Release archives
   releases/
   *.aab
   *.apk
   *.ipa
   ```

5. **CLI replace app name:**
   - Semua `drecoffee` di scripts → `app-toko`

**Output:**
```
✅ Initialization complete!

📋 Next steps:
1. Review scripts/ directory
2. Configure Android signing (android/key.properties)
3. Test Android release:
   cap-release android 1.0.0 minor
```

---

## Step 3: Configure Android Signing

```bash
# Create keystore config
cat > android/key.properties << EOF
storeFile=../app-toko-release.keystore
storePassword=YourPassword123
keyAlias=app-toko
keyPassword=YourPassword123
EOF
```

---

## Step 4: Release Android

```bash
cap-release android 1.0.0 minor
```

**Apa yang terjadi:**

1. **CLI runs:** `scripts/release-auto.sh 1.0.0 minor`

2. **Script melakukan:**
   ```
   📥 Step 1/7: Pulling latest code...
   ✅ Code updated
   
   📋 Step 2/7: Checking current version...
   Current: v1.0.0 (build 1)
   New:     v1.0.0 (build 2)
   
   🔢 Step 3/7: Updating version...
   ✅ Version updated
   
   📝 Step 4/7: Generating changelog...
   ✅ Changelog generated
   
   🔨 Step 5/7: Building signed AAB...
   [Gradle build process...]
   ✅ AAB built successfully
   
   📦 Step 6/7: Archiving AAB...
   ✅ AAB archived to releases/android/
   
   📦 Step 7/7: Committing to git...
   ✅ Committed and tagged
   ```

3. **Files created:**
   ```
   releases/android/
   ├── app-toko-v1.0.0-build2-20260327-210530.aab
   └── app-toko-v1.0.0-build2-latest.aab
   ```

4. **Git operations:**
   ```bash
   git add android/app/build.gradle
   git add releases/
   git commit -m "Release v1.0.0"
   git tag "v1.0.0"
   ```

---

## Step 5: Release iOS

```bash
cap-release ios 1.0.0 1
```

**Apa yang terjadi:**

1. **CLI runs:** `scripts/release-ios-auto.sh 1.0.0 1`

2. **Script melakukan:**
   ```
   📥 Step 1/8: Pulling latest code...
   ✅ Code updated
   
   📋 Step 2/8: Checking iOS project...
   ✅ iOS project exists
   
   🔢 Step 3/8: Updating version...
   ✅ Version updated in Info.plist
   
   🎨 Step 4/8: Generating iOS assets...
   ✅ Icons and splash screens generated
   
   🔨 Step 5/8: Building and syncing...
   ✅ Build synced to iOS
   
   📝 Step 6/8: Generating changelog...
   ✅ Changelog generated
   ```

3. **CLI shows next steps:**
   ```
   ⚠️  Continue in Xcode to archive and distribute
   
   1. Open Xcode: npx cap open ios
   2. Product → Archive
   3. Distribute to App Store Connect
   ```

---

## Step 6: Use in Project Kedua

```bash
cd ~/projects/app-restoran
cap-release init
```

**Apa yang terjadi:**
- Same process as Step 2
- Scripts copied to `app-restoran/`
- App name replaced: `drecoffee` → `app-restoran`
- Independent dari `app-toko`

**Setiap project punya:**
- ✅ Scripts sendiri
- ✅ Config sendiri
- ✅ Releases sendiri
- ✅ Git history sendiri

---

## 🔄 Workflow Diagram

```
┌─────────────────────────────────────────────────────────────┐
│  GLOBAL INSTALLATION (Sekali saja)                          │
│  pnpm add -g @nashihamm/capacitor-release-cli               │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  PROJECT 1: app-toko                                        │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ cap-release init                                     │   │
│  │ → Copy scripts/ to project                          │   │
│  │ → Copy docs/ to project                             │   │
│  │ → Replace "drecoffee" with "app-toko"               │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ cap-release android 1.0.0 minor                     │   │
│  │ → Run scripts/release-auto.sh                       │   │
│  │ → Build AAB                                          │   │
│  │ → Archive to releases/android/                      │   │
│  │ → Git commit & tag                                   │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  PROJECT 2: app-restoran                                    │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ cap-release init                                     │   │
│  │ → Copy scripts/ to project                          │   │
│  │ → Replace "drecoffee" with "app-restoran"           │   │
│  └─────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │ cap-release android 1.0.0 minor                     │   │
│  │ → Run scripts/release-auto.sh                       │   │
│  │ → Build AAB                                          │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 📂 File Structure Explained

### Global Installation
```
/usr/local/lib/node_modules/@nashihamm/capacitor-release-cli/
├── bin/
│   └── cap-release.js          # CLI executable
├── templates/
│   ├── scripts/                # Template scripts
│   └── docs/                   # Template docs
└── package.json
```

### After `cap-release init` in Project
```
your-project/
├── scripts/                    # Copied from templates
│   ├── release-auto.sh         # Your project's script
│   ├── release-ios-auto.sh
│   └── ...
├── docs/                       # Copied from templates
│   ├── automation/
│   └── release/
├── releases/                   # Created by CLI
│   ├── android/
│   │   └── yourapp-v1.0.0-build1-latest.aab
│   └── ios/
│       └── yourapp-v1.0.0-build1-latest.ipa
├── android/
│   ├── key.properties          # You create this
│   └── app/build.gradle        # Modified by script
└── package.json                # Your project's package.json
```

---

## 🎮 Commands Explained

### `cap-release init`
**What it does:**
1. Check if package.json exists
2. Ask for app name
3. Copy scripts from templates
4. Replace app name in scripts
5. Create releases/ directory
6. Update .gitignore

**When to use:**
- First time in new project
- After cloning project without scripts

---

### `cap-release android <version> <type>`
**What it does:**
1. Run `scripts/release-auto.sh`
2. Script updates version
3. Script builds AAB
4. Script archives AAB
5. Script commits to git

**When to use:**
- Every Android release
- After development is done
- Before uploading to Play Store

**Example:**
```bash
cap-release android 1.2.0 minor
```

---

### `cap-release ios <version> <build>`
**What it does:**
1. Run `scripts/release-ios-auto.sh`
2. Script updates version
3. Script generates assets
4. Script builds & syncs
5. Shows Xcode instructions

**When to use:**
- Every iOS release
- Before opening Xcode
- Before archiving

**Example:**
```bash
cap-release ios 1.2.0 5
```

---

### `cap-release config`
**What it does:**
1. Ask for app name
2. Ask for Android package
3. Ask for iOS bundle ID
4. Save to `cap-release.config.json`

**When to use:**
- After init
- When changing app config
- For team documentation

---

### `cap-release version <type>`
**What it does:**
1. Run `npm version <type>`
2. Update package.json version
3. Create git tag

**When to use:**
- Bump version quickly
- Before release

**Example:**
```bash
cap-release version patch  # 1.0.0 → 1.0.1
cap-release version minor  # 1.0.0 → 1.1.0
cap-release version major  # 1.0.0 → 2.0.0
```

---

### `cap-release changelog [days]`
**What it does:**
1. Run `scripts/git-changes-summary.sh`
2. Show git commits
3. Show files changed
4. Show statistics

**When to use:**
- Generate release notes
- Review recent changes
- Document releases

**Example:**
```bash
cap-release changelog 7  # Last 7 days
```

---

## 🔄 Update Workflow

### When Library Updates (v1.1.0 released)

```bash
# Update global installation
pnpm update -g @nashihamm/capacitor-release-cli

# Update scripts in project
cd your-project
cap-release init  # Re-run to get new scripts
```

**Note:** Scripts are copied to your project, so updates require re-init.

---

## 💡 Key Concepts

### 1. Global vs Local
- **Global:** CLI tool (`cap-release` command)
- **Local:** Scripts in your project (`scripts/`)

### 2. Templates
- CLI has templates in `templates/`
- `cap-release init` copies templates to your project
- Each project gets independent copy

### 3. Independence
- Each project is independent
- Scripts are in project, not global
- Can customize per project

### 4. Git Integration
- Scripts commit automatically
- Creates git tags
- Tracks version history

---

## 🎯 Real-World Example

### Scenario: 3 Apps, 1 Developer

```bash
# Install once
pnpm add -g @nashihamm/capacitor-release-cli

# App 1: Toko Online
cd ~/projects/toko-online
cap-release init
cap-release android 1.0.0 minor
# Upload to Play Store

# App 2: Restoran
cd ~/projects/restoran-app
cap-release init
cap-release android 1.0.0 minor
# Upload to Play Store

# App 3: Delivery
cd ~/projects/delivery-app
cap-release init
cap-release android 1.0.0 minor
# Upload to Play Store
```

**Time saved:**
- Without CLI: 15 min × 3 = 45 min
- With CLI: 5 min × 3 = 15 min
- **Saved: 30 minutes!**

---

## 🆘 Troubleshooting

### "Command not found: cap-release"
```bash
# Install global
pnpm add -g @nashihamm/capacitor-release-cli

# Or check installation
which cap-release
```

### "Script not found"
```bash
# Run init first
cap-release init
```

### "Permission denied"
```bash
# Make scripts executable
chmod +x scripts/*.sh
```

---

## 📖 Summary

**How it works:**
1. Install CLI globally (once)
2. Run `cap-release init` in each project
3. Scripts copied to project
4. Run `cap-release android/ios` to release
5. Scripts do the automation

**Benefits:**
- ✅ Install once, use everywhere
- ✅ Each project independent
- ✅ Easy to update
- ✅ Consistent workflow
- ✅ Time saving

**Think of it as:**
- Like `create-react-app` for releases
- Like `vue-cli` for mobile apps
- Like `angular-cli` for automation

---

**Questions? Check:**
- README.md - Complete documentation
- PUBLISH-GUIDE.md - Publishing guide
- templates/docs/ - Detailed guides
