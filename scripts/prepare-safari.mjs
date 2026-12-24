/**
 * Prepare a Safari Web Extension folder for:
 *   xcrun safari-web-extension-converter ./dist/safari --app-name "ChessAI Lab" --bundle-identifier com.iunrealcoding.chessailab --force --ios-only
 *
 * Run on any OS. The converter + Xcode step must run on a Mac.
 */
import { cp, mkdir, rm, writeFile } from "node:fs/promises";
import { resolve, join } from "node:path";
import { existsSync } from "node:fs";

const root = resolve(".");
const out = resolve("dist/safari");

await rm(out, { recursive: true, force: true });
await mkdir(join(out, "scripts"), { recursive: true });

const manifestSrc = existsSync(resolve("safari/manifest.json"))
  ? resolve("safari/manifest.json")
  : resolve("manifest.json");
await cp(manifestSrc, join(out, "manifest.json"));
await cp(resolve("scripts/main.js"), join(out, "scripts/main.js"));

for (const name of ["icon.png", "icon-128.png", "icons/icon128.png"]) {
  const p = resolve(name);
  if (existsSync(p)) {
    await cp(p, join(out, "icon.png"));
    break;
  }
}

for (const name of ["scripts/stockfish.js", "scripts/stockfish.wasm"]) {
  const p = resolve(name);
  if (existsSync(p)) await cp(p, join(out, name));
}

await writeFile(
  join(out, "README-SAFARI.txt"),
  `ChessAI Lab — Safari package
==============================
1) On a Mac with Xcode installed, run:

   xcrun safari-web-extension-converter ./dist/safari \\
     --app-name "ChessAI Lab" \\
     --bundle-identifier com.iunrealcoding.chessailab \\
     --force \\
     --ios-only

2) Open the generated Xcode project.
3) Select the iOS app scheme → your iPhone or Simulator → Run.
4) Enable: Settings → Apps → Safari → Extensions → ChessAI Lab → Allow

See IOS.md. Learning only — not for rated games.
`
);

console.log("Safari package ready at dist/safari");
console.log(
  'Next (Mac + Xcode): xcrun safari-web-extension-converter ./dist/safari --app-name "ChessAI Lab" --bundle-identifier com.iunrealcoding.chessailab --force --ios-only'
);
