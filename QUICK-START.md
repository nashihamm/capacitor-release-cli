# Quick Start Guide

Get started with Capacitor Release CLI in 5 minutes.

## 1. Install (30 seconds)

```bash
pnpm add -g @nashihamm/capacitor-release-cli
```

## 2. Initialize (1 minute)

```bash
cd your-capacitor-project
cap-release init
```

Answer the prompts:
- App name: `your-app-name`
- Copy docs: `Y`

## 3. Configure Android Signing (2 minutes)

Create `android/key.properties`:

```properties
storeFile=../your-app-release.keystore
storePassword=YourPassword123
keyAlias=your-app
keyPassword=YourPassword123
```

## 4. Release Android (1 minute)

```bash
cap-release android 1.0.0 minor
```

Upload the AAB file from `releases/android/` to Play Console.

## 5. Release iOS (1 minute)

```bash
cap-release ios 1.0.0 1
```

Then open Xcode and archive:
```bash
npx cap open ios
# Product → Archive → Distribute
```

---

## All Commands

```bash
# Initialize
cap-release init

# Android release
cap-release android 1.0.0 minor

# iOS release
cap-release ios 1.0.0 1

# Configure
cap-release config

# Bump version
cap-release version patch

# Generate changelog
cap-release changelog 7

# Help
cap-release --help
```

---

## Troubleshooting

### Command not found
```bash
pnpm add -g @nashihamm/capacitor-release-cli
```

### Scripts not executable
```bash
chmod +x scripts/*.sh
```

### Android build fails
```bash
cd android
./gradlew clean
cd ..
cap-release android 1.0.0 minor
```

---

## Next Steps

- Read full documentation: `README.md`
- Understand workflow: `HOW-IT-WORKS.md`
- Check automation docs: `docs/automation/`
- Review release checklist: `docs/release/RELEASE-CHECKLIST.md`

---

**Need help?** Open an issue: https://github.com/nashihamm/capacitor-release-cli/issues
