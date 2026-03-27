#!/usr/bin/env node

/**
 * Script untuk generate iOS Splash Screen dari source image
 * Usage: node scripts/generate-ios-splash.js
 */

import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const SOURCE_SPLASH = join(__dirname, '../public/icons/splash.png');
const OUTPUT_DIR = join(__dirname, '../ios/App/App/Assets.xcassets/Splash.imageset');

// iOS Splash Screen size (universal)
const SPLASH_SIZE = 2732; // iPad Pro 12.9" size (largest)

console.log('🎨 Generating iOS Splash Screen...\n');

// Check if sharp is available
let sharp;
try {
  sharp = (await import('sharp')).default;
} catch (error) {
  console.error('❌ Error: sharp package not found!');
  console.error('📦 Please install it first:');
  console.error('   npm install --save-dev sharp');
  process.exit(1);
}

// Check if source splash exists
if (!existsSync(SOURCE_SPLASH)) {
  console.error(`❌ Error: Source splash not found at ${SOURCE_SPLASH}`);
  process.exit(1);
}

// Create output directory if not exists
if (!existsSync(OUTPUT_DIR)) {
  mkdirSync(OUTPUT_DIR, { recursive: true });
}

console.log(`📂 Source: ${SOURCE_SPLASH}`);
console.log(`📂 Output: ${OUTPUT_DIR}\n`);

// Generate splash screens for different scales
const scales = [
  { name: 'splash-2732x2732.png', scale: '1x' },
  { name: 'splash-2732x2732-1.png', scale: '2x' },
  { name: 'splash-2732x2732-2.png', scale: '3x' },
];

try {
  // Get source image metadata
  const metadata = await sharp(SOURCE_SPLASH).metadata();
  console.log(`📏 Source image: ${metadata.width}x${metadata.height}\n`);

  for (const splash of scales) {
    const outputPath = join(OUTPUT_DIR, splash.name);
    
    // Create splash with background color and centered logo
    await sharp(SOURCE_SPLASH)
      .resize(SPLASH_SIZE, SPLASH_SIZE, {
        fit: 'contain',
        background: { r: 10, g: 31, b: 143, alpha: 1 }, // #0A1F8F
      })
      .png()
      .toFile(outputPath);
    
    console.log(`✅ Generated ${splash.name} (${SPLASH_SIZE}x${SPLASH_SIZE})`);
  }

  // Create Contents.json
  const contentsJson = {
    images: [
      {
        idiom: 'universal',
        filename: 'splash-2732x2732-2.png',
        scale: '1x',
      },
      {
        idiom: 'universal',
        filename: 'splash-2732x2732-1.png',
        scale: '2x',
      },
      {
        idiom: 'universal',
        filename: 'splash-2732x2732.png',
        scale: '3x',
      },
    ],
    info: {
      version: 1,
      author: 'xcode',
    },
  };

  const contentsJsonPath = join(OUTPUT_DIR, 'Contents.json');
  writeFileSync(contentsJsonPath, JSON.stringify(contentsJson, null, 2));
  console.log(`\n✅ Generated Contents.json`);

  console.log('\n🎉 Done! iOS Splash Screen generated successfully!');
  console.log('\n📝 Next steps:');
  console.log('   1. Run: npx cap sync ios');
  console.log('   2. Open Xcode and verify splash in Assets.xcassets');
  console.log('   3. Build and test on device/simulator\n');
} catch (error) {
  console.error('❌ Error generating splash screen:', error.message);
  process.exit(1);
}
