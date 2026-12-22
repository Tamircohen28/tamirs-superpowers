import { test } from 'node:test';
import assert from 'node:assert/strict';
import { auditHostMigration } from '../lib/migration.js';

test('uses the registry for native, unsupported and partial targets without claiming checkout validation', () => {
  const request = { source: 'claude_code', target: 'codex', inventory: [
    { capability: 'skills', path: 'skills/review/SKILL.md' },
    { capability: 'mods', path: 'mod/register.tsx' },
    { capability: 'subagents', path: 'agents/review.md' },
  ] };
  const result = auditHostMigration(request);
  assert.deepEqual(result.results.map((r) => r.disposition), ['native_reference', 'blocked', 'adapt']);
  assert.match(result.registry.url, /core\/capabilities\/platforms.json$/);
  assert.match(result.scope, /not inspected/i);
  assert.match(result.results[1].action, /fallback/i);
  assert.deepEqual(result, auditHostMigration(request));
});

test('keeps unmeasured surfaces and unknown capabilities explicitly unverified', () => {
  const target = auditHostMigration({ source: 'claude_code', target: 'codex_ide',
    inventory: [{ capability: 'hooks' }] });
  assert.equal(target.results[0].disposition, 'unverified');
  const capability = auditHostMigration({ source: 'claude_code', target: 'codex',
    inventory: [{ capability: 'example_adapter' }] });
  assert.equal(capability.results[0].disposition, 'unverified');
});

test('reports missing inventory and does not fetch or resolve evidence paths', () => {
  const result = auditHostMigration({ source: 'claude_code', target: 'codex', inventory: [] });
  assert.deepEqual(result.results, []);
  assert.match(result.next_step, /supply/i);
  assert.throws(() => auditHostMigration({ source: 'claude_code', target: 'codex',
    inventory: [{ capability: 'hooks', path: 'https://example.com/input' }] }), /relative/i);
  assert.throws(() => auditHostMigration({ source: 'claude_code', target: 'codex',
    inventory: [{ capability: 'hooks', path: '../settings.json' }] }), /relative/i);
});

test('preserves dated worktree emulation as an adaptation on Codex and Gemini CLI', () => {
  for (const target of ['codex', 'gemini_cli']) {
    const { results: [row] } = auditHostMigration({
      source: 'claude_code', target, inventory: [{ capability: 'worktree_isolation' }],
    });
    assert.equal(row.target_status, 'emulated', target);
    assert.equal(row.disposition, 'adapt', target);
    assert.match(row.action, /fallback/i, target);
    assert.match(row.reference_checked_on, /^\d{4}-\d{2}-\d{2}$/, target);
  }
});
