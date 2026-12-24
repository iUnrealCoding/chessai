# Adding Stockfish to ChessStudyCam

`StockfishEngine.swift` looks for a binary named `stockfish` in the app bundle.

## Options

### A. Prebuilt iOS binary
1. Obtain or compile Stockfish for `arm64-apple-ios`.
2. Add the file to the Xcode project.
3. Target membership: **ChessStudyCam**
4. Build Phases → Copy Bundle Resources → ensure it is listed.
5. `chmod +x stockfish` if needed.

### B. Compile from source (Mac)
```bash
git clone https://github.com/official-stockfish/Stockfish.git
cd Stockfish/src
# Cross-compile for iOS (advanced) or use a static library wrapper.
```

### C. Swift package / static lib
Integrate an iOS Stockfish port as a library and call via a C bridge instead of `Process`.

## Without Stockfish
The app still shows **FEN** from screen detection. Analysis line shows "—" until a binary is present.
