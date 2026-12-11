#!/usr/bin/env node
'use strict';

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const ROOT = path.resolve(__dirname, '..');
const PACKAGE = require(path.join(ROOT, 'package.json'));
const IS_WINDOWS = process.platform === 'win32';

function usage() {
  console.log(`
Claude Code Global Config v${PACKAGE.version}

Usage:
  claude-global install       Install or update global skills
  claude-global audit         Preview changes without writing files
  claude-global update        Update the npm package, then install its skills
  claude-global list          List installed and bundled skills
  claude-global version       Show package version
  claude-global --help        Show this help

The skills are installed globally and are available in every project.
`.trim());
}

function run(command, args, options = {}) {
  const result = spawnSync(command, args, {
    cwd: ROOT,
    stdio: 'inherit',
    windowsHide: true,
    shell: IS_WINDOWS,
    ...options
  });

  if (result.error) {
    console.error(`Cannot start ${command}: ${result.error.message}`);
    process.exitCode = 1;
    return false;
  }
  if (result.status !== 0) {
    process.exitCode = result.status ?? 1;
    return false;
  }
  return true;
}

function runInstaller(audit = false) {
  if (IS_WINDOWS) {
    const script = path.join(ROOT, 'install.ps1');
    if (!fs.existsSync(script)) {
      console.error('The PowerShell installer is missing from this package.');
      process.exitCode = 1;
      return;
    }
    run('powershell.exe', [
      '-NoLogo',
      '-NoProfile',
      '-ExecutionPolicy', 'Bypass',
      '-File', script,
      ...(audit ? ['-Audit'] : [])
    ]);
    return;
  }

  const script = path.join(ROOT, 'install.sh');
  if (!fs.existsSync(script)) {
    console.error('The Bash installer is missing from this package.');
    process.exitCode = 1;
    return;
  }
  run('bash', [script, ...(audit ? ['--audit'] : [])]);
}

function listSkills() {
  const configDir = process.env.CLAUDE_CONFIG_DIR
    ? path.resolve(process.env.CLAUDE_CONFIG_DIR)
    : path.join(os.homedir(), '.claude');
  const skillsDir = path.join(configDir, 'skills');
  const manifest = path.join(configDir, '.claude-global-config-managed-skills');
  const bundledDir = path.join(ROOT, '.claude', 'skills');

  let managed = [];
  if (fs.existsSync(manifest)) {
    managed = fs.readFileSync(manifest, 'utf8')
      .split(/\r?\n/)
      .map(value => value.trim())
      .filter(Boolean);
  }

  const installed = fs.existsSync(skillsDir)
    ? fs.readdirSync(skillsDir, { withFileTypes: true })
        .filter(entry => entry.isDirectory())
        .map(entry => entry.name)
        .sort()
    : [];
  const bundled = fs.existsSync(bundledDir)
    ? fs.readdirSync(bundledDir, { withFileTypes: true })
        .filter(entry => entry.isDirectory())
        .map(entry => entry.name)
        .sort()
    : [];

  console.log(`Claude config: ${configDir}`);
  console.log('\nBundled in this package:');
  for (const name of bundled) console.log(`  - ${name}`);
  console.log('\nInstalled globally:');
  if (installed.length === 0) console.log('  (none)');
  for (const name of installed) {
    const marker = managed.includes(name) ? '[managed]' : '[local]';
    console.log(`  ${marker} ${name}`);
  }
}

function updatePackage() {
  console.log('Updating the global npm package...');
  if (!run('npm', ['update', '--global', PACKAGE.name])) return;

  const rootResult = spawnSync('npm', ['root', '--global'], {
    encoding: 'utf8',
    windowsHide: true,
    shell: IS_WINDOWS
  });
  if (rootResult.error || rootResult.status !== 0) {
    console.error('Updated the package, but could not locate the global npm directory.');
    process.exitCode = 1;
    return;
  }

  const updatedRoot = path.join(rootResult.stdout.trim(), PACKAGE.name);
  const updatedCli = path.join(updatedRoot, 'bin', 'claude-global.js');
  if (!fs.existsSync(updatedCli)) {
    console.error(`Updated package entry point not found: ${updatedCli}`);
    process.exitCode = 1;
    return;
  }

  // Start a fresh process so the updated package version is used.
  run(process.execPath, [updatedCli, 'install']);
}

const [command, ...args] = process.argv.slice(2);
if (args.length > 0) {
  console.error('This command does not accept additional arguments.');
  usage();
  process.exitCode = 2;
} else {
  switch ((command || 'help').toLowerCase()) {
    case 'install':
      runInstaller(false);
      break;
    case 'audit':
      runInstaller(true);
      break;
    case 'update':
      updatePackage();
      break;
    case 'list':
      listSkills();
      break;
    case 'version':
    case '--version':
    case '-v':
      console.log(PACKAGE.version);
      break;
    case 'help':
    case '--help':
    case '-h':
      usage();
      break;
    default:
      console.error(`Unknown command: ${command}`);
      usage();
      process.exitCode = 2;
  }
}
