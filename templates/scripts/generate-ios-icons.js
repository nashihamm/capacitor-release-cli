#!/usr/bin/env node

/**
 * Script untuk generate iOS App Icons dari source icon
 * Usage: node scripts/generate-ios-icons.js
 */

import { readFileSync, writeFileSync, mkdirSync, existsSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

// iOS App Icon sizes yang dibutuhkan
const IOS_ICON_SIZES = [
  // iPhone
  { size: 180, name: 'AppIcon-60@3x.png', scale: '3x', idiom: 'iphone', baseSize: 60 },
  { size: 120, name: 'AppIcon-60@2x.png', scale: '2x', idiom: 'iphone', baseSize: 60 },
  { size: 120, name: 'AppIcon-40@3x.png', scale: '3x', idiom: 'iphone', baseSize: 40 },
  { size: 80, name: 'AppIcon-40@2x.png', scale: '2x', idiom: 'iphone', baseSize: 40 },
  { size: 87, name: 'AppIcon-29@3x.png', scale: '3x', idiom: 'iphone', baseSize: 29 },
  { size: 58, name: 'AppIcon-29@2x.png', scale: '2x', idiom: 'iphone', baseSize: 29 },
  { size: 60, name: 'AppIcon-20@3x.png', scale: '3x', idiom: 'iphone', baseSize: 20 },
  { size: 40, name: 'AppIcon-20@2x.png', scale: '2x', idiom: 'iphone', baseSize: 20 },
  
  // iPad
  { size: 167, name: 'AppIcon-83.5@2x.png', scale: '2x', idiom: 'ipad', baseSize: 83.5 },
  { size: 152, name: 'AppIcon-76@2x.png', scale: '2x', idiom: 'ipad', baseSize: 76 },
  { size: 76, name: 'AppIcon-76.png', scale: '1x', idiom: 'ipad', baseSize: 76 },
  { size: 80, name: 'AppIcon-40@2x-ipad.png', scale: '2x', idiom: 'ipad', baseSize: 40 },
  { size: 40, name: 'AppIcon-40.png', scale: '1x', idiom: 'ipad', baseSize: 40 },
  { size: 58, name: 'AppIcon-29@2x-ipad.png', scale: '2x', idiom: 'ipad', baseSize: 29 },
  { size: 29, name: 'AppIcon-29.png', scale: '1x', idiom: 'ipad', baseSize: 29 },
  { size: 40, name: 'AppIcon-20@2x-ipad.png', scale: '2x', idiom: 'ipad', baseSize: 20 },
  { size: 20, name: 'AppIcon-20.png', scale: '1x', idiom: 'ipad', baseSize: 20 },
  
  // App Store
  { size: 1024, name: 'AppIcon-1024.png', scale: '1x', idiom: 'ios-marketing', baseSize: 1024 },
];

const SOURCE_ICON = join(__dirname, '../public/icons/icon.png');
const OUTPUT_DIR = join(__dirname, '../ios/App/App/Assets.xcassets/AppIcon.appiconset');

console.log('🎨 Generating iOS App Icons...\n');

// Check if sharp is available
let sharp;
try {
  sharp = (await import('sharp')).default;
} catch (error) {
  console.error('❌ Error: sharp package not found!');
  console.error('📦 Please install it first:');
  console.error('   npm install --save-dev sharp');
  console.error('   or');
  console.error('   pnpm add -D sharp');
  process.exit(1);
}

// Check if source icon exists
if (!existsSync(SOURCE_ICON)) {
  console.error(`❌ Error: Source icon not found at ${SOURCE_ICON}`);
  process.exit(1);
}

// Create output directory if not exists
if (!existsSync(OUTPUT_DIR)) {
  mkdirSync(OUTPUT_DIR, { recursive: true });
}

// Generate icons
console.log(`📂 Source: ${SOURCE_ICON}`);
console.log(`📂 Output: ${OUTPUT_DIR}\n`);

const contentsJson = {
  images: [],
  info: {
    author: 'xcode',
    version: 1,
  },
};

for (const icon of IOS_ICON_SIZES) {
  try {
    const outputPath = join(OUTPUT_DIR, icon.name);
    
    // For App Store icon (1024x1024), remove alpha channel
    // Apple requires no transparency for the marketing icon
    const isMarketingIcon = icon.idiom === 'ios-marketing';
    
    const sharpInstance = sharp(SOURCE_ICON)
      .resize(icon.size, icon.size, {
        fit: 'contain',
        background: { r: 255, g: 255, b: 255, alpha: isMarketingIcon ? 1 : 0 },
      });
    
    if (isMarketingIcon) {
      // Remove alpha channel for App Store icon
      await sharpInstance
        .flatten({ background: { r: 255, g: 255, b: 255 } })
        .png()
        .toFile(outputPath);
    } else {
      // Keep transparency for other icons
      await sharpInstance
        .png()
        .toFile(outputPath);
    }
    
    console.log(`✅ Generated ${icon.name} (${icon.size}x${icon.size})${isMarketingIcon ? ' [no alpha]' : ''}`);
    
    // Add to Contents.json
    const imageEntry = {
      filename: icon.name,
      idiom: icon.idiom,
      scale: icon.scale,
    };
    
    // Add size for all icons
    imageEntry.size = `${icon.baseSize}x${icon.baseSize}`;
    
    contentsJson.images.push(imageEntry);
  } catch (error) {
    console.error(`❌ Failed to generate ${icon.name}:`, error.message);
  }
}

// Write Contents.json
const contentsJsonPath = join(OUTPUT_DIR, 'Contents.json');
writeFileSync(contentsJsonPath, JSON.stringify(contentsJson, null, 2));
console.log(`\n✅ Generated Contents.json`);

console.log('\n🎉 Done! iOS App Icons generated successfully!');
console.log('\n📝 Next steps:');
console.log('   1. Run: npx cap sync ios');
console.log('   2. Open Xcode and verify icons in Assets.xcassets');
console.log('   3. Build and test on device/simulator\n');
