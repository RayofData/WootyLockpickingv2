# Slice 01 · Check the installation on any class

[Roadmap](../../ROADMAP.md) · [Engineering rules](../../AGENTS.md) · [Research and screenshot measurements](../RESEARCH.md)

| Priority | Approval | Current stage | Next stage | Progress |
| --- | --- | --- | --- | --- |
| P0 | LJay approved A · 2026-12-28 | Finished | — | Offline checks passed and LJay confirmed both class paths in game |

Approval covers only the scope below. Stop after this slice.

## Objective and user story

As a rogue, I want a visible version check when I log in. On any other class, I want to open the addon on demand and see only features that apply to my character.

| Character | On login or reload | First /wlp | Later /wlp |
| --- | --- | --- | --- |
| Confirmed rogue | One visible version bar | Hide the bar | Toggle that bar |
| Every other class or unresolved class | Quiet startup with the bar hidden | Show the personal version bar | Toggle that bar |

Both views share the same title, version and close control. The second row identifies the available view as **Rogue** or **Personal**. The class label helps players check which features will be available. Actual personal loot statistics arrive in Slice 33.

## Scope and proposed appearance

Use one small, non-protected, two-row bar per session. Create it on first display near the upper center with a safe margin, fully on-screen. Keep position in memory. Use text, simple game-provided textures and existing fonts.

| Row | Left | Right |
| --- | --- | --- |
| Upper | **Wooty** in pale yellow and **Lockpicking** in white, followed by the installed addon version in subdued text | A working × button with a close tooltip that mentions /wlp |
| Lower | Rogue or Personal, then actual WoW version and client build, or an unavailable label | /wlp to hide or show |

Use the screenshot's approximate 504 × 68 footprint at normal scale, thin yellow top edge, dark outline, warm charcoal body, slightly lighter header, small insets and high contrast. Preserve both lines at increased scale. Give the close button an adequate hit area and visible hover state. If space is tight, abbreviate the hint before clipping the title, version or close control. Avoid decorative empty buttons.

**Command contract.** Bare /wlp toggles the current class's view. Treat whitespace as an empty argument. For unsupported arguments, preserve visibility and give a local usage hint limited to available commands. Closing hides the frame for reuse. Slice 02 adds /wlp bar for rogues and 04 routes bare /wlp to rogue settings. Other classes retain /wlp for the personal view, which leads to personal box statistics in 33.

**Out of scope.** Shop state or timers, detection, ads, invitations, loot, skill checks, jobs, statistics, sample values, settings pages, persistent storage, migration, dragging, minimap or branded media, networking and the tour. No shop simulation, chat subscriptions, unsolicited login messages, automatic installation, release or repository operations.

## Dependencies and Verify questions

- No earlier slice. Target English WoW Forever. The [compatibility evidence](../RESEARCH.md#forever-compatibility-evidence) supports interface 16001 provisionally. Verify the target build, project, locale, metadata access, login order, class token and general slash registration before relying on them. Do not assume Classic or retail behavior.
- Use **WootyLockpickingV2** as a proposed isolated test folder and internal identifier. Keep display name **Wooty Lockpicking**, author **LJay** and command **/wlp**. Disable the prior addon for live checks. Preserve its files. If a known active older copy or detectable command conflict exists, leave its handler intact and report the conflict locally on the affected character.
- Python 3.12 was discoverable during planning. Lua, LuaJIT and luac were not on PATH. During Verify, identify an available compatible offline runner and record its version. Use a small fake WoW environment. A missing runner must be reported as a failed prerequisite, never a passed check.
- Use the [visual notes](../RESEARCH.md#screenshot-measurements-and-visual-direction) and the user image where available. Check the actual scale and legibility in game. No external art dependency.

## Implementation and file responsibilities

The first package contains the manifest and two runtime files below. The [build instructions](../../README.md) describe setup and local installation.

| File | Responsibility |
| --- | --- |
| WootyLockpickingV2/WootyLockpickingV2.toc | Verified interface, display name, LJay, a single test version and explicit file order. Declare no saved variables or external dependencies. |
| WootyLockpickingV2/UI/Bar.lua | Define the view first without creating visible objects at file load. Build one frame on request. Render supplied labels, handle close and hover, expose visibility. Keep colors and spacing here for now. |
| WootyLockpickingV2/Startup.lua | Register /wlp once for every class at login. Resolve the class, obtain version details and choose the initial view and visibility. Keep rogue access decisions here. |
| tests/ | Minimal fake login, metadata, command and frame behavior. Exercise the production files in their declared order. Keep the offline harness outside the package. |
| build.py | Single local entry point for validation, full offline checks and a repeatable development ZIP in dist/. No game-folder writes, network calls or publishing. |

At PLAYER_LOGIN, initialize the shared command once for every class. Use the player's class token **ROGUE** to enable the rogue view. A missing token selects Personal. Allow one recheck on world entry if the token was unavailable. If a rogue is confirmed then, update the existing view or show it once if the player has yet to interact. Honor any earlier close or toggle. Release the temporary listener after the recheck. Keep the session's class decision independent of display names, saved preferences and slash arguments.

Future rogue features must check the class before creating controls, handling commands or registering service events. Personal statistics will observe the player's own box loot even while the bar is hidden. Slice 01 establishes access and display only.

Read the addon version from package metadata and the game version and build from the client. Do not hardcode the screenshot version or substitute an expected build for missing data. Keep decision logic in startup and rendering in the bar. No general framework, separate theme library or database is needed.

## Acceptance criteria and offline checks

The [Lua simulation](../../tests/slice01.lua) exercises 01-A through 01-E and the [packaging checks](../../tests/packaging.py) cover 01-F. The results below distinguish offline coverage from player feedback.

| ID | Observable acceptance criterion | Offline scenario |
| --- | --- | --- |
| 01-A | A rogue sees exactly one bar with correct metadata. | Simulate rogue login, repeat the login event and enter the world twice. Expect one view and one command registration. Change supplied metadata and confirm labels follow it. |
| 01-B | Every other class can open Personal on demand. | Simulate a mage and a warrior, including a misleading class display name. Check quiet login, one /wlp registration, correct Personal label, close and restore. Check that /wlp open and /wlp close yield only a personal usage hint. Verify zero rogue controls, service listeners, writes or outbound messages. |
| 01-C | Missing class evidence grants personal access. | Follow an unavailable token with rogue, mage or another unknown. Check one bounded retry, one handler and at most one frame. Open and close before the retry and verify the close persists. |
| 01-D | Close and /wlp are reversible and local. | Toggle repeatedly, close by mouse, reopen, supply whitespace and an unsupported argument. Check the same frame, local usage hint only and no outward effects. |
| 01-E | Login defaults follow the current character. | Simulate rogue → mage → rogue with reloads. Verify visible → hidden → visible defaults and the right view on /wlp. Omit each metadata field in turn and verify fallbacks. Preserve a competing slash handler. |
| 01-F | **python build.py** produces a clean, repeatable local ZIP. | Check file order, syntax, metadata and exact archive paths. Reject a missing file, broken source, absent runner, failing check or private path. Compare two clean builds with identical inputs. |

## In-game verification plan

1. Use an authorized, isolated test install. Back up any affected copy before changes. Disable the previous addon and other /wlp owners. Confirm a single matching folder and manifest in the ZIP. Record the test package version, English locale, client build, interface and UI scale.
2. Load on a rogue. Check the AddOns list, LJay credit, one Rogue bar, v0.1.0-dev.1 and matching client version and build. Capture any errors, extra frames, alerts or outgoing messages.
3. Hover and click ×. Type /wlp to restore, then toggle repeatedly. Try an unknown argument. Verify the local hint, unchanged visibility and no extra frames.
4. Hide and reload the UI. Expect one visible bar. Change zones. Visibility must not reset on travel. Inspect normal and larger UI/text scales against the screenshot. Check clipping, contrast, hover behavior and clickable area.
5. Log into another class with the addon enabled. Confirm quiet login. Type /wlp and check one Personal bar with accurate version information. Close and reopen. Try /wlp open and /wlp close. Expect a local personal usage hint and unchanged visibility. Confirm rogue controls and service activity are absent. Reload and verify the hidden default.
6. Return to the rogue. Confirm one visible Rogue bar and the original controls. Check that legacy data is intact. Record live results separately from offline checks. Keep this slice in Finish while required live evidence is outstanding.

## Risks, decisions and handoff

- **Collision risk.** The previous implementation also uses /wlp. Distinct folder names alone cannot isolate two active slash handlers. Verify what the client can detect safely and document any remaining limitation.
- **Visual risk.** The screenshot uses a more complete product. This slice compares typography, color, density and interactions only. Real features replace the diagnostic row as approved.
- **Verified prerequisites.** [Slice 01 research](../RESEARCH.md#slice-01--verify--2026-12-28) records local 1.60.1.71619 enUS files and Lua 5.1 through Lupa 2.6. The missing-class scenario permits one retry at world entry. Live class timing remains to be observed.

| Date | Record |
| --- | --- |
| 2026-12-28 | Initial plan prepared. No approval recorded. Next action is LJay's decision. |
| 2026-12-28 | LJay approved the roadmap and requested personal box loot statistics on all classes. Revised 01 gives every class /wlp and reserves service features for rogues. |
| 2026-12-28 | Approved A and entered Build. Check the Forever login and class APIs, slash conflicts, visual scaling, local Lua runner and ZIP layout. |
| 2026-12-28 | Entered Verify. Verify Forever startup and offline test prerequisites. |
| 2026-12-28 | Entered Finish. Implement 01 and record offline and live results. |
| 2026-12-28 | Built the 0.1.0-dev.1 test package. Python 3.12.3 ran 22 Lua 5.1 scenarios and packaging checks successfully with **python build.py**. Simulated missing runner also stopped the build. |
| 2026-12-28 | Finished after LJay tested the ZIP on a rogue and another class and confirmed expected behavior on both. Dragging and /wlp reset belong to 02. Settings, a position reset button and bar scale belong to 04. |

### Evidence for 0.1.0-dev.1

The [local ZIP](../../dist/WootyLockpickingV2-0.1.0-dev.1.zip) contains the manifest, UI/Bar.lua and Startup.lua in order. SHA-256 is `5674e9f200ceaf820e171096d5acbb1a302adcd12f7024259a5bc36a99d0932e`.

| Check | Result | Evidence scope |
| --- | --- | --- |
| 01-A through 01-E | 22 simulated scenarios passed | Lua 5.1 fake client |
| 01-F | Archive layout, reproducibility and negative inputs passed | Repeatable development ZIP |
| Live Forever | LJay confirmed expected behavior on both classes | Player report covers the rogue and non-rogue workflows. Exact client diagnostics, scale and individual checklist observations were not supplied. |
