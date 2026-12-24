import { copyFile, mkdir, access } from "node:fs/promises";
import { resolve } from "node:path";

const root = resolve("node_modules/stockfish");
const destDir = resolve("scripts");
await mkdir(destDir, { recursive: true });

const candidates = [
  ["src/stockfish-16.0.js", "stockfish.js"],
  ["bin/stockfish.js", "stockfish.js"],
  ["stockfish.js", "stockfish.js"]
];

let copied = false;
for (const [rel, out] of candidates) {
  const src = resolve(root, rel);
  try {
    await access(src);
    await copyFile(src, resolve(destDir, out));
    console.log("Copied", rel, "-> scripts/" + out);
    copied = true;
    break;
  } catch {}
}

if (!copied) {
  console.warn("Could not find a stockfish.js build under node_modules/stockfish.");
  console.warn("On Chess.com the extension will try the site's bundled Stockfish worker as a fallback (same approach as chesscheat-pro).");
}
