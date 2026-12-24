# Sideload ChessStudyCam (no App Store)

## Important truth about “unsigned”

On a normal (non-jailbroken) iPhone, **every app must be signed** with *some* certificate:

| Method | Who signs | How long it lasts |
|--------|-----------|-------------------|
| Free Apple ID + Xcode / Sideloadly / AltStore | **Your** Apple ID | **~7 days**, then refresh |
| Paid Apple Developer ($99/yr) | Your team | **~1 year** |
| Truly unsigned (no cert) | Nobody | **Will not open** on stock iOS |

So “unsigned IPA ready to install” is not possible on stock iOS. What people mean is: **sideload with your own free Apple ID** (no App Store, no $99 required).

This repo is **source**. You (or a Mac) must **build** once, then install with Sideloadly/AltStore/Xcode.

---

## Path A — Mac with Xcode (best)

1. Install Xcode from the Mac App Store.
2. Clone: `git clone https://github.com/iUnrealCoding/chessai.git`
3. Follow **[SETUP.md](SETUP.md)** (App + Broadcast Extension + App Group).
4. Add package: **File → Add Package Dependencies** →  
   `https://github.com/varton86/StockfishKit.git` (from 0.1.1)
5. Select your **Team** (personal Apple ID is fine).
6. Plug in iPhone → enable **Developer Mode** (Settings → Privacy & Security).
7. Run (⌘R). Trust the developer on the phone if asked.

**Refresh every ~7 days** (free team): open Xcode and Run again, or re-archive.

### Optional IPA for Sideloadly

Product → Archive → Distribute App → **Development** or **Ad Hoc** → export `.ipa` → open in [Sideloadly](https://sideloadly.io/).

---

## Path B — Windows / Mac with Sideloadly

1. Someone builds the `.ipa` on a Mac (Path A archive step).
2. Download [Sideloadly](https://sideloadly.io/).
3. Connect iPhone (Trust computer).
4. Drop the IPA → enter **your Apple ID** → Start.
5. On iPhone: Settings → General → VPN & Device Management → Trust.

Limits (free Apple ID): **3 apps**, **7-day** expiry, **10 App IDs / week**.  
Broadcast Extension uses an extra App ID — counts toward the limit.

---

## Path C — AltStore / SideStore

Same IPA as above. Install AltServer/SideStore, then install the IPA and refresh over Wi‑Fi per their docs.

---

## After install — use the app

1. Open **ChessStudyCam**.
2. Control Center → **Screen Recording** → long-press → choose **ChessStudyCam** extension → Start.
3. Switch to Chess.com (or any chess app) — any mode (live, friend, bot).
4. Return to ChessStudyCam for FEN + engine move.

---

## Open-source stack used

| Piece | Source |
|-------|--------|
| Screen frames | Apple ReplayKit (system) |
| Board heuristics | This repo (`BoardDetector`) |
| Engine | [StockfishKit](https://github.com/varton86/StockfishKit) (vendors official Stockfish) |
| Alternatives | [StockfishEmbedded](https://github.com/Trickfest/StockfishEmbedded) (GPL), [lucid-engine](https://github.com/CarlosDanielDev/lucid-engine) |

Stockfish is GPL-licensed; if you distribute a binary that links it, comply with GPL (source offer, etc.).
