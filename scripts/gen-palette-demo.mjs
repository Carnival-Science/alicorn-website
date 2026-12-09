#!/usr/bin/env node
/**
 * Generate the Command Palette preview from the page's copyable implementation,
 * so the preview and the code a reader copies are one program.
 *
 * The snippet in src/content/docs/components/command-palette.mdx (synced from
 * AliKit) is the source. Three mechanical changes make it run in the browser:
 * a package clause, `main` renamed `run`, and the app moved to package-level
 * storage with its `defer destroy` dropped (ui.run returns before the browser
 * app stops, so a local would be freed under it).
 *
 *   node scripts/gen-palette-demo.mjs          write stage/kit/demo_command_palette/main.odin
 *   node scripts/gen-palette-demo.mjs --check  fail if it is out of date
 */
import { readFile, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const page = join(root, 'src/content/docs/components/command-palette.mdx');
const target = join(root, 'stage/kit/demo_command_palette/main.odin');

const mdx = await readFile(page, 'utf8');
const match = /```odin\n(import ui[\s\S]*?)```/.exec(mdx);
if (!match) { console.error('copyable implementation not found'); process.exit(1); }
let code = match[1];
const steps = [
  [/\tdefer palette\.destroy\(&app\.[A-Za-z_][A-Za-z0-9_]*\)\n/, ''],
  [/\tapp := App\{/, '\tapp = App{'],
  [/^main :: proc\(\)/m, 'run :: proc()'],
];
for (const [from, to] of steps) {
  if (!from.test(code)) { console.error(`snippet no longer matches ${from}`); process.exit(1); }
  code = code.replace(from, to);
}
code = code.replace('App :: struct {', '// Generated from the page\'s copyable implementation by scripts/gen-palette-demo.mjs.\nApp :: struct {');
code = code.replace(/\nrun :: proc\(\)/, '\n// Package-level: the browser host returns from ui.run before the app stops.\napp: App\n\nrun :: proc()');
const output = `package demo_command_palette\n\n${code}`;

if (process.argv.includes('--check')) {
  const current = await readFile(target, 'utf8').catch(() => '');
  if (current !== output) { console.error('palette demo is out of date; run node scripts/gen-palette-demo.mjs'); process.exit(1); }
} else {
  await writeFile(target, output);
}
