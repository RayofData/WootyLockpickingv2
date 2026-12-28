# Slice 01 · Verify the installation on a rogue

[Roadmap](../../ROADMAP.md) · [Engineering rules](../../AGENTS.md) · [Research and screenshot measurements](../RESEARCH.md)

| Priority | Approval | Current stage | Next stage after approval | Progress |
| --- | --- | --- | --- | --- |
| P0 | Requested from LJay | — | Build | Unstarted |

Planning only. No development stage entered. No implementation, automated checks or live tests performed. Approval covers only the scope below. Stop after this slice.

## Objective and user story

As a rogue, I want to see which version loaded and bring the compact interface back after hiding it, so I can check the installation without opening a shop or contacting another player.

The complete player interaction is **log in → read version → close → type /wlp → see the same bar**. On a different class, the addon remains silent and inactive.

## Scope and proposed appearance

One small, non-protected, two-row bar. Show it once per rogue login or UI reload. Start near the upper center with a safe margin, fully on-screen. No saved position. Use only text, simple game-provided textures and existing fonts.

| Row | Left | Right |
| --- | --- | --- |
| Upper | **Wooty** in pale yellow and **Lockpicking** in white, followed by the installed addon version in subdued text | A working × button with a close tooltip that mentions /wlp |
| Lower | Actual WoW version and client build, or an explicit unavailable label | /wlp to hide or show |

Use the screenshot's approximate 504 × 68 footprint at normal scale, thin yellow top edge, dark outline, warm charcoal body, slightly lighter header, small insets and high contrast. Preserve both lines at increased scale. Give the close button an adequate hit area and visible hover state. If space is tight, abbreviate the hint before clipping the title, version or close control. Avoid decorative empty buttons.

**Command contract.** Bare /wlp toggles visibility. Whitespace alone behaves like no argument. Unknown arguments leave visibility unchanged and give one short usage hint only to the local player. Closing hides the existing bar. Opening it again does not rebuild it. A UI reload starts visible again. This temporary use of /wlp lets the first slice have one surface. Slice 02 proposes /wlp bar and 04 proposes the screenshot's settings behavior for bare /wlp.

**Out of scope.** Shop state or timers, detection, ads, invitations, loot, skill checks, jobs, statistics, sample values, settings pages, persistent storage, migration, dragging, minimap or branded media, networking and the tour. No shop simulation, chat subscriptions, unsolicited login messages, automatic installation, release or repository operations.

## Dependencies and Verify questions

- No earlier slice. Target English WoW Forever. The [compatibility evidence](../RESEARCH.md#forever-compatibility-evidence) supports interface 16001 provisionally. Verify the target build, project, locale, metadata access, login order, class token and general slash registration before relying on them. Do not assume Classic or retail behavior.
- Use **WootyLockpickingV2** as a proposed isolated test folder and internal identifier. Keep display name **Wooty Lockpicking**, author **LJay** and command **/wlp**. Disable the prior addon for live checks. Do not overwrite its files. If a known active older copy or detectable command conflict exists, leave its handler intact and report the conflict locally on the rogue.
- Python 3.12 was discoverable during planning. Lua, LuaJIT and luac were not on PATH. During Verify, identify an available compatible offline runner and record its version. Use a small fake WoW environment. A missing runner must be reported as a failed prerequisite, never a passed check.
- Use the [visual notes](../RESEARCH.md#screenshot-measurements-and-visual-direction) and the user image where available. Check the actual scale and legibility in game. No external art dependency.

## Proposed implementation and file responsibilities

These are future paths only. Keep the first package to one manifest and two runtime files.

| File | Responsibility |
| --- | --- |
| WootyLockpickingV2/WootyLockpickingV2.toc | Verified interface, display name, LJay, a single test version and explicit file order. Declare no saved variables or external dependencies. |
| WootyLockpickingV2/UI/Bar.lua | Define the view first without creating visible objects at file load. Build one frame on request. Render supplied labels, handle close and hover, expose visibility. Keep colors and spacing here for now. |
| WootyLockpickingV2/Startup.lua | Install only the minimum login listener. Resolve the player class, guard against duplicate initialization, obtain real version details, register the private command handler and show the view. |
| tests/ | Minimal fake login, metadata, command and frame behavior. Exercise the production files in their declared order. Keep the offline harness outside the package. |
| build.py | Single local entry point for validation, full offline checks and a repeatable development ZIP in dist/. No game-folder writes, network calls or publishing. |

Use the class token **ROGUE** after PLAYER_LOGIN. A localized class label alone is insufficient. If the token is temporarily unavailable, allow at most one event-based recheck on world entry after verifying event order. If still unknown, remain inactive. Release temporary listeners on a definitive result or after the bounded recheck. Do not construct a visible frame, register commands, write storage or attach service handlers before the class check. Keep visibility in memory on the one frame.

Read the addon version from package metadata and the game version and build from the client. Do not hardcode the screenshot version or substitute an expected build for missing data. Keep decision logic in startup and rendering in the bar. No general framework, separate theme library or database is needed.

## Acceptance criteria and planned offline checks

All checks below are proposed cases. No tests exist yet.

| ID | Observable acceptance criterion | Offline scenario after approval |
| --- | --- | --- |
| 01-A | A rogue sees exactly one bar with correct metadata. | Simulate rogue login, repeat the login event and enter the world twice. Expect one view and one command registration. Change supplied metadata and confirm labels follow it. |
| 01-B | A non-rogue sees nothing and gains no /wlp handler. | Use another class and a misleading display name. Verify no visible UI, slash ownership, service handlers, persistent writes, messages or background timers. |
| 01-C | Uncertain startup never activates the wrong character. | Supply an unavailable token followed by rogue, then separately by another class or a second unknown. Expect at most one retry and no activation without positive evidence. |
| 01-D | Close and /wlp are reversible and local. | Toggle repeatedly, close by mouse, reopen, supply whitespace and an unsupported argument. Check the same frame, local usage hint only and no outward effects. |
| 01-E | A fresh UI session starts visible. Missing fields never produce fictional data. | Simulate a fresh load after hiding. Omit each metadata field in turn. Check readable fallbacks and no cross-session state. Exercise a known competing /wlp registration without replacing it. |
| 01-F | **python build.py** produces a clean, repeatable local ZIP. | Check file order, syntax, metadata and exact archive paths. Reject a missing file, broken source, absent runner, failing check or private path. Compare two clean builds with identical inputs. |

## In-game verification plan

1. Use an authorized, isolated test install. Back up any affected copy before changes. Disable the previous addon and other /wlp owners. Confirm a single matching folder and manifest in the ZIP. Record the test package version, English locale, client build, interface and UI scale.
2. Load on a rogue. Check the AddOns list, LJay credit, one bar, true version and client build. No errors, duplicate UI, service alerts or outgoing messages should appear.
3. Hover and click ×. Type /wlp to restore, then toggle repeatedly. Try an unknown argument. Verify the local hint, unchanged visibility and no extra frames.
4. Hide and reload the UI. Expect one visible bar. Change zones. Visibility must not reset on travel. Inspect normal and larger UI/text scales against the screenshot. Check clipping, contrast, hover behavior and clickable area.
5. Log into a non-rogue with the same test addon enabled. Verify no bar or addon output. Type /wlp and verify this addon does not handle it. The client's own unknown-command response is acceptable.
6. Return to the rogue. Check clean startup, no persistent preferences and no changes to legacy data. Record actual results separately from offline checks. Keep this slice in Finish if required live evidence is outstanding.

## Risks, decisions and handoff

- **Collision risk.** The previous implementation also uses /wlp. Distinct folder names alone cannot isolate two active slash handlers. Verify what the client can detect safely and document any remaining limitation.
- **Visual risk.** The screenshot uses a more complete product. This slice compares typography, color, density and interactions only. Real features replace the diagnostic row as approved.
- **Open questions for Verify.** Which exact client build is available, does startup ever need the fallback event, and which compatible test runner is available? No storage or branding decision is needed to approve this scope.

| Date | Record |
| --- | --- |
| 2026-12-28 | Initial plan prepared. No approval recorded. Next action is LJay's decision. |

During development append the approval, stage changes, research links, build identifier, offline command and result, live evidence and any unresolved issues. Update the roadmap at the same time. No automatic work on Slice 02.
