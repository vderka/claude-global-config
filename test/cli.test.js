'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const cli = path.resolve(__dirname, '..', 'bin', 'claude-global.js');

test('version command prints package version', () => {
  const result = spawnSync(process.execPath, [cli, 'version'], { encoding: 'utf8' });
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout.trim(), /^\d+\.\d+\.\d+$/);
});

test('help command documents the main commands', () => {
  const result = spawnSync(process.execPath, [cli, '--help'], { encoding: 'utf8' });
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /claude-global install/);
  assert.match(result.stdout, /claude-global update/);
  assert.match(result.stdout, /claude-global audit/);
});

test('unknown command exits with usage error', () => {
  const result = spawnSync(process.execPath, [cli, 'not-a-command'], { encoding: 'utf8' });
  assert.equal(result.status, 2);
  assert.match(result.stderr, /Unknown command/);
});
