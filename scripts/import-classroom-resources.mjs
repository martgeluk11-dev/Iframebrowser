import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";

const here = dirname(fileURLToPath(import.meta.url));
const games = JSON.parse(await readFile(resolve(here, "../database/classroom-resources-import.json"), "utf8"));
const base = process.env.PLAYFIELD_API_URL?.replace(/\\/$/, "");
const key = process.env.PLAYFIELD_ADMIN_API_KEY;
if (!base || !key) {
  console.error("Set PLAYFIELD_API_URL and PLAYFIELD_ADMIN_API_KEY before running this importer.");
  process.exit(1);
}
const headers = { accept: "application/json", authorization: `Bearer ${key}`, "content-type": "application/json" };
const existing = new Set();
for (let page = 1; ; page++) {
  const response = await fetch(`${base}/api/games?limit=60&page=${page}&sort=title`, { headers: { accept: "application/json" } });
  if (!response.ok) throw new Error(`Could not read existing catalog: HTTP ${response.status}`);
  const result = await response.json();
  for (const game of result.data || []) existing.add(game.slug);
  if (!result.pagination?.hasMore) break;
}
let added = 0, skipped = 0, failed = 0;
for (const game of games) {
  if (existing.has(game.slug)) { skipped++; continue; }
  try {
    const response = await fetch(`${base}/api/games`, { method: "POST", headers, body: JSON.stringify(game) });
    if (response.status === 409) { skipped++; continue; }
    if (!response.ok) throw new Error(`HTTP ${response.status}: ${(await response.text()).slice(0, 240)}`);
    added++;
    console.log(`Added: ${game.title}`);
  } catch (error) {
    failed++;
    console.error(`Failed: ${game.title}: ${error.message}`);
  }
}
console.log(`\\nImport complete: ${added} added, ${skipped} already present, ${failed} failed.`);
console.log("All imported entries remain catalog-only until their embeds are verified.");
if (failed) process.exitCode = 1;
