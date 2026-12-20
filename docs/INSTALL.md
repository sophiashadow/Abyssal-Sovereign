# Abyssal Sovereign — Installation, Save Management & Distribution Guide (`v1.0.0-rc.6`)

Download official pre-release archives and `SHA256SUMS.txt` from the [GitHub Releases page](https://github.com/sophiashadow/Abyssal-Sovereign/releases) (or use the locally staged `build/release/` packages prior to publication).  
Abyssal Sovereign runs **100% offline** with zero external network requests, zero telemetry, zero advertising, and zero accounts.

---

## 1. Platform Installation & Launch

### Linux (`x86_64` Portable Tarball — No Build Required)
1. Download `abyssal-sovereign-v1.0.0-rc.6-linux-x86_64.tar.gz` (and optionally `SHA256SUMS.txt` to verify with `sha256sum -c SHA256SUMS.txt --ignore-missing`).
2. Extract and run directly, or run `./install.sh` for a one-step desktop entry + `~/.local/bin/abyssal-sovereign` symlink:
   ```sh
   tar -xzf abyssal-sovereign-v1.0.0-rc.6-linux-x86_64.tar.gz
   cd abyssal-sovereign-v1.0.0-rc.6-linux-x86_64
   ./abyssal-sovereign.x86_64    # run immediately in portable mode
   # OR:
   ./install.sh                  # installs to ~/.local/opt/abyssal-sovereign + desktop menu + ~/.local/bin
   ```
3. **Uninstall:** If you ran `./install.sh`, run `~/.local/opt/abyssal-sovereign/uninstall.sh` (or `./uninstall.sh` from the extracted folder); otherwise just delete the extracted directory. Your saves remain safely in `~/.local/share/godot/app_userdata/Abyssal Sovereign/` unless you explicitly remove them.

### Windows (`x86_64` Portable Zip)
> Note: Windows binary export succeeded on Linux, but **runtime execution on Windows has not yet been tested (`NOT_RUN`)**.

1. Extract `abyssal-sovereign-v1.0.0-rc.6-windows-x86_64.zip` to any writable folder (the PCK data is embedded inside `abyssal-sovereign.exe`).
2. Double-click `abyssal-sovereign.exe` (or run from Command Prompt / PowerShell).
3. **Uninstall:** Delete the extracted folder. Saves remain in `%APPDATA%\Godot\app_userdata\Abyssal Sovereign\` unless explicitly deleted.

### Android (`ARMv7` / `ARM64` Debug APK)
> Note: `abyssal-sovereign-v1.0.0-rc.6-android-debug.apk` is signed with a debug key. **Physical Android hardware testing of RC2 (real cutout/rotation/suspend) remains pending (`NOT_RUN`).**

1. **Sideload via ADB or file manager:**
   ```sh
   adb install abyssal-sovereign-v1.0.0-rc.6-android-debug.apk
   ```
   (Or copy the APK to the device and allow "Install unknown apps" when prompted.)
2. **Release Keystore Signing (External Owner Action Only):**
   Do **not** store release keystores inside the git repository. When ready to publish signed Android releases, create or point Godot's export preset outside the repo:
   ```sh
   keytool -genkey -v -keystore /secure/path/abyssal-sovereign-release.jks -alias release -keyalg RSA -keysize 2048 -validity 10000
   ```
   Configure `release/keystore` and credentials via local Godot Editor Export settings (`export_presets.cfg` must never commit keystore paths/passwords) and sign/verify externally with `apksigner sign` + `apksigner verify --verbose`.
3. **Uninstall:** Uninstall "Abyssal Sovereign" from Android App Info / Settings. App-private saves are removed by Android on uninstall unless backed up first.

### Web (Offline HTML5 / PWA Zip)
> Note: Web export succeeded, but **browser runtime and IndexedDB save persistence have not yet been tested (`NOT_RUN`)**.

1. Extract `abyssal-sovereign-v1.0.0-rc.6-web.zip` into a directory and serve it over HTTP/HTTPS (browsers restrict WebAssembly/PWA loading on `file://` URLs):
   ```sh
   python3 -m http.server 8080
   ```
2. Open `http://localhost:8080/index.html` in a modern WebGL2-capable browser. PWA manifest icons (`144x144`, `180x180`, `512x512`) support home-screen installation and offline caching once loaded over HTTPS or `localhost`.
3. **Uninstall / Clear Local Data:** Clear site data / IndexedDB storage for the origin in browser settings.

---

## 2. Save Locations, Backup & Upgrade Compatibility

All runtime files live under Godot's `user://` directory — **separate from the game executable folder**, so upgrading or reinstalling never overwrites saves or settings:

| Platform | Default `user://` Directory |
|---|---|
| **Linux** | `$XDG_DATA_HOME/godot/app_userdata/Abyssal Sovereign/` (usually `~/.local/share/godot/app_userdata/Abyssal Sovereign/`) |
| **Windows** | `%APPDATA%\Godot\app_userdata\Abyssal Sovereign\` |
| **Android** | App-internal storage (`org.veneficalux.abyssalsovereign`) |
| **Web** | Browser IndexedDB (`/userfs`) |

Files stored in `user://`:
- `run.save.json` (active run state, Save Version `15` on `main`; `12` in `v1.0.0-rc.6`)
- `settings.cfg` (display, audio, accessibility, controls, hints — persists independently across permadeath)
- `codex.json` (persistent discovery/ending records)
- `morgues/` (automatic end-of-run plain-text Morgue files)
- `mods/` (optional user-supplied declarative JSON packs, opt-in via Settings → `load_mods`)

### Backup, Recovery & Upgrades
- **Backup:** Copy `settings.cfg`, `codex.json`, and `run.save.json` from the OS `user://` folder while the game is closed. Note that **permadeath** deletes `run.save.json` upon death or victory.
- **Recovery / Corrupt Save Handling:** If a save file cannot be parsed or fails structural checks, the game rejects corruption safely rather than overwriting `settings.cfg` or `codex.json`. Restore a backed-up `run.save.json` if needed, or start a new descent.
- **Upgrade Compatibility (`v1`–`v15`):** `SaveIO` (`World.SAVE_VERSION := 15`) preserves automatic migration paths from save versions `1` through `15`. Replacing the portable binary keeps all existing `user://` files compatible.

---

## 3. Offline Operation Guarantee

- Zero telemetry, analytics SDKs, crash-upload endpoints, or advertising libraries.
- All sprite atlases, woodcut emblems, audio assets, localized narrative strings, and game tables load strictly from embedded/packaged local resources (`res://`).
