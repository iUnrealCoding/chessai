# ChessAI — ChessStudyCam (iOS)

Open-source **screen-reading** chess study app for iPhone.

Captures the screen (ReplayKit broadcast), detects a board → **FEN**, runs **Stockfish** (via [StockfishKit](https://github.com/varton86/StockfishKit) or a bundled binary), shows best move + eval.

Works with **any** on-screen board and mode (live, friends, bots, study). No in-app mode locks. How you use it is your responsibility.

## Repo status

| Item | Status |
|------|--------|
| Screen capture extension | Source ready |
| Board → FEN heuristics | Source ready |
| Analysis UI | Source ready |
| Stockfish integration | Code + SPM instructions ready |
| Signed / unsigned IPA | **Must be built on your Mac** (see below) |

This environment cannot compile iOS binaries. **You build once**, then sideload with your Apple ID.

## Docs

- **[docs/SETUP.md](docs/SETUP.md)** — create Xcode project, App Group, targets
- **[docs/SIDELOAD.md](docs/SIDELOAD.md)** — Sideloadly / AltStore / free Apple ID limits
- **[ChessStudyCam/Engine/StockfishBridge.md](ChessStudyCam/Engine/StockfishBridge.md)** — engine packages

## Quick path

1. Mac + Xcode → follow SETUP.md  
2. Add SPM: `https://github.com/varton86/StockfishKit.git`  
3. Run on device **or** Archive IPA → [Sideloadly](https://sideloadly.io/)  
4. Start Screen Broadcast → open chess app → read analysis in ChessStudyCam  

## Why not a pre-made “unsigned IPA”?

Stock iOS **rejects** apps with no signature. Free sideload = **your** Apple ID signs the app (~7 days). That is the standard open path used by AltStore/Sideloadly. Jailbreak-only “unsigned forever” is out of scope here.

## License / third party

- App source in this repo: use as you wish for personal builds.
- Stockfish / StockfishKit: respect **their** licenses (Stockfish is GPL).
