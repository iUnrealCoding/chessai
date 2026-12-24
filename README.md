# ChessAI — ChessStudyCam (iOS)

Open-source screen-reading chess study app for iPhone.

- Screen capture (Broadcast Extension)
- Board → FEN
- Stockfish-ready analysis UI
- **GitHub Actions** builds an **unsigned IPA** for Sideloadly / AltStore

## Get the IPA (no local Mac required for compile)

1. Go to **[Actions](https://github.com/iUnrealCoding/chessai/actions)**
2. **Build Unsigned IPA** → **Run workflow**
3. When finished, download artifact **ChessStudyCam-unsigned-ipa**
4. Install with **[Sideloadly](https://sideloadly.io/)** + your free Apple ID

Details: **[docs/CI.md](docs/CI.md)** · **[docs/SIDELOAD.md](docs/SIDELOAD.md)**

## Project layout

| Path | Role |
|------|------|
| `project.yml` | XcodeGen project (app + broadcast extension) |
| `ChessStudyCam/` | SwiftUI app |
| `BroadcastExtension/` | Screen sample handler |
| `Shared/` | FEN + vision |
| `.github/workflows/build-ipa.yml` | CI IPA build |

## Local Xcode

```bash
brew install xcodegen && xcodegen generate
open ChessStudyCam.xcodeproj
```

See **[docs/SETUP.md](docs/SETUP.md)**.

## Responsibility

Open tool — no mode locks. Platform rules are yours to follow.
