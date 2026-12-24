# ChessAI Lab

Educational browser extension that demonstrates **live chess-board reading**, **in-page Stockfish analysis**, **move highlights**, and an **evaluation bar** on Chess.com board pages.

Functional goal: the same workflow as learning projects such as [chesscheat-pro](https://github.com/ferdianhafid/chesscheat-pro) — open a board → **Start Analysis** → see a suggested move and highlights.

## Disclaimer (required)

This project is for **learning, experimenting, and understanding** how browser extensions, board detection, and chess engines work together.

**Do not use it in rated or competitive games.** That violates fair-play rules on Chess.com and similar sites. Use it for study positions, casual learning, and extension/engine education only.

## Features

- Floating analysis panel (draggable)
- Live board placement reading from Chess.com DOM
- Stockfish-powered move suggestions (adjustable depth)
- Square highlights for the suggested move
- Evaluation bar (White’s point of view)
- Orientation detection (white / black)
- Start / stop analysis

## Install (Chrome / Edge)

```bash
git clone https://github.com/iUnrealCoding/chessai.git
cd chessai
npm install
npm run vendor:stockfish   # copies a local Stockfish worker when available
```

1. Open `chrome://extensions` (or Edge equivalent)
2. Enable **Developer mode**
3. **Load unpacked** → select this project folder
4. Open a Chess.com board page
5. Use the **ChessAI Lab** panel → **Start Analysis**

If the bundled worker is missing, the extension falls back to Chess.com’s own Stockfish worker path when present (same idea as chesscheat-pro). Prefer the bundled worker for reliability.

### Firefox

`about:debugging` → This Firefox → Load Temporary Add-on → select `manifest.json`.

## How it works (learning notes)

1. A content script injects a panel on Chess.com pages.
2. Piece nodes under `wc-chess-board` are read into a FEN placement string.
3. A Web Worker runs Stockfish (`go depth N`).
4. `bestmove` updates the panel and draws highlight overlays.
5. A short poll detects placement changes and re-analyzes.

## Safari / iPhone (unsigned)

Safari Web Extensions on iOS need a separate packaging pass (Xcode / Safari Web Extension Converter) and **re-signing** for device install. Unsigned IPAs are not installable as-is. A Safari-specific package can be added in a later iteration; desktop Chrome is the supported path for v1.0.

## Humanization (later)

Stockfish shows strong computer moves. A later path can add **human-style** models (e.g. Maia-range play) for training that looks more like a human opponent — better for learning than only “best engine move.”

## Credits

Architecture and UX patterns inspired by open educational projects including [ferdianhafid/chesscheat-pro](https://github.com/ferdianhafid/chesscheat-pro) (learning project with an explicit fair-play disclaimer).

## License

MIT — see `LICENSE`.
