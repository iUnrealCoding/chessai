# Xcode project setup (create once on your Mac)

This repo ships **source files**. You create the Xcode project once, then add these files.

## 1. New project

1. Xcode → File → New → Project → **App**
2. Product Name: `ChessStudyCam`
3. Interface: **SwiftUI**, Language: **Swift**
4. Bundle Identifier: `com.yourname.ChessStudyCam`
5. Save folder: this repository root (or merge files in).

## 2. Add Broadcast Upload Extension

1. File → New → Target → **Broadcast Upload Extension**
2. Name: `BroadcastExtension`
3. Include UI: **No** (optional; can add later)
4. Activate scheme when asked.

## 3. App Groups (share data app ↔ extension)

1. Signing & Capabilities on **both** targets → **+ Capability** → **App Groups**
2. Create: `group.com.yourname.ChessStudyCam`
3. Enable the same group on both targets.
4. Update `StudyCamShared.appGroupId` in `Shared/Models/ChessTypes.swift` to match.

## 4. Add source files

Drag into the project (check target membership):

| File | Target(s) |
|------|-----------|
| `Shared/Models/ChessTypes.swift` | App + Extension |
| `Shared/Vision/BoardDetector.swift` | App + Extension |
| `Shared/Vision/PieceClassifier.swift` | App + Extension |
| `ChessStudyCam/Services/AnalysisStore.swift` | App |
| `ChessStudyCam/Services/StockfishEngine.swift` | App |
| `ChessStudyCam/Views/ContentView.swift` | App |
| `ChessStudyCam/ChessStudyCamApp.swift` | App |
| `BroadcastExtension/SampleHandler.swift` | Extension |

## 5. Info.plist notes

**BroadcastExtension**

- Principal class / RPBroadcastSampleHandler subclass: `SampleHandler`

## 6. Run order

1. Build & run **ChessStudyCam** on device.
2. Open Control Center → Screen Recording → long-press → select **ChessStudyCam** broadcast extension → Start.
3. Switch to Chess.com (or any board on screen).
4. Open ChessStudyCam again to see FEN / best move.

## 7. Archive IPA (optional)

Product → Archive → Distribute App → Ad Hoc / Development → save IPA → install via Finder, AltStore, or Sideloadly.
