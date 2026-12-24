# ChessAI Lab

Educational browser extension: **live Chess.com board reading**, **Stockfish analysis**, **move highlights**, and an **evaluation bar**.

Same workflow as learning projects such as [chesscheat-pro](https://github.com/ferdianhafid/chesscheat-pro): open a board → **Start Analysis** → see a suggestion and highlights.

## Disclaimer

For **learning and experimenting** only. **Do not use in rated or competitive games.** Respect platform fair-play rules.

## Features

- Floating draggable analysis panel
- Live board → FEN from Chess.com DOM
- Stockfish move suggestions (adjustable depth)
- Square highlights + eval bar
- Orientation detection
- Chrome / Edge / Firefox
- **Safari iPhone path** (Xcode packaging — see [IOS.md](IOS.md))

## Install (Chrome / Edge)

```bash
git clone https://github.com/iUnrealCoding/chessai.git
cd chessai
npm install
npm run vendor:stockfish
```

1. `chrome://extensions` → Developer mode → **Load unpacked** → this folder  
2. Open a Chess.com board → use the **ChessAI Lab** panel  

## iPhone (Safari Web Extension)

iOS cannot install a truly **unsigned** IPA. Practical options:

1. **Xcode + free Apple ID** (7-day development install)  
2. **AltStore / Sideloadly** (re-signs an exported IPA)

```bash
npm run prepare:safari
# On a Mac with Xcode:
xcrun safari-web-extension-converter ./dist/safari \
  --app-name "ChessAI Lab" \
  --bundle-identifier com.iunrealcoding.chessailab \
  --force --ios-only
```

Full steps, signing, enabling the extension, and troubleshooting: **[IOS.md](IOS.md)**.

## How it works

1. Content script injects the panel on Chess.com  
2. Pieces under `wc-chess-board` → FEN placement  
3. Stockfish worker (`go depth N`)  
4. `bestmove` → panel + highlights  
5. Poll detects moves and re-analyzes  

## Humanization (later)

Stockfish = strong computer lines. A future path can add human-style models (e.g. Maia-range) for more realistic training.

## Credits

Architecture inspired by educational open projects including [ferdianhafid/chesscheat-pro](https://github.com/ferdianhafid/chesscheat-pro).

## License

MIT — see `LICENSE`.
