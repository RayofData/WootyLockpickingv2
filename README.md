# Wooty Lockpicking

**Slice 01 · 0.1.0-dev.1 · LJay · English WoW Forever**

The development build shows the installed addon version, WoW version and build. Rogues see the bar at login. Other classes start quietly and can type **/wlp** to open the Personal view. Click **×** or type **/wlp** to hide the bar. After a reload the current class's login default applies again.

## Try the local package

1. Exit WoW. Back up any existing test copy. Extract [the development ZIP](dist/WootyLockpickingV2-0.1.0-dev.1.zip) into the Forever client's Interface\AddOns directory. Check that the manifest sits directly at `Interface\AddOns\WootyLockpickingV2\WootyLockpickingV2.toc`.
2. Open the AddOns list and enable Wooty Lockpicking V2 for the test characters. The list title is **Wooty Lockpicking** and the author is **LJay**. Disable the older WootyLockpicking copy for those characters. Both versions use /wlp. Leave its folder and saved data in place.
3. Log in on a rogue. Expect one bar showing **Rogue** and **v0.1.0-dev.1**. Try closing and restoring it. Log in on another class, then type /wlp to see **Personal**.
4. If you see a command conflict, disable the competing addon for the test character and reload the UI. V2 checks existing owners when logging in. An addon that registers /wlp later can still take the command.

The [live checklist](docs/slices/01-rogue-bar.md#in-game-verification-plan) covers login, reloading, travel, close behavior, UI scaling and class changes. To check the running client locally, enter these commands in game and record the version, build, interface, locale, project and effective scale.

```text
/dump GetBuildInfo()
/dump GetLocale(), WOW_PROJECT_ID, UIParent:GetEffectiveScale()
```

## Build from source

Use Python 3.12 on Windows. The development runner uses the Lua 5.1 module bundled with Lupa 2.6. On a fresh checkout install the local test dependency once.

```powershell
python -m pip install --target .tools --only-binary=:all: --no-deps lupa==2.6
```

Run the offline build from the project root.

```powershell
python build.py
```

The command checks the manifest, compiles the addon with Lua 5.1, simulates the player interactions, verifies package contents and repeatability, and writes the development ZIP to dist/. Use a successful build's printed version and SHA-256 to identify the tested archive. If validation fails, the last successful ZIP may still be present.

See the [roadmap](ROADMAP.md) for the approved sequence and [research notes](docs/RESEARCH.md) for build compatibility and remaining in-game observations.
