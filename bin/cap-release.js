#!/usr/bin/env node

const { program } = require('commander');
const chalk = require('chalk');
const { execSync } = require('child_process');
const path = require('path');
const fs = require('fs');
const inquirer = require('inquirer');

program
  .name('cap-release')
  .description('CLI tool for Capacitor mobile app release automation')
  .version('1.0.0');

// Android command
program
  .command('android <version> [type]')
  .description('Release Android app')
  .option('-s, --skip-build', 'Skip build step')
  .action((version, type = 'minor', options) => {
    console.log(chalk.blue('🚀 Starting Android release...'));
    console.log(chalk.gray(`Version: ${version}, Type: ${type}`));
    
    const scriptPath = path.join(__dirname, '../templates/scripts/release-auto.sh');
    
    if (!fs.existsSync(scriptPath)) {
      console.error(chalk.red('❌ Script not found. Run: cap-release init'));
      process.exit(1);
    }
    
    try {
      execSync(`${scriptPath} ${version} ${type}`, {
        cwd: process.cwd(),
        stdio: 'inherit'
      });
      
      console.log('');
      console.log(chalk.green('✅ Android release completed!'));
    } catch (error) {
      console.error(chalk.red('❌ Release failed'));
      process.exit(1);
    }
  });

// iOS command
program
  .command('ios <version> <build>')
  .description('Release iOS app')
  .action((version, build) => {
    console.log(chalk.blue('🚀 Starting iOS release...'));
    console.log(chalk.gray(`Version: ${version}, Build: ${build}`));
    
    const scriptPath = path.join(__dirname, '../templates/scripts/release-ios-auto.sh');
    
    if (!fs.existsSync(scriptPath)) {
      console.error(chalk.red('❌ Script not found. Run: cap-release init'));
      process.exit(1);
    }
    
    try {
      execSync(`${scriptPath} ${version} ${build}`, {
        cwd: process.cwd(),
        stdio: 'inherit'
      });
      
      console.log('');
      console.log(chalk.green('✅ iOS release preparation completed!'));
      console.log(chalk.yellow('⚠️  Continue in Xcode to archive and distribute'));
    } catch (error) {
      console.error(chalk.red('❌ Release failed'));
      process.exit(1);
    }
  });

// Init command
program
  .command('init')
  .description('Initialize automation in current project')
  .action(async () => {
    console.log(chalk.blue('📦 Initializing Capacitor Release Automation...'));
    console.log('');
    
    // Check if package.json exists
    if (!fs.existsSync(path.join(process.cwd(), 'package.json'))) {
      console.error(chalk.red('❌ package.json not found. Are you in a project directory?'));
      process.exit(1);
    }
    
    // Ask for app name
    const answers = await inquirer.prompt([
      {
        type: 'input',
        name: 'appName',
        message: 'What is your app name?',
        default: 'myapp'
      },
      {
        type: 'confirm',
        name: 'copyDocs',
        message: 'Copy documentation files?',
        default: true
      }
    ]);
    
    const { appName, copyDocs } = answers;
    
    // Create directories
    const scriptsDir = path.join(process.cwd(), 'scripts');
    const docsDir = path.join(process.cwd(), 'docs');
    const templateDir = path.join(__dirname, '../templates');
    
    if (!fs.existsSync(scriptsDir)) {
      fs.mkdirSync(scriptsDir, { recursive: true });
    }
    
    // Copy scripts
    console.log(chalk.blue('📋 Copying scripts...'));
    const scriptsTemplateDir = path.join(templateDir, 'scripts');
    fs.readdirSync(scriptsTemplateDir).forEach(file => {
      let content = fs.readFileSync(path.join(scriptsTemplateDir, file), 'utf8');
      
      // Replace app name
      content = content.replace(/drecoffee/g, appName);
      
      fs.writeFileSync(path.join(scriptsDir, file), content);
    });
    
    // Make executable
    try {
      execSync('chmod +x scripts/*.sh', { cwd: process.cwd() });
    } catch (e) {
      // Ignore on Windows
    }
    
    // Copy docs if requested
    if (copyDocs) {
      console.log(chalk.blue('📖 Copying documentation...'));
      if (!fs.existsSync(docsDir)) {
        fs.mkdirSync(docsDir, { recursive: true });
      }
      
      const docsTemplateDir = path.join(templateDir, 'docs');
      if (fs.existsSync(docsTemplateDir)) {
        copyRecursive(docsTemplateDir, docsDir);
      }
    }
    
    // Create releases directory
    const releasesDir = path.join(process.cwd(), 'releases');
    if (!fs.existsSync(releasesDir)) {
      fs.mkdirSync(path.join(releasesDir, 'android'), { recursive: true });
      fs.mkdirSync(path.join(releasesDir, 'ios'), { recursive: true });
    }
    
    // Update .gitignore
    const gitignorePath = path.join(process.cwd(), '.gitignore');
    if (fs.existsSync(gitignorePath)) {
      let gitignore = fs.readFileSync(gitignorePath, 'utf8');
      if (!gitignore.includes('releases/')) {
        gitignore += '\n# Release archives\nreleases/\n*.aab\n*.apk\n*.ipa\n';
        fs.writeFileSync(gitignorePath, gitignore);
      }
    }
    
    console.log('');
    console.log(chalk.green('✅ Initialization complete!'));
    console.log('');
    console.log(chalk.blue('📋 Next steps:'));
    console.log('');
    console.log('1. Review scripts/ directory');
    console.log('2. Configure Android signing (android/key.properties)');
    console.log('3. Test Android release:');
    console.log(chalk.gray('   cap-release android 1.0.0 minor'));
    console.log('');
    console.log('4. Test iOS release:');
    console.log(chalk.gray('   cap-release ios 1.0.0 1'));
    console.log('');
    console.log(chalk.blue('📖 Documentation: docs/automation/'));
    console.log('');
  });

// Config command
program
  .command('config')
  .description('Configure automation settings')
  .action(async () => {
    console.log(chalk.blue('⚙️  Configuration'));
    console.log('');
    
    const configPath = path.join(process.cwd(), 'cap-release.config.json');
    let config = {};
    
    if (fs.existsSync(configPath)) {
      config = JSON.parse(fs.readFileSync(configPath, 'utf8'));
    }
    
    const answers = await inquirer.prompt([
      {
        type: 'input',
        name: 'appName',
        message: 'App name:',
        default: config.appName || 'myapp'
      },
      {
        type: 'input',
        name: 'androidPackage',
        message: 'Android package name:',
        default: config.androidPackage || 'com.myapp'
      },
      {
        type: 'input',
        name: 'iosBundleId',
        message: 'iOS bundle ID:',
        default: config.iosBundleId || 'com.myapp'
      }
    ]);
    
    fs.writeFileSync(configPath, JSON.stringify(answers, null, 2));
    
    console.log('');
    console.log(chalk.green('✅ Configuration saved to cap-release.config.json'));
  });

// Version command
program
  .command('version <type>')
  .description('Bump version (major, minor, patch)')
  .action((type) => {
    console.log(chalk.blue(`📈 Bumping ${type} version...`));
    
    try {
      execSync(`npm version ${type}`, {
        cwd: process.cwd(),
        stdio: 'inherit'
      });
      
      console.log(chalk.green('✅ Version bumped!'));
    } catch (error) {
      console.error(chalk.red('❌ Version bump failed'));
      process.exit(1);
    }
  });

// Changelog command
program
  .command('changelog [days]')
  .description('Generate changelog from git history')
  .action((days = 7) => {
    console.log(chalk.blue(`📝 Generating changelog (last ${days} days)...`));
    
    const scriptPath = path.join(__dirname, '../templates/scripts/git-changes-summary.sh');
    
    if (!fs.existsSync(scriptPath)) {
      console.error(chalk.red('❌ Script not found. Run: cap-release init'));
      process.exit(1);
    }
    
    try {
      execSync(`${scriptPath} ${days}`, {
        cwd: process.cwd(),
        stdio: 'inherit'
      });
    } catch (error) {
      console.error(chalk.red('❌ Changelog generation failed'));
      process.exit(1);
    }
  });

// Helper function
function copyRecursive(src, dest) {
  if (fs.statSync(src).isDirectory()) {
    if (!fs.existsSync(dest)) {
      fs.mkdirSync(dest, { recursive: true });
    }
    fs.readdirSync(src).forEach(file => {
      copyRecursive(path.join(src, file), path.join(dest, file));
    });
  } else {
    fs.copyFileSync(src, dest);
  }
}

program.parse();
