# ChessAI — ChessStudyCam (iOS)

Sideloaded iOS app that **reads the screen**, detects a chess board, builds **FEN**, and runs **Stockfish** analysis.

Works with any on-screen board (Chess.com app, browser, other apps). No mode locks in the software — live, bots, friends, study: all the same pipeline. How you use it is your responsibility.

## Features

- Screen capture via **Broadcast Upload Extension**
- Board detection → FEN
- On-device **Stockfish** (add binary — see docs)
- Live analysis UI (best move, eval, depth)
- Open architecture, no in-app feature gates

## Requirements

- Mac + **Xcode 15+**
- iPhone (iOS 16+ recommended)
- Apple ID (free sideload ~7 days, or paid developer account)

## Quick start

1. Clone this repo  
2. Follow **[docs/SETUP.md](docs/SETUP.md)** to create the Xcode project and targets  
3. Set your Team + App Group id  
4. Optional: add `stockfish` arm64 binary (see `ChessStudyCam/Engine/StockfishBridge.md`)  
5. Run on device → start Screen Broadcast → open any chess board  

## Project layout

```
BroadcastExtension/   Screen frame handler
ChessStudyCam/        SwiftUI app + Stockfish bridge
Shared/               FEN models + Vision detector
docs/                 SETUP + details
```

## Disclaimer

Educational / experimental software for understanding screen capture, computer vision, and chess engines on iOS. You are responsible for complying with the terms of any platform you use.
