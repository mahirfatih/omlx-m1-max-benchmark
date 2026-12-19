#!/usr/bin/env node

/**
 * check-update.mjs — validate every Archify diagram under docs/diagrams/.
 *
 * Scope: every `.json` under docs/diagrams/ is treated as a spec, recursively.
 * That is why the architecture diagram's source outline lives outside it, in
 * docs/architecture/source.json — it is not an Archify spec, and an exception
 * here would silently skip a real one later. See docs/architecture/README.md.
 *
 * For each JSON spec it runs:
 *   1. spec    — `archify validate <type> <spec> --quality <profile>` (0 errors / 0 warnings)
 *   2. html    — the rendered artifact exists at `meta.output` (or the sibling .html)
 *   3. fresh   — re-render the spec into a temp file and byte-compare with the committed HTML
 *   4. artifact— `archify check <html>` geometry checks
 *
 * Flags:
 *   --update        re-deliver every stale or missing HTML, then re-verify it
 *   --json          machine-readable receipt on stdout
 *   --root <dir>    repository root (default: the parent of this scripts/ directory)
 *   -h, --help      usage
 *
 * Environment:
 *   ARCHIFY_SKILL_DIR   archify skill checkout (default ~/.agents/skills/archify)
 *
 * Exit codes: 0 all green · 1 a diagram failed · 2 usage / environment error
 */

import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);

function usage(code) {
  console.log(`Usage: node scripts/checks/check-update.mjs [--update] [--json] [--root <dir>]

Checks every JSON spec under docs/diagrams/ (validate + rendered HTML freshness +
archify check). --update regenerates stale or missing HTML files via deliver.`);
  process.exit(code);
}

const flags = { update: false, json: false, root: null };
for (let i = 0; i < args.length; i += 1) {
  const a = args[i];
  if (a === '--update') flags.update = true;
  else if (a === '--json') flags.json = true;
  else if (a === '--root') {
    flags.root = args[i + 1];
    i += 1;
  } else if (a === '-h' || a === '--help') usage(0);
  else {
    console.error(`Unknown argument: ${a}`);
    usage(2);
  }
}

const repoRoot = path.resolve(flags.root ?? path.join(SCRIPT_DIR, '..', '..'));
const diagramsRoot = path.join(repoRoot, 'docs', 'diagrams');

const archifyDir = path.resolve(
  process.env.ARCHIFY_SKILL_DIR ?? path.join(os.homedir(), '.agents', 'skills', 'archify'),
);
const archifyBin = path.join(archifyDir, 'bin', 'archify.mjs');

function fail(message) {
  console.error(message);
  process.exit(2);
}

if (!fs.existsSync(archifyBin)) {
  fail(
    `archify not found at ${archifyBin}\n` +
      'Set ARCHIFY_SKILL_DIR to the archify skill checkout.',
  );
}
if (!fs.existsSync(diagramsRoot)) {
  fail(`diagrams directory not found: ${diagramsRoot}`);
}

function runArchify(argv) {
  const res = spawnSync(process.execPath, [archifyBin, ...argv], {
    cwd: repoRoot,
    encoding: 'utf8',
    maxBuffer: 32 * 1024 * 1024,
  });
  return {
    status: res.status ?? 1,
    stdout: res.stdout ?? '',
    stderr: res.stderr ?? '',
  };
}

function parseJson(text) {
  try {
    return JSON.parse(text);
  } catch {
    return null;
  }
}

function collectSpecs(dir) {
  const out = [];
  for (const entry of fs.readdirSync(dir, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name))) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) out.push(...collectSpecs(full));
    else if (entry.isFile() && entry.name.endsWith('.json') && !entry.name.endsWith('.visual-check.json')) out.push(full);
  }
  return out;
}

function checkSpec(specPath) {
  const rel = path.relative(repoRoot, specPath);
  const result = { spec: rel, ok: false, checks: [], html: null };
  const push = (name, ok, detail) => result.checks.push({ name, ok, detail });

  const spec = parseJson(fs.readFileSync(specPath, 'utf8'));
  if (!spec || typeof spec !== 'object' || !spec.diagram_type || !spec.schema_version) {
    push('spec-format', false, 'not an archify spec (diagram_type/schema_version missing)');
    return result;
  }

  const profile = spec.meta?.quality_profile ?? 'showcase';
  const type = spec.diagram_type;
  const htmlPath = spec.meta?.output
    ? path.resolve(repoRoot, spec.meta.output)
    : specPath.replace(/\.json$/, '.html');
  result.html = path.relative(repoRoot, htmlPath);

  // 1. spec validation
  // Archify only accepts --repo-root for specs that declare source evidence, and
  // rejects it as an unsupported option otherwise, so pass it exactly when needed.
  const declaresEvidence = Array.isArray(spec.components)
    && spec.components.some((c) => Array.isArray(c?.sources) && c.sources.length > 0);
  const valArgs = ['validate', type, specPath, '--quality', profile];
  if (declaresEvidence) valArgs.push('--repo-root', repoRoot);
  valArgs.push('--json');
  const val = runArchify(valArgs);
  const valJson = parseJson(val.stdout);
  if (val.status === 0 && valJson?.ok) {
    const checks = valJson.checks ?? [];
    const comp = valJson.composition ?? {};
    push(
      'spec-validate',
      true,
      `${checks.filter((c) => c.ok).length}/${checks.length} checks, ${comp.status ?? 'n/a'} (${comp.summary?.errors ?? '?'} errors, ${comp.summary?.warnings ?? '?'} warnings)`,
    );
  } else {
    const codes = (valJson?.diagnostics ?? []).map((d) => d.code).join(', ');
    push('spec-validate', false, codes || (val.stderr.trim().split('\n')[0] ?? 'validate failed'));
    return result;
  }

  // 2. artifact exists
  if (!fs.existsSync(htmlPath)) {
    push('html-exists', false, `missing: ${path.relative(repoRoot, htmlPath)}`);
    result.stale = true;
    return result;
  }
  push('html-exists', true);

  // 3. freshness — deterministic re-render must be byte-identical
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'archify-check-'));
  try {
    const rerender = path.join(tmpDir, path.basename(htmlPath));
    const rend = runArchify([
      'render',
      type,
      specPath,
      rerender,
      '--quality',
      profile,
      ...(declaresEvidence ? ['--repo-root', repoRoot] : []),
    ]);
    if (rend.status !== 0 || !fs.existsSync(rerender)) {
      push('html-fresh', false, `render failed: ${rend.stderr.trim().split('\n')[0] ?? 'unknown error'}`);
      result.stale = true;
    } else {
      const fresh = fs.readFileSync(rerender).equals(fs.readFileSync(htmlPath));
      push('html-fresh', fresh, fresh ? 'byte-identical re-render' : 'stale: committed HTML differs from a fresh render');
      result.stale = !fresh;
    }
  } finally {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  }

  // 4. artifact geometry checks
  const chk = runArchify(['check', htmlPath]);
  const chkJson = parseJson(chk.stdout);
  if (chk.status === 0 && chkJson?.ok) {
    push('html-artifact', true, `${(chkJson.checks ?? []).length} checks`);
  } else {
    const bad = (chkJson?.checks ?? []).filter((c) => !c.ok).map((c) => c.name).join(', ');
    push('html-artifact', false, bad || 'archify check failed');
  }

  result.ok = result.checks.every((c) => c.ok);
  return result;
}

function deliver(specPath, htmlPath) {
  const spec = parseJson(fs.readFileSync(specPath, 'utf8'));
  const deliverArgs = [
    'deliver',
    spec.diagram_type,
    specPath,
    htmlPath,
    '--quality',
    spec.meta?.quality_profile ?? 'showcase',
  ];
  if (Array.isArray(spec.components)
    && spec.components.some((c) => Array.isArray(c?.sources) && c.sources.length > 0)) {
    deliverArgs.push('--repo-root', repoRoot);
  }
  deliverArgs.push('--json');
  const res = runArchify(deliverArgs);
  return { status: res.status, receipt: parseJson(res.stdout), stderr: res.stderr };
}

const specs = collectSpecs(diagramsRoot);
if (specs.length === 0) fail(`no spec files found under ${path.relative(repoRoot, diagramsRoot)}`);

const results = [];
for (const specPath of specs) {
  let r = checkSpec(specPath);
  if (flags.update && r.stale) {
    const spec = parseJson(fs.readFileSync(specPath, 'utf8'));
    const htmlPath = spec.meta?.output
      ? path.resolve(repoRoot, spec.meta.output)
      : specPath.replace(/\.json$/, '.html');
    const del = deliver(specPath, htmlPath);
    const rebuilt = del.status === 0;
    const after = checkSpec(specPath);
    after.checks.push({ name: 'html-rebuilt', ok: rebuilt, detail: rebuilt ? 're-delivered' : `deliver failed: ${del.stderr.trim().split('\n')[0] ?? 'unknown error'}` });
    after.ok = rebuilt && after.checks.every((c) => c.ok);
    after.rebuilt = rebuilt;
    r = after;
  }
  results.push(r);
}

const okCount = results.filter((r) => r.ok).length;
const allOk = okCount === results.length;
const receipt = {
  ok: allOk,
  root: repoRoot,
  archify: archifyDir,
  diagrams: results.length,
  passed: okCount,
  updated: flags.update ? results.filter((r) => r.rebuilt).map((r) => r.spec) : undefined,
  results,
};

if (flags.json) {
  console.log(JSON.stringify(receipt, null, 2));
} else {
  for (const r of results) {
    console.log(`${r.ok ? '✓' : '✗'} ${r.spec}`);
    for (const c of r.checks) {
      console.log(`    ${c.ok ? '·' : '✗'} ${c.name}${c.detail ? ` — ${c.detail}` : ''}`);
    }
  }
  console.log(`\n${okCount}/${results.length} diagrams green (archify: ${path.relative(process.cwd(), archifyDir) || archifyDir})`);
  if (flags.update) console.log(`Re-delivered: ${receipt.updated?.length ?? 0}`);
}

process.exit(allOk ? 0 : 1);
