# YULLY iOS — upstream import

This folder is YULLY's copy of the iOS executor source from
<https://github.com/backup-bdg-5/executor>.

## Baseline

- Upstream branch: `main`
- Imported commit: `2e601e384fc68132e5ab836a322b90d343e3ddbd`
- Upstream last commit: 2025-04-30 (no newer commits, tags or releases)
- Synced: 2026-12-25 — `git pull --ff-only` returned `Already up to date`
- This is a source snapshot, not a published IPA. No releases exist upstream.

## Build status

**Not built or device-tested.** This PC is Windows and has no macOS/Xcode iOS
toolchain, so an iOS dylib/app cannot be compiled or signed here. The imported
upstream tree also has concrete blockers before it can be called a working
executor:

- `.github/workflows/ios-app-build.yml` expects `JITEnabler.xcodeproj` and
  `build-ios.sh`; neither exists in the repository.
- `.github/workflows/build.yml` builds a dylib through `Makefile`, not an IPA.
  The Makefile and `build_improved.sh` hardcode the Xcode 16.2 / iOS 18.2 SDK
  paths, and need a macOS runner plus Dobby.
- No `.xcodeproj`, `.xcworkspace`, app target, provisioning setup or install
  path is tracked. `README.md` describes intended features but has no working
  build or install instructions.
- `Priv/Games.p12` and `Priv/games.mobileprovision` are upstream signing
  material. YULLY does not use, validate or redistribute them.
- The upstream workflows include unrelated IPA-signing jobs; they are not part
  of a YULLY iOS build.

No YULLY UI/branding changes have been made to the iOS native source yet.
Doing that without a compiler and an on-device run would leave the result
unverified.

## Update the checkout

From this folder:

```powershell
git pull --ff-only
```

Or run `./sync-upstream.ps1` to check for tracked local edits, fetch `main` and
fast-forward. Re-check `git log -1` after every pull; the upstream repository
had stopped moving at the baseline above.

On a Windows machine with script execution disabled, run it explicitly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\sync-upstream.ps1
```

## What a real iOS update needs

1. A macOS machine with Xcode and an arm64 iOS SDK.
2. A reproducible target: either the missing Xcode app project, or turn the
   Makefile dylib into a documented tweak/dylib injection package.
3. A concrete install path (jailbroken device, TrollStore, or a properly signed
   app with the JIT backend) and a test Roblox build.
4. Compile, install and run a smoke script on device before rebranding the UI
   or advertising it on the YULLY site.
