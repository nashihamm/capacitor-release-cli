# Setup Instructions

Quick setup guide untuk Capacitor Release CLI package.

## What's Been Created

```
capacitor-release-cli/
├── bin/
│   └── cap-release.js          # Main CLI executable
├── src/
│   └── index.js                # Main exports
├── templates/
│   ├── scripts/                # All automation scripts
│   └── docs/                   # Documentation
├── package.json                # Package configuration
├── README.md                   # Main documentation
├── LICENSE                     # MIT License
├── CHANGELOG.md                # Version history
├── PUBLISH-GUIDE.md            # Publishing instructions
├── .gitignore                  # Git ignore rules
└── .npmignore                  # NPM ignore rules
```

## Next Steps

### 1. Install Dependencies

```bash
cd capacitor-release-cli
pnpm install
```

### 2. Test Locally

```bash
# Link globally
pnpm link --global

# Test in another project
cd ~/path/to/test-project
cap-release --version
cap-release init
```

### 3. Setup GitHub

```bash
# Initialize git
git init
git add .
git commit -m "Initial commit"

# Create repo on GitHub: capacitor-release-cli
# Then push
git remote add origin https://github.com/nashihamm/capacitor-release-cli.git
git push -u origin main
```

### 4. Publish to NPM

```bash
# Login to npm
npm login

# Publish
npm publish --access public
```

## Usage After Publishing

Anyone can install:
```bash
pnpm add -g @nashihamm/capacitor-release-cli
```

Then use:
```bash
cap-release init
cap-release android 1.0.0 minor
cap-release ios 1.0.0 1
```

## Complete Guide

See PUBLISH-GUIDE.md for detailed instructions.
