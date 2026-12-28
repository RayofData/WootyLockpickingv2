# Wooty Lockpicking roadmap

**Planning snapshot · 2026-12-28 · LJay · English WoW Forever**

**Approved · 2026-12-28** — LJay approved the roadmap and chose A for [Slice 01](docs/slices/01-rogue-bar.md), with quiet login on other classes.

| Roadmap approval | Active slice | Progress | Next permitted work |
| --- | --- | --- | --- |
| Approved | None | 1 of 39 core slices Finished | Present Slice 02 for separate approval when requested |

**Resume here.** LJay confirmed the [Slice 01](docs/slices/01-rogue-bar.md) ZIP worked as expected on a rogue and another class. The command decisions below apply to future slices. Slice 02 awaits its own plan and approval.

## How to read the plan

Work down the numbered rows, one explicit approval at a time. Dependencies are direct prerequisites, not permission to start. Each row ends with a player-visible outcome. **P0** gets a working service through receipts. **P1** makes data reliable and reviewable. **P2** adds advanced workflows and distribution readiness. **Opt** requires a separate decision and can be skipped without blocking core work.

The **Stage** column stays blank (—) until approval. The four stages are **Build** (unstarted), **Verify** (investigate and document), **Finish** (implement and prove), and **Finished** (complete). Planning, approval and priority are not stages. Update this table, the header and the individual specification together. Never advance to another slice automatically.

## Class access

Every character can use /wlp. Slice 01 gives rogues a visible installation bar and other classes an on-demand version view. Slice 33 adds personal lockbox and junkbox statistics for every class, including a box unlocked by someone else and then opened by its owner. Slice 34 adds Personal Loot CSV. Slice 37 adds personal history and totals. Tracking works with the window hidden and the shop closed.

Only rogues get the shop, service settings and commands, customer jobs, skill and picking controls, mail orders, pickpocketing and business reports. Check class before registering those events or running an action. Apply the same limits to shortcuts, help, tours and storage. Each slice below inherits these access rules.

### P0 · Minimal addon and customer detection

| # | Player outcome and proof | Needs | Approval | Stage |
| --- | --- | --- | --- | --- |
| [01](docs/slices/01-rogue-bar.md) | **Check the installation on any class.** A rogue sees the two-row version bar at login. Other classes can open the personal view with /wlp. Verify the class boundary on character changes. | None | Approved 2026-12-28 | Finished |
| 02 | **Open, close and position the rogue shop.** Start closed. A click, /wlp open or /wlp close changes state. Show elapsed time while open. Drag the bar, restore its default position with /wlp reset and show it with /wlp bar. Check that repeated show commands keep it visible and that moving, hiding and resetting preserve shop state. | 01 | Pending | — |
| 03 | **Find a first buyer in Trade.** While open, show a clear English service request with sender and age. Exclude own lines, sellers, recruitment, unrelated questions, ignored players and duplicate deliveries. Closing stops intake. | 02 | Pending | — |
| 04 | **Configure the shop.** On rogues, /wlp and the settings button open settings. Add a bar scale slider and Reset Position button. Save position and scale per character. Select General, Trade, Services, TradeLocal, Say, Yell, Guild and direct whispers independently. Verify renumbering and saved choices. Other classes retain the personal view. | 03 | Pending | — |
| 05 | **Read the request correctly.** Recognize links, names, slang and explicit rank or quantity. Give clear buyers and plausible manual leads distinct labels. Explain excluded offers and unrelated lines through a local preview without sending or recording anything. | 04 | Pending | — |
| 06 | **Handle travel and AFK.** Show the current city, offer a decision on departure, close on confirmed AFK by default and require explicit reopening. Check transfers, loading screens and stale prompts. | 02, 04 | Pending | — |

### P0 · Manage one customer from request to trade

| # | Player outcome and proof | Needs | Approval | Stage |
| --- | --- | --- | --- | --- |
| 07 | **Manage the board.** Show Jobs expands counted cards. Follow-ups update one active contact per character and realm. Hide, restore, expire and correct a false positive without duplicate jobs. Clear private text on close. | 05, 06 | Pending | — |
| 08 | **Check lockpicking skill.** Show current and maximum rank, known box requirements and a browsable Lockboxes guide. Verify distinctions between unknown, out-of-range and mixed requests. | 07 | Pending | — |
| 09 | **Check a customer.** Show verified level, class, area and freshness where available. A user-requested lookup must handle timeout, offline, wrong realm, stale results and interference with manual Who. | 07 | Pending | — |
| 10 | **Control eligibility.** Hide known-distant and wholly above-skill requests independently. Retain eligible demand for later reporting. Provide reversible local block and ignore-phrase controls, honor game ignores and silence excluded contacts. | 08, 09 | Pending | — |
| 11 | **Notice new work.** One popup and optional sound per eligible new job, with updates, dismissal, position and reset. No repeated alerts on duplicate lines, filter changes or restricted activity. | 10 | Pending | — |
| 12 | **Reply manually.** Whisper an offer or ask which boxes. Further replies open a draft for the same customer. Display new replies on the existing card without persisting the conversation. | 10 | Pending | — |
| 13 | **Invite manually.** Validate identity, location, preferences and group permissions at click time. Show pending, joined, grouped or unavailable. Further attempts always require a click. | 10, 12 | Pending | — |
| 14 | **Meet the customer.** Target a resolvable player, verify the actual target again, then request trade manually. Never trade with the wrong target or retry on range failure. | 13 | Pending | — |
| 15 | **Mark yourself.** Select, apply or clear a meeting marker with a click when group permissions allow. Joining, opening shop or picking cannot place one. | 13 | Pending | — |

### P0 · Serve and settle

| # | Player outcome and proof | Needs | Approval | Stage |
| --- | --- | --- | --- | --- |
| 16 | **Inspect a trade.** Show the partner, non-traded slot, box and skill warning alongside the native window. Offer a manual wrong-slot message. Handle walk-ups and changed offers without recording a job. | 08, 12, 14 | Pending | — |
| 17 | **Pick safely.** A deliberate click can apply Pick Lock to the verified box if supported. Refresh on replacement, failure or success. Provide native instructions where restricted. The player accepts in WoW. | 16 | Pending | — |
| 18 | **Get a real receipt.** Record confirmed completed picks, including zero-tip jobs and confirmed incoming coin. Combine qualifying trades per customer through 300 seconds. Show Last Job and today's confirmed tips without duplicate settlement. | 17 | Pending | — |
| 19 | **Reconcile a later tip.** Attach an attributable, completed money-only follow-up once to its job. Leave ambiguous transfers uncredited. Update the receipt without adding boxes and offer a manual thank-you. | 18 | Pending | — |

### P1 · Collect and check service data

Before the first persistent setting in 04, and before each new record or export, discuss the relevant [storage and CSV proposal](docs/DATA.md). Introduce only the data needed by that slice. There is no retroactive history for periods without evidence.

| # | Player outcome and proof | Needs | Approval | Stage |
| --- | --- | --- | --- | --- |
| 20 | **Review shop hours.** Show today's verified open intervals by city. Exclude closed time and flag interrupted intervals without guessing their end. | 06, 19 | Pending | — |
| 21 | **Review demand.** Inspect request outcomes, hidden reasons and invitation status separately. Corrections adjust totals once. Blocked and unrelated lines stay out. | 10, 13, 18 | Pending | — |
| 22 | **Read the market.** See qualified competing service offers by channel, including legitimate reposts. Separate advertised locations from verified player locations and exclude private or own posts. | 05, 21 | Pending | — |
| 23 | **Edit messages.** Preview and save offers, box questions, wrong-slot help, thank-yous and ad templates. Validate tokens and length. Changing the meeting spot starts a new hours interval while open. Suggested tips cannot create income. | 12, 16, 19, 20 | Pending | — |
| 24 | **Advertise deliberately.** Provide a separate destination grid, AD menu, configurable per-channel cooldowns and confirmed send history. Recheck destination on click. No timer posts or credit for failed attempts. | 04, 06, 23 | Pending | — |
| 25 | **Recognize ad replies.** A configurable window follows each confirmed post. Show qualifying whispers as one candidate card. Preserve origin through follow-ups. Closing ends the window. A greeting cannot trigger an invite or sale. | 07, 10, 21, 24 | Pending | — |
| 26 | **Copy Sales CSV.** One row per completed in-person job. Compare to grouped receipts, late tips and zero-tip totals. Introduce the local copy dialog. | 19, 25 | Pending | — |
| 27 | **Copy Shop Hours CSV.** Reconcile split and interrupted intervals with the hours view. | 20, 23, 26 | Pending | — |
| 28 | **Copy My Ads CSV.** Count confirmed posts separately even within the same second. Verify that blocked attempts produce no row. | 24, 26 | Pending | — |
| 29 | **Copy Requests CSV.** Compare distinct contacts, outcomes, filter reasons and corrections with demand. No private text or player names. | 21, 25, 26 | Pending | — |
| 30 | **Copy Competition CSV.** Compare distinct posts with market counts. Distinguish a genuine repeat from duplicate delivery. | 22, 26 | Pending | — |

### P2 · Mail, personal loot and advanced features

| # | Player outcome and proof | Needs | Approval | Stage |
| --- | --- | --- | --- | --- |
| 31 | **Register customer mail.** Review collected boxes, sender and confirmed attached tips, even with an empty letter or no tip. Persist separate custody across reloads. Require resolution of ambiguous copies before addon opening actions. | 08, 19 | Pending | — |
| 32 | **Return customer boxes.** Unlock identified customer items only. Review remaining counts, handle partial returns and confirm successful sends to the original sender. Canceled drafts change nothing. No automated opening, mailing or sale. | 17, 31 | Pending | — |
| 33 | **Track My boxes on every class.** Show personal lockbox and junkbox openings, received stacks and coins by box type in Stats. Test a non-rogue using the native bag interface after another player unlocks the box. On rogues, track unlocks separately and offer one verified personal pick or open per click with custody checks on every shortcut. | 01, 08, 32 | Pending | — |
| 34 | **Copy Personal Loot CSV on every class.** Reconcile collected quantities, partial loot, confirmed openings and coins with My boxes. Check the copy dialog on a character with personal access only. | 26, 33 | Pending | — |
| 35 | **Track Pick Pocket.** Show confirmed items and money for successful attempts. Distinguish rapid macros, changed targets, regular corpse loot and the later opening of a looted junkbox. | 33 | Pending | — |
| 36 | **Copy Pickpocketing CSV.** Reconcile successful looted pockets, stacks and currency without double counting. | 26, 35 | Pending | — |
| 37 | **Review statistics and activity.** Every class can review daily and lifetime personal box loot and clear its own history with confirmation. Rogues can also search jobs and review service and Pick Pocket totals. Verify export reconciliation, category isolation and protection of outstanding orders. | 26–30, 32, 34, 36 | Pending | — |
| 38 · Opt | **Allow a strict first invite.** Default OFF. Require explicit service intent, verified local customer, known sufficient skill, eligible channel, permissions, clear block and ignore checks and no previous attempt. Prove no automatic retry after manual attempts, decline, expiry, reload or reopen. Any uncertainty keeps the action manual. | 10, 13, 21, 25, 37 | Not selected | — |
| 39 | **Learn the addon.** A replayable tour, contextual help, settings shortcuts and recovery for a hidden bar guide the player through real controls. Touring cannot contact anyone or write business history. | 37 | Pending | — |
| 40 | **Install a verified local package.** Follow English install, backup, upgrade, privacy, data and troubleshooting instructions on a clean test copy. Validate the exact version, ZIP layout, notices and regression checklist. No publication. | 39 | Pending | — |

### Optional decisions outside the core sequence

**None approved.** Only 38 has a reserved slot. The others are candidates from the references. If requested, scope and number each separately before work. Core features must work without any of them.

| Candidate | Reason to defer |
| --- | --- |
| Strict first invite (38) | The only optional automation proposed. Never enable automatically. No keyword bypass, automatic decline or return invite. |
| LFG, Battle.net character resolution, closed-shop demand sampling | Extra sources and privacy exposure. Default to the selected English channels while open. |
| Capital arrival prompts with countdowns, minimap launcher, key bindings, demonstration cards | Useful conveniences after basic recovery, combat behavior and custody protections work. |
| Competitor alerts, local advertiser muting, ad attribution corrections and a Trade again shortcut | Require separate controls for notification, correction and contact. |
| Fishing chests, world footlockers, skill-up bands and per-box tip allocations | Need verified source data and attribution rules. Allocations must never appear as observed payments. |
| Legacy profile migration, version history, approved family icon and community links | Require explicit compatibility, rights and content decisions. |

**Excluded by design.** No public rankings, automatic promotion, hidden networking, automatic ad posting, automatic trade acceptance, automatic reinvites or opening customer boxes.

## Proposed architecture and folders

A small event handler reads WoW data and passes ordinary values to a decision function. The function determines what changed. The UI displays that result. Only the responsible feature records verified facts. For example, a chat line can update a card. Only a completed trade can update the in-person sales ledger. Reports read that ledger without changing it.

| Proposed path | Responsibility and when to introduce it |
| --- | --- |
| AGENTS.md, ROADMAP.md, docs/ | Rules, ordered work, evidence, data proposals and one numbered specification per requested slice. |
| WootyLockpickingV2/ | Isolated development addon folder. The matching manifest lists LJay as author and Wooty Lockpicking as display name. Disable the installed 0.8.5 addon for testing. Review the long-term package identity before distribution. |
| WootyLockpickingV2/Startup.lua | Minimal startup, class check and slash entry point. Pass a private namespace to files in explicit manifest order. |
| WootyLockpickingV2/UI/ | Start with Bar.lua alone. Add separate settings, cards, trade and report views as needed. Extract shared styles or controls once multiple views actually use them. |
| WootyLockpickingV2/Events/ | Introduce small adapters with the first service events. Check restrictions and normalize chat, trade, bag or mail inputs once. Keep click-dependent actions on the original player click. |
| WootyLockpickingV2/Features/ | Plain Lua decisions grouped by feature, such as Requests, Jobs, Trades, Mail or Loot. Prefer functions with explicit inputs, including time. Keep live chat and pending operations in session memory. |
| WootyLockpickingV2/Storage/ and Reports/ | Add persistence after a storage decision. Validate versioned records, isolate settings from history and keep each report a read-only projection. No database framework or second copy of totals. |
| tests/ and build.py | Outside the addon. Start with a small simulated client exercising real files in load order and one Python packaging entry point. Add only the fake events, clocks and fixtures required by approved features. |
| dist/ | Local test ZIP output only. Allowlist runtime files and needed notices. No source imports, test data, developer-only files, automatic deployment or uploads. |

### Decisions for the next session

- LJay approved the command behavior on 2026-12-28. In 02, **/wlp bar** always shows the rogue shop bar and **/wlp reset** restores its default position. In 04, **/wlp** opens settings and the Reset Position button uses the same action as the command. Position reset preserves scale and other preferences. Other classes keep personal access only.
- Installed Forever files indicate 1.60.1 build 71619, enUS. The development manifest targets interface 16001. Run **python build.py** using Python 3.12 and the local Lupa 2.6 Lua 5.1 runner. LJay confirmed both class paths in 0.1.0-dev.1.
- The first persistence discussion belongs to 04. The proposed rolling five-minute grouping, privacy choices and treatment of mail in reports are recorded in [DATA.md](docs/DATA.md). They are not schema approval.
