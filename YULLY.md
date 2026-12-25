# YULLY iOS

YULLY's iOS build of the executor source from
<https://github.com/backup-bdg-5/executor>.

## Repositories

- Build repository (public): <https://github.com/8516171551/YULLY-iOS>
- Upstream baseline: <https://github.com/backup-bdg-5/executor>, `main`
- Imported commit: `2e601e384fc68132e5ab836a322b90d343e3ddbd` (2025-04-30)
- Local remotes: `origin` = upstream, `yully` = YULLY build repo

## Cloud build — working

The old macOS workflow was unused and referenced missing files. It is replaced
by `.github/workflows/build.yml`, which runs on a free **ubuntu-latest** runner
(the macOS runners were starved) and cross-compiles the arm64 iOS dylib with
clang + the open-source Theos iPhoneOS16.5.sdk.

Latest verified run:
<https://github.com/8516171551/YULLY-iOS/actions/runs/51827832793>

Latest artifact release:
<https://github.com/8516171551/YULLY-iOS/releases/tag/ios-build-v0.1.0>

The workflow fails unless:

- the output is an arm64 Mach-O dylib (`tests/verify_macho.py`);
- `ExecuteScript`, `luaopen_mylibrary`, `dylib_initializer` and
  `dylib_finalizer` are present in the global symbol table;
- the artifact upload succeeds.

Verified artifact: `libmylibrary.dylib`, 660200 bytes, SHA-256
`676e054fbb23afe9243b1f480f587fe7e2e75a24f5d4c21629bcfe6ba297f1f4`.

Every push to `main` rebuilds it. Manual rebuild:

```bash
gh workflow run build.yml --repo 8516171551/YULLY-iOS --ref main
gh run list --repo 8516171551/YULLY-iOS --limit 1
```

## Fixes required to make upstream compile

- Restored the missing `LBC_*` bytecode constants in `VM/src/Luau/Bytecode.h`.
- Restored `LUAU_DYNAMIC_FASTFLAGVARIABLE`, `DFFlag` and `LUAU_FALLTHROUGH` in
  `VM/src/Luau/Common.h`.
- Switched to SDK Objective-C headers instead of the obsolete vendored stubs.
- Added `-stdlib=libc++`, target triple, SDK include paths and lld linking.
- Removed a stray empty `-I` that made clang try to link every C++ compile.
- Made duplicated header definitions inline and excluded duplicate entrypoints.
- Added a `DobbyHook` stub for `USE_DOBBY=0`.
- Removed upstream `Priv/Games.p12`, provisioning profile and unrelated IPA
  signing workflows from the YULLY fork.

## Test limits — read this

This is **build-verified, not device-verified**. CI compiles and links the
arm64 dylib, validates its Mach-O header and checks exported symbols. No
iOS device or Simulator has loaded it yet.

The build uses `USE_DOBBY=0` and `ENABLE_AI_FEATURES=0`:

- `DobbyHook` is a link stub returning `-1`; on-device hooking and the
  anti-detection bypass are **not active** in this artifact.
- AI features are not compiled.
- The upstream project has no `.xcodeproj`, IPA wrapper, entitlements or
  installer. Its README claims an app and a JIT backend, but only the dylib
  target builds today.

A real iPhone runtime test still needs an injection/loading path (jailbroken
device or a tailored dylib loader/unsigned IPA) and a Roblox iOS build. Do not
treat this dylib as a finished consumer executor yet.

## Updating

Upstream work is merged into the YULLY commits:

```powershell
git fetch origin
git merge --no-edit origin/main
git push yully main
```

`sync-upstream.ps1` checks for tracked local edits, fetches `origin` and runs
the merge. On Windows with script policy disabled:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\sync-upstream.ps1
```
