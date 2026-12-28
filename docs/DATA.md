# Proposed storage and CSV decisions

**Discussion draft · 2026-12-28 · No schema approved or implemented**

[Roadmap](../ROADMAP.md) · [Prior behavior and API risks](RESEARCH.md)

Slice 01 stores nothing. Before each persistence or CSV change, discuss the affected decisions with LJay. Record the approved grain, field names, types, allowed blanks, retention, migration and example totals here before writing that change. A grain is what one row represents. These proposals describe how to count facts, without committing to exact column layouts.

## Storage boundaries to discuss

| First need | Proposed scope | Decision still needed |
| --- | --- | --- |
| 04 settings | LJay approved saving bar position and scale per character. In 02 keep movement in memory for the session. In 04 the settings button and /wlp reset both restore the default position while preserving scale and other preferences. | Discuss the new variable name, position fields, scale limits, validation, retention and recovery before persistence. Keep the legacy profile and rollback data intact. |
| 18–25 business and market | Separate records for jobs, qualifying trade receipts, open intervals, confirmed posts, requests and competing offers. Summaries derive from retained records. Keep the minimum customer key for grouping. | Decide retention limits and how expiry affects lifetime totals, cross-reload matching, local name display, redaction and user-controlled clearing. No silent eviction or reconstruction. |
| 31–36 custody and loot | Keep open mail obligations separate from finished history and personal loot. Store only what is necessary to identify and return items. Keep pending loot comparisons transient. | Decide ownership evidence, recovery, completed mail retention and acceptable partial observations. Deleting history must never release a protected box. |
| Optional 38 | Automatic invitation requires reliable suppression of earlier attempts, including manual ones. A dismissed card, reload, cooldown, declined invite or history clear cannot grant another automatic attempt. | Agree on a minimal durable suppression record and how uncertainty is handled. If prior eligibility cannot be established safely, only manual invitations are available. |

Do not retain raw whispers, mail subjects or bodies, general chat archives, guild rosters, queried player profiles or account identifiers for analytics. Session-only location evidence expires. A local block list or an outstanding mail address has an operational purpose and is kept separate from report fields. Propose omitting player names, raw GUIDs, realm names and free-form chat in every default export. A local ID can still link activity. Explain that risk before copying.

## Rules common to all seven exports

- **Identifiers.** Assign a stable, opaque, locally unique ID at first confirmed creation. Use a per-profile dataset identifier and a non-reused sequence per record type. Never key rows by player name, timestamp, current bag slot or text alone. Resolve live people by trustworthy character identity, including realm. Preserve separate records for same-named characters. No automatic merging across profiles. New datasets after a reset must not collide with earlier exports.
- **Time.** Use observed UTC timestamps in ISO 8601 with a trailing Z and second precision. Durations are whole seconds. Record a sequence to order simultaneous observations. Use monotonic elapsed time within a session for timers. Reconcile across reloads only with trustworthy persisted identity and time. Do not guess missing endpoints or merge across an uncertain clock change. Display local dates in the UI and document the local day boundary.
- **Money.** All money columns end in _copper and hold nonnegative whole copper. One gold equals 10,000 copper. Zero means an observed zero. Blank means unknown or inapplicable. Keep advertised price, estimated vendor value and actual receipts distinct. Mark incomplete totals explicitly and sum only confirmed amounts.
- **Validation.** Require a valid ID, event type, source, applicable timestamp and consistent state. Reject conflicting identities, fractional amounts, negative quantities, impossible time order and duplicate keys. Do not silently discard suspect rows. Report an incomplete export or block it with an actionable reason. Do not fabricate a substitute row.
- **Delivery.** Proposed local, user-initiated, copyable UTF-8 CSV with one header, fixed column order, comma delimiters and consistent line endings. Escape quotes, commas and line breaks. Strip game formatting and protect spreadsheets from formula-like text. Split large copies on row boundaries with visible row counts. No automatic upload, chat or disk export.
- **Repeatability.** A report is a read-only snapshot, sorted by observation time and stable ID. Exporting twice changes nothing. Replace an earlier snapshot or update by key when comparing snapshots. Never append repeated snapshots as new activity. Scope schema revisions explicitly. Compare independent parsed totals against the UI and underlying confirmed records before accepting each report.

## Row contracts

The time fields below are UTC. The shared currency and validation rules apply even when a report contains no money.

| CSV and slice | One row and key | Time and currency | Required evidence and duplicate handling |
| --- | --- | --- | --- |
| **Sales · 26** | One completed in-person service visit, keyed by job_id. Store each contributing trade_id once internally. | First and last qualifying completion. Sum confirmed incoming tip_copper once per job. | At least one verified completed pick. Group by customer under the rule below. Further qualifying trades update the row. Confirmed box count excludes estimates. No mail, canceled trades or tip-only jobs. |
| **Shop Hours · 27** | One continuous open interval at a single city and meeting spot, keyed by interval_id under opening_id. | Opened and closed times, elapsed_seconds. No money columns proposed. | Open once. Repeated zone or flag events do not split. Confirmed location or spot change closes one interval and starts another at the same instant. Never overlap. Leave interrupted end and duration blank. Exclude unverified time from totals. |
| **My Ads · 28** | One confirmed own post to one destination, keyed by ad_id. | Confirmed send time. No earnings. Optional explicit suggested price in suggested_copper. | Match a deliberate send attempt to verified client evidence such as its own echo on the selected channel. Deduplicate the attempt and echo. Separate real posts, even within one second. Omit failed or unverifiable sends. |
| **Requests · 29** | One qualifying contact episode per customer, keyed by request_id. | First and last contact, optional outcome time. No money. | Repeated event IDs count once. Merge follow-ups into the active episode. Retain preference-hidden demand with a reason. Separate invite status from service outcome. Exclude blocked, ignored, corrected and unconfirmed generic contacts. No chat text. |
| **Competition · 30** | One recognized competing service offer per source post and destination, keyed by offer_id. | Observed time. Only a clearly stated fixed offer may supply asking_copper. | Deduplicate delivery using the session and source line identity. Retain real reposts. Require an actual offer, exclude own posts, whispers, item sales and recruitment. No inferred class, location, price or income. |
| **Personal Loot · 34** | One distinct received item type per personal container episode, keyed by container_id and item key. A confirmed action with no item detail gets one summary row. | Observed unlock, opening and receipt times where available. Actual coin_copper once per episode. | Require personal ownership and verified action. Sum confirmed increases by item within the episode. Preserve distinct unidentified receipts with stable keys. Reopening the same partially looted box must not count a second opening. |
| **Pickpocketing · 36** | One distinct item type per confirmed looted pocket, keyed by pocket_id and item key. One summary row for a coin-only receipt. | Successful cast and receipt times. Actual coin_copper once per pocket. | Require a successful player cast plus attributable loot. Match cast and target evidence. A later distinct cast on the same NPC gets a new ID. Exclude failures, mere attempts, corpse loot, trades and opening a collected junkbox. |

## Boundary decisions to verify

### Sales and mail

Use a **rolling inclusive 300 seconds** from the last qualifying completed trade for that same customer, following the prior [service behavior](https://github.com/RayofData/WootyLockpicking/blob/f31aa23a9c53f340dc08143a6f1238dd982ed97c/README.txt). Interleaved customers keep independent clocks. A qualifying money-only follow-up updates the tip and clock, never the count of picks. Require exact partner, completed transfer, incoming money only, one eligible visit and affirmative service context. When context is ambiguous, leave it unattributed unless explicitly reconciled by the player. Reject mixed goods, outgoing money, changed partner, canceled or unrelated trades.

A confirmed completion at 12:00 and another at 12:05 for the same customer form one job. At 12:10:01 the next completed pick starts a new job, assuming no intervening qualifying trade. An unmatched payment at that time cannot start a job. A duplicate success signal cannot extend a clock. If a late event could belong to either of two trades, withhold settlement until resolved.

**Mail stays in its own order view**, outside these seven exports and in-person totals. This deliberately changes the old Sales behavior and needs confirmation before storage work. A mail order has its own order ID and identified items, with no five-minute grouping. Do not infer payment from a disappearing attachment or an unrelated letter. No addon path opens a customer box. Only confirmed matched returns reduce outstanding quantities. Native bag actions and other addons are outside this protection.

### Demand and advertising

- Propose one active request per verified customer until completion, explicit correction, expiry or shop close. Propose 15 minutes of inactivity as an initial expiry for discussion. Hiding a card does not end it. Exclude a corrected false positive from demand while preserving any independently confirmed sale.
- A short whisper after an ad may create a review card. It becomes demand only with independent service evidence or explicit confirmation. Preserve the first contact origin. A public buyer followed by a whisper stays organic.
- Propose a two-minute reply window measured from a confirmed post and a 30-second minimum pause per destination, both subject to client checks and settings review. Expire the window at its deadline. A later post starts a fresh window for new contacts. Closing ends the window without clearing a cooldown. Never let a later ad claim an earlier customer.
- For chat, prefer a nonzero client line ID scoped to session and event source. If it is missing, use corroborated delivery identity only. Same wording alone is insufficient to collapse two real posts. If unique attribution is impossible, flag the gap instead of counting a guessed event.

### Loot reconciliation

Every class can record and review personal lockbox and junkbox loot and copy Personal Loot CSV. Propose per-character totals for the first version, subject to the storage discussion. Keep the character's own receipts separate from rogue service, customer mail and Pick Pocket records. A rogue's personal box follows the same evidence rules as any other character's.

For example, a mage has a rogue unlock a personal box, then opens it from a bag with the addon window hidden. Count one confirmed opening and the mage's verified items and copper. Leave the mage's unlock field blank when the unlock was performed elsewhere. Check a reload and a switch back to the rogue for duplicate or misattributed receipts. A lockbox acquired through Pick Pocket contributes its later contents only to Personal Loot.

For both loot exports, keep a stable summary key for episodes without item detail. On a later confirmed item, replace the summary in the next snapshot. Put the episode count, action flags and coin amount on one deterministic first row only. Leave repeat amounts blank. Include observed stack quantity per item row. An unknown coin amount stays blank on every row. Separate known vendor estimates from received currency if estimates are ever approved.

A box producing three of one item and two of another plus 215 copper yields two rows, five units, one opening and 215 copper total. A slot clear, chat receipt and matching inventory increase for the same stack are three observations of one receipt. An increase in player wealth alone supplies no evidence of its source.

Exercise instant autoloot with missing slots, manual and macro use, canceled casts, partially collected stacks, delayed coin, changed targets, identical consecutive boxes, duplicated events, and simultaneous mail, vendor, trade or group loot. Tie observations to the correct action and known source or mark the amount unknown. Distinguish an observed unlock without an observed opening from an empty container. Do not invent an episode for an unverified attempt.
