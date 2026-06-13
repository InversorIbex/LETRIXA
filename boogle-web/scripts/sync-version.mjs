#!/usr/bin/env node
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const repoRoot = resolve(here, '..', '..');
const pubspecPath = resolve(repoRoot, 'boogle-app', 'pubspec.yaml');
const outPath = resolve(here, '..', 'public', 'version.json');

let pubspec;
try {
  pubspec = readFileSync(pubspecPath, 'utf8');
} catch (err) {
  // No bloqueamos el build: si no se puede leer pubspec (p. ej. en Vercel sin
  // "Include source files outside of the Root Directory"), conservamos el
  // public/version.json que ya está commiteado en el repo y seguimos.
  console.warn(
    `[sync-version] WARN: no se pudo leer ${pubspecPath}; se usa el public/version.json commiteado.\n` +
    `Para regenerarlo automáticamente en Vercel, activa "Include source files outside of the Root Directory".\n` +
    `Detalle: ${err.message}`
  );
  process.exit(0);
}

const match = pubspec.match(/^version:\s*([0-9]+\.[0-9]+\.[0-9]+)(?:\+([0-9]+))?\s*$/m);
if (!match) {
  console.error('[sync-version] ERROR: no se encontró una línea "version: X.Y.Z+N" en pubspec.yaml');
  process.exit(1);
}

// Incluimos el build (versionCode) para que la app detecte también subidas que
// solo cambian el build. El comparador de version_check_service usa 4 partes.
const version = match[2] ? `${match[1]}+${match[2]}` : match[1];
const updatedAt = new Date().toISOString().slice(0, 10);

mkdirSync(dirname(outPath), { recursive: true });
writeFileSync(
  outPath,
  JSON.stringify({ version, updated_at: updatedAt }, null, 2) + '\n',
  'utf8',
);

console.log(`[sync-version] public/version.json -> { version: "${version}", updated_at: "${updatedAt}" }`);
