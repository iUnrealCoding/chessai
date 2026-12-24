# ChessAI Lab on iPhone (Safari Web Extension)

## What “unsigned” means on iOS

Apple does **not** allow installing a completely unsigned IPA on a normal iPhone.

| Method | Signing | Notes |
|--------|---------|--------|
| **Xcode + free Apple ID** | Personal Team (free) | Best for development. App expires ~7 days, then re-run from Xcode. |
| **AltStore / Sideloadly** | Re-signs with your Apple ID | Export IPA from Xcode, install via tool. Still signed, not zero-signature. |
| **App Store** | Apple distribution | Public release; needs paid developer account + review. |
| **True unsigned IPA** | None | **Will not install** on non-jailbroken devices. |

This repo prepares the **Safari Web Extension + iOS container app** path. You finish the last step on a **Mac with Xcode**.

## Prerequisites

- Mac with **Xcode** (current stable)
- Free **Apple ID** added in Xcode → Settings → Accounts
- iPhone on iOS 15+ (Safari Web Extensions)
- USB cable or wireless debugging for the device

## Build steps

### 1. Prepare the extension folder (any machine)

```bash
git clone https://github.com/iUnrealCoding/chessai.git
cd chessai
npm install
npm run vendor:stockfish   # optional but recommended
npm run prepare:safari
```

Output: `dist/safari/`

### 2. Convert to an Xcode iOS project (Mac only)

```bash
xcrun safari-web-extension-converter ./dist/safari \
  --app-name "ChessAI Lab" \
  --bundle-identifier com.iunrealcoding.chessailab \
  --force \
  --ios-only
```

Open the generated `.xcodeproj`.

### 3. Sign with your free Apple ID

1. Select the **iOS app** target (not only the extension).
2. Signing & Capabilities → **Automatically manage signing**
3. Team → your Personal Team (free Apple ID)
4. If the bundle id is taken, change it to something unique, e.g. `com.yourname.chessailab`

### 4. Install on iPhone

1. Connect the iPhone → trust the computer
2. Scheme: iOS app + your device
3. **Product → Run**
4. On the iPhone: Settings → General → VPN & Device Management → trust the developer certificate

### 5. Enable the Safari extension

1. Settings → Apps → Safari → **Extensions**
2. Enable **ChessAI Lab**
3. Allow on `chess.com` when prompted
4. Open Safari → chess.com board → panel should appear

## Export an IPA for AltStore / Sideloadly

In Xcode:

1. Product → Archive (or distribute ad hoc / development)
2. Export the IPA
3. Install with AltStore or Sideloadly (they re-sign with your Apple ID)

That IPA is **still signed** by the tool. It is the practical “sideload / no App Store” path.

## Limits on iPhone

- Stockfish WASM is heavier on mobile; keep depth low (≤ 12–15)
- Content scripts only run when the extension is enabled for that site
- Safari may suspend background work more aggressively than Chrome
- Chess.com layout changes can break board reading (same as desktop)

## Fair play

Learning / study only. **Do not use in rated or competitive games.**

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Extension missing in Safari | Run the containing app once; enable under Safari → Extensions |
| “Untrusted developer” | Settings → General → VPN & Device Management → Trust |
| No panel on chess.com | Grant site permission; refresh the page |
| Stockfish fails | Bundle `scripts/stockfish.js` before `prepare:safari`; lower depth |
| Signing error | Unique bundle id; Personal Team selected on **app** target |

## GitHub Actions (automated Mac build)

On every push to `main` (and via **Actions → iOS Safari Extension → Run workflow**), a **macOS** runner:

1. Builds `dist/safari`
2. Runs `safari-web-extension-converter`
3. Builds for **iOS Simulator** (no device signing)
4. Uploads artifacts:
   - `chessai-safari-webextension.zip`
   - `chessai-safari-xcode.zip`

Download the artifact from the workflow run, open the Xcode project on your Mac, sign with your Apple ID, and install on your iPhone.

CI **cannot** sign for your personal device without your certificates stored as GitHub secrets.
