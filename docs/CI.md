# GitHub Actions IPA build

## Workflow

File: `.github/workflows/build-ipa.yml`

Triggers:

- Manual: **Actions → Build Unsigned IPA → Run workflow**
- Push to `main` (code changes)
- Git tag / release

What it does:

1. Installs **XcodeGen**
2. Generates `ChessStudyCam.xcodeproj` from `project.yml`
3. Builds for `iphoneos` with **CODE_SIGNING_ALLOWED=NO**
4. Zips `Payload/ChessStudyCam.app` → **ChessStudyCam-unsigned.ipa**
5. Uploads artifact (download from the workflow run)

## Download the IPA

1. Open https://github.com/iUnrealCoding/chessai/actions
2. Open the latest **Build Unsigned IPA** run
3. Artifacts → **ChessStudyCam-unsigned-ipa**

## Install on iPhone

The IPA is **unsigned**. Install with tools that sign with **your** Apple ID:

- [Sideloadly](https://sideloadly.io/) (Windows/Mac)
- AltStore / SideStore

Free Apple ID: ~7-day expiry, max 3 sideloaded apps.

## Local build (Mac)

```bash
brew install xcodegen
xcodegen generate
xcodebuild -project ChessStudyCam.xcodeproj -scheme ChessStudyCam \
  -sdk iphoneos -configuration Release \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
```

## Note on App Groups / Broadcast

After Sideloadly signs the app, App Group + Broadcast Extension must match the signed bundle IDs. If broadcast does not appear, open the project in Xcode once with your Team and re-archive, or adjust App Group id after install tools rewrite identifiers.
