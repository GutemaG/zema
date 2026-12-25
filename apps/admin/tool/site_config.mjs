// Writes the backend's address and public (anon) key for the public pages, from
// the same file the admin site is built with. Usage: node site_config.mjs <file>
import { readFileSync, writeFileSync } from 'node:fs';

const config = JSON.parse(readFileSync(process.argv[2], 'utf8'));
const backend = { url: config.ZEMA_BACKEND_URL, key: config.ZEMA_BACKEND_KEY };
if (!backend.url || !backend.key) throw new Error('The backend URL or key is missing.');
writeFileSync(
  new URL('../site/config.generated.js', import.meta.url),
  `export const backend = ${JSON.stringify(backend)};\n`,
);
