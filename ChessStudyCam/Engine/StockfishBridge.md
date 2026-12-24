# Engine: open-source Stockfish on iOS

## Recommended: StockfishKit (SPM)

```
https://github.com/varton86/StockfishKit.git
```

In Xcode: **File → Add Package Dependencies…** → paste URL → add product to **ChessStudyCam** target.

Then wire the kit’s public API inside `StockfishEngine.swift` (`#if canImport(StockfishKit)` block). Check the package README for the exact async method names for your version (e.g. `analyze(fen:depth:)`).

## Alternatives (open source)

| Package | Notes |
|---------|--------|
| [StockfishEmbedded](https://github.com/Trickfest/StockfishEmbedded) | In-process SFEngine, **GPL-3.0** |
| [lucid-engine](https://github.com/CarlosDanielDev/lucid-engine) | Swift + Stockfish analysis helpers |
| Bundled `stockfish` binary | Copy arm64 binary into app resources; `Process`-based UCI |

## GPL note

Official Stockfish is **GPL**. Distributing an app that links it generally requires offering corresponding source and complying with GPL terms.
