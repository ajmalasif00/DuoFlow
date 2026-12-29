#!/usr/bin/env node
/*
  Molades Systemizer (SwiftUI) · check-raw-values.mjs
  Finds hardcoded design values in Swift views. Reads only, changes nothing. Node 18+, no packages.

  Usage:
    node check-raw-values.mjs <folder> [--ignore <path part>]...           list every hit, exit 1 if any
    node check-raw-values.mjs <folder> --audit [--ignore <path part>]...   counts per value, for AUDIT.md

  Three kinds of result:
    raw      a value that should be a token (colour, font, spacing, radius, stroke, opacity, motion)
    system   Apple's own roles (.secondary, .caption, materials). Not raw: they adapt by themselves.
    layout   fixed frames and window sizes. Usually fine where they are.
  Only "raw" makes the check fail.

  Skipped: #Preview blocks, comments, *.generated.swift, and lines marked  // token-ok: <reason>
  (on the same line, or alone on the line above).

  It reads line by line, so it can miss a value split over several lines, and it can flag a
  `.red` that is one of your own enum cases. Read the hits, don't trust the count alone.
*/
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join, relative, resolve, basename } from 'node:path';

const args = process.argv.slice(2), ignore = [], dirs = [];
let AUDIT = false;
for (let i = 0; i < args.length; i++) args[i] === '--audit' ? (AUDIT = true) : args[i] === '--ignore' ? ignore.push(args[++i]) : dirs.push(args[i]);
if (!dirs.length || dirs.some((d) => !existsSync(d))) { console.error('Usage: node check-raw-values.mjs <folder> [--audit] [--ignore <path part>]'); process.exit(2); }

const N = '-?\\d*\\.?\\d+', PALETTE = 'red|orange|yellow|green|mint|teal|cyan|blue|indigo|purple|pink|brown|white|black|gray';
const nonZero = (m) => /[1-9]/.test(m);
const RULES = [
  ['raw', 'colour', /\b(?:Color|NSColor|UIColor)\((?:\.sRGB|\.sRGBLinear|\.displayP3|red:|hue:|white:|hex:|srgbRed:|calibratedRed:|deviceRed:|displayP3Red:|calibratedWhite:|#)[^)]*\)?/g],
  ['raw', 'colour', /#colorLiteral\([^)]*\)|#[0-9a-fA-F]{6}(?:[0-9a-fA-F]{2})?\b|\b0x[0-9a-fA-F]{6}(?:[0-9a-fA-F]{2})?\b/g],
  ['raw', 'colour', new RegExp(`(?:\\b(?:Color|NSColor|UIColor))?(?<![\\w)\\]])\\.(?:${PALETTE}|system(?:Red|Orange|Yellow|Green|Mint|Teal|Cyan|Blue|Indigo|Purple|Pink|Brown|Gray))\\b(?!\\s*\\()|\\b(?:Color|NSColor|UIColor)\\.(?:${PALETTE})\\b`, 'g')],
  ['raw', 'font', new RegExp(`\\.system\\(size:\\s*${N}[^)]*\\)`, 'g')],
  ['raw', 'font', /\.custom\("[^)]*\)/g],
  ['raw', 'text spacing', new RegExp(`\\.(?:tracking|kerning|lineSpacing|baselineOffset)\\(\\s*${N}[^)]*\\)`, 'g'), nonZero],
  ['raw', 'spacing', new RegExp(`\\b(?:spacing|horizontalSpacing|verticalSpacing|minLength):\\s*${N}`, 'g'), nonZero],
  ['raw', 'spacing', new RegExp(`\\.padding\\(\\s*(?:(?:\\.\\w+|\\[[^\\]]*\\])\\s*,\\s*)?${N}\\s*\\)`, 'g'), nonZero],
  ['raw', 'spacing', /\bEdgeInsets\([^)]*\d[^)]*\)/g, nonZero],
  ['raw', 'radius', new RegExp(`\\bcornerRadius(?::\\s*|\\(\\s*)${N}`, 'g'), nonZero],
  ['raw', 'stroke', new RegExp(`\\blineWidth:\\s*${N}|\\bdash:\\s*\\[[^\\]]*\\d[^\\]]*\\]`, 'g'), nonZero],
  ['raw', 'shadow', /\.shadow\([^)]*\d[^)]*\)?/g],
  ['raw', 'opacity', new RegExp(`\\.opacity\\(\\s*0?\\.\\d+\\s*\\)`, 'g'), nonZero],
  ['raw', 'motion', new RegExp(`\\b(?:duration|response|dampingFraction|bounce|extraBounce):\\s*${N}`, 'g'), nonZero],
  ['system', 'colour', /(?<![\w)\]])\.(?:primary|secondary|tertiary|quaternary|tint|selection|separator|placeholder|accentColor|background|windowBackground)\b(?!\s*[({:])|\bColor\.(?:primary|secondary|accentColor|clear)\b/g],
  ['system', 'material', /\.(?:ultraThin|thin|regular|thick|ultraThick|bar)Material\b|\.glassEffect\b/g],
  ['system', 'font', /(?<=\.font\()\.(?:largeTitle|title[23]?|headline|subheadline|body|callout|footnote|caption2?)\b/g],
  ['layout', 'frame', new RegExp(`\\b(?:minWidth|idealWidth|maxWidth|minHeight|idealHeight|maxHeight|width|height):\\s*${N}`, 'g'), nonZero],
];

const walk = (d) => readdirSync(d, { withFileTypes: true }).flatMap((e) => {
  const p = join(d, e.name);
  if (e.isDirectory()) return /^(\.build|\.git|build|DerivedData|Pods|Carthage|node_modules)$/.test(e.name) ? [] : walk(p);
  return [p];
});
const all = dirs.flatMap((d) => walk(resolve(d))).filter((f) => !ignore.some((i) => f.includes(i)));
const cwd = process.cwd();

/** Drops // comments, but not the // inside a string such as "https://…". */
function code(line) {
  let inString = false;
  for (let i = 0; i < line.length; i++) {
    if (line[i] === '\\' && inString) i++;
    else if (line[i] === '"') inString = !inString;
    else if (!inString && line[i] === '/' && line[i + 1] === '/') return line.slice(0, i);
  }
  return line;
}
const hits = [];
for (const f of all.filter((x) => x.endsWith('.swift') && !x.endsWith('.generated.swift'))) {
  let preview = null, block = false, allowNext = false;
  readFileSync(f, 'utf8').split('\n').forEach((full, i) => {
    let line = code(full);
    if (block) { const end = line.indexOf('*/'); if (end < 0) return; line = line.slice(end + 2); block = false; }
    line = line.replace(/\/\*.*?\*\//g, ''); const open = line.indexOf('/*'); if (open >= 0) { block = true; line = line.slice(0, open); }
    if (preview === null && /^\s*#Preview\b/.test(line)) preview = { depth: 0, opened: false };
    if (preview) {
      const bare = line.replace(/"(?:\\.|[^"\\])*"/g, '');
      for (const c of bare) { if (c === '{') { preview.depth++; preview.opened = true; } else if (c === '}') preview.depth--; }
      if (preview.opened && preview.depth <= 0) preview = null;
      return;
    }
    const ok = /\/\/\s*token-ok:\s*\S/.test(full);
    if (ok && !line.trim()) { allowNext = true; return; }
    const allowed = ok || allowNext; allowNext = false; if (allowed) return;
    const taken = [];
    for (const [kind, what, re, keep] of RULES) for (const m of line.matchAll(re)) {
      if (keep && !keep(m[0])) continue;
      const a = m.index, b = a + m[0].length;
      if (kind === 'raw' && taken.some(([x, y]) => a < y && b > x)) continue;
      if (kind === 'raw') taken.push([a, b]);
      hits.push({ kind, what, value: m[0].trim().replace(/\s+/g, ' '), file: relative(cwd, f), line: i + 1 });
    }
  });
}

if (!AUDIT) {
  const raw = hits.filter((h) => h.kind === 'raw');
  for (const h of raw) console.log(`${h.file}:${h.line}  ${h.what}  ${h.value}`);
  const n = (k) => hits.filter((h) => h.kind === k).length;
  console.log(`\n${raw.length} raw value(s). Not counted: ${n('system')} system role(s), ${n('layout')} layout size(s).`);
  process.exit(raw.length ? 1 : 0);
}

/* ---------- audit ---------- */
for (const kind of ['raw', 'system', 'layout']) {
  console.log(`\n## ${kind}`);
  const what = [...new Set(hits.filter((h) => h.kind === kind).map((h) => h.what))];
  for (const w of what) {
    const by = new Map();
    for (const h of hits.filter((x) => x.kind === kind && x.what === w)) { const e = by.get(h.value) || { n: 0, files: new Set() }; e.n++; e.files.add(basename(h.file)); by.set(h.value, e); }
    console.log(`\n### ${w} (${by.size} unique)\n| Value | Uses | Files |\n|---|---|---|`);
    for (const [v, e] of [...by].sort((a, b) => b[1].n - a[1].n)) console.log(`| \`${v.replaceAll('|', '\\|')}\` | ${e.n} | ${[...e.files].slice(0, 4).join(', ')}${e.files.size > 4 ? ` +${e.files.size - 4}` : ''} |`);
  }
}
const byte = (c) => { const s = String(c); const v = s.startsWith('0x') ? parseInt(s, 16) : s.includes('.') ? Math.round(+s * 255) : +s; return Math.max(0, Math.min(255, v)).toString(16).padStart(2, '0'); };
const sets = all.filter((f) => /\.colorset[\\/]Contents\.json$/.test(f));
if (sets.length) {
  console.log(`\n## colour assets (${sets.length})\n| Asset | Appearance | Value | Space |\n|---|---|---|---|`);
  for (const f of sets) {
    const name = f.replace(/^.*\.xcassets[\\/]/, '').replace(/\.colorset[\\/]Contents\.json$/, '');
    for (const c of JSON.parse(readFileSync(f, 'utf8')).colors || []) {
      const x = c.color?.components, a = (c.appearances || []).map((v) => v.value).join(' + ') || 'any';
      const value = !c.color ? 'not set' : !x ? `system: ${c.color.reference || '?'}` : 'white' in x ? `white ${x.white}` : `#${byte(x.red)}${byte(x.green)}${byte(x.blue)}${+x.alpha < 1 ? ` at ${Math.round(x.alpha * 100)}%` : ''}`;
      console.log(`| ${name} | ${a} | ${value} | ${c.color?.['color-space'] || ''} |`);
    }
  }
}
