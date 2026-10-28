# UE4SS for Far Far West — Runtime Lua Scripting / Modding Framework (UE 5.8)

A ready-to-use UE4SS (experimental) build configured specifically for **Far Far West** on Steam — updated for the **Frostburn** update, which moved the game from Unreal Engine 5.7 to **Unreal Engine 5.8**.

It is a modding enabler / scripting framework, not a content mod: no gameplay mods are included or enabled by default. Install it once, then drop Lua mods into the UE4SS mods folder to start scripting.

UE4SS upstream: https://github.com/UE4SS-RE/RE-UE4SS

---

## What's new in this update (Frostburn / UE 5.8)

- **Fixes "stuck at `Waiting for object construction...`"** after the Frostburn update.
  Frostburn upgraded the game to UE 5.8, which reorganised the engine's global object
  array (`GUObjectArray`). The previous UE4SS build only knew the 5.7 layout, read the
  object count from the wrong place and waited forever.
- Rebased on UE4SS experimental **v3.0.1-1183 (`cdbc0b66`)**, which adds UE 5.8 support.
- Engine version is now **auto-detected** (the old package forced 5.7 in `UE4SS-settings.ini`).
- New custom signature **`ProcessLocalScriptFunction.lua`** — without it UE4SS hooks the
  wrong function on this exe and the game crashes ("Fatal Error! Crashdump written to ...")
  right after mods load.
- Kept the performance-tuned defaults from the launch release (heavy debug mods and
  hot-path hooks off, debug console window off).

---

## What this does

UE4SS provides a runtime modding environment for Unreal Engine games:

- **In-game console** — press `~` / `^` / `F9` / `F10` (provided by `ConsoleEnablerMod`)
- **Lua mod support** — drop mods into `ue4ss/Mods/`
- **Blueprint mod loading** — via `BPModLoaderMod`
- **Cheat Manager / Console Commands** — enabled by default
- **Live View / UObject inspector / Kismet Debugger** — available in the developer build (`zDEV-...`)

This release is performance-tuned: heavy debug mods (KismetDebugger, EventViewer, LineTrace) and hot-path hooks (ActorTick / UObjectProcessEvent / GameViewportClientTick / UStructLink) are disabled by default to avoid stutter. Re-enable in `mods.txt` or `UE4SS-settings.ini` if you actually need them.

---

## Why this is needed for Far Far West

UE4SS finds engine functions via AOB (byte-pattern) scanning. A few functions in Far Far West's exe don't match UE4SS's built-in scans, so stock UE4SS won't fully hook correctly. This package includes custom signature scripts with the correct patterns for this game.

### Included custom signatures (`ue4ss/UE4SS_Signatures/`)

- **`FName_Constructor.lua`** — `FName::FName(wchar_t const*, EFindName)`. Wildcarded prologue scan; resolves to the function entry.
- **`GNatives.lua`** — the `GNatives` array, via an indirect scan with RIP-relative address resolution.
- **`ProcessLocalScriptFunction.lua`** *(new for Frostburn)* — UE4SS normally takes the 3rd `call` inside `UObject::ProcessInternal`. In the UE 5.8 build that call became a tail `jmp`, so the heuristic picked an unrelated helper. This script anchors on the end of `ProcessInternal` and follows the `jmp` instead.

---

## Installation

Download the right archive:

- **Player / mod user**: `UE4SS-FarFarWest-v3.0.1-1183-frostburn.zip`
- **Mod developer**: `zDEV-UE4SS-FarFarWest-v3.0.1-1183-frostburn.zip` (includes `.pdb` symbols, the debug GUI and the developer mods)

**Updating from an older version:** delete the old `ue4ss/` folder and `dwmapi.dll` first, then extract the new one. Don't merge on top — the old `UE4SS-settings.ini` forces engine version 5.7 and will break the game on Frostburn.

Go to your Far Far West Win64 folder. The default Steam path is:

```
Steam/steamapps/common/FarFarWest/FarFarWest/Binaries/Win64/
```

Extract the zip into that folder so you end up with:

```
Win64/
  dwmapi.dll
  ue4ss/
    UE4SS.dll
    UE4SS-settings.ini
    UE4SS_Signatures/
    Mods/
```

Launch the game normally. UE4SS loads via DLL proxy through `dwmapi.dll`.

---

## Verifying the install

1. Launch the game.
2. Press `~` (Tilde) or `F10`. If a console opens at the bottom of the screen, UE4SS is loaded.
3. Or check `ue4ss/UE4SS.log` for:
   ```
   [PS] Found EngineVersion: 5.8
   ProcessLocalScriptFunction address: 0x... <- Lua Script
   Using engine version: 5.8
   Starting Lua mod 'CheatManagerEnablerMod'
   ...
   Event loop start
   ```

---

## Using mods

- Lua mods go into `Win64/ue4ss/Mods/<YourModFolder>/Scripts/main.lua`
- Add an `enabled.txt` (empty file) inside the mod folder, or list the mod in `Mods/mods.txt`
- Logs are written to `ue4ss/UE4SS.log`

---

## Troubleshooting

- **Stuck at `Waiting for object construction...`**: you're running the pre-Frostburn package (UE 5.7). Delete `ue4ss/` + `dwmapi.dll` and install this version fresh.
- **"Fatal Error! Crashdump written to ..." right after loading**: `UE4SS_Signatures/ProcessLocalScriptFunction.lua` is missing. Reinstall.
- **Log shows `Lua script 'FName_Constructor.lua' did not return a valid address` repeated many times during startup**: expected and harmless. UE4SS retries until the game's FName subsystem is ready; then you'll see `FName::FName address: 0x... <- Lua Script`.
- **Game crashes on startup**: delete `ue4ss/cache/` if it exists and relaunch.
- **GUI doesn't appear (developer build only)**: set `GraphicsAPI = dx11` in `ue4ss/UE4SS-settings.ini`.
- **More details**: check `ue4ss/UE4SS.log`.

---

## Uninstallation

Delete `dwmapi.dll` and the `ue4ss/` folder from the game's `Binaries/Win64/` directory.

---

## Known limitations

- Game updates can change byte patterns and require the signature pack to be regenerated. If a future patch moves the engine to a new Unreal version, UE4SS itself also has to support that version first.

---

## Credits

- **UE4SS** by the UE4SS team — MIT licensed. https://github.com/UE4SS-RE/RE-UE4SS
- **Far Far West signatures** — reverse engineered directly from `FarFarWest-Win64-Shipping.exe`.
