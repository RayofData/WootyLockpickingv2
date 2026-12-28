# Wooty Lockpicking engineering rules

**Author LJay · English WoW Forever · Lua · /wlp**

Build a fresh, understandable addon for players tracking personal lockbox loot on any class and for rogues running a lockpicking service. Explain behavior, assumptions and results in plain English to a maintainer with a Python and data science background. Never require the maintainer to read Lua to understand a decision.

## Resume before changing anything

1. Read this file, [ROADMAP.md](ROADMAP.md), the relevant numbered file in [docs/slices](docs/slices/) and [research notes](docs/RESEARCH.md). Read [data proposals](docs/DATA.md) before any records, settings, migrations, statistics or exports.
2. Check the current workspace and the user's latest instructions. Identify the one approved slice, stage, acceptance criteria, outstanding decisions and last evidence. If approval is missing, limit work to the requested planning. If records conflict, reconcile them against the user's instructions before acting.
3. Keep a single slice active. Plan it, present scope and obtain LJay's explicit approval **before Build**. Roadmap approval alone does not approve any slice. Ask necessary questions together with lettered choices. Never begin the next slice automatically.

## Exactly four development stages

Planning and approval are separate decisions outside development. Record approval, date and scope separately. An empty current stage means approval has not yet activated a slice.

| Stage | Meaning and exit condition |
| --- | --- |
| **Build** | Approved work is unstarted. Read the agreed plan, identify dependencies and list what needs investigation. Move to Verify before implementation. |
| **Verify** | Investigate the required behavior, relevant prior notes, Forever APIs, restrictions and failure cases. Document evidence, uncertainties and test strategy. Discuss any storage or CSV changes and record the decision before implementation. Resolve scope changes with LJay. |
| **Finish** | Use those findings to implement the complete approved player workflow, including failure paths, offline checks, packaging and documentation. Run applicable live checks, or record what still needs live verification. Keep work here while required acceptance evidence is missing. |
| **Finished** | The approved criteria are satisfied, evidence and decisions are recorded, and no work remains for this slice. Synchronize the roadmap and specification, report results, then stop. |

For each slice, create one numbered specification when requested. Include objective and user story, scope and exclusions, dependencies, proposed approach, file responsibilities, measurable acceptance criteria, automated cases, in-game steps, risks, questions, approval and current stage. Link research relied upon and keep a short dated log of decisions, regressions, checks and remaining work. Update the roadmap and specification together at each transition. Re-read the relevant notes during Finish and before marking Finished.

## Engineering practice

- Keep the work folder separate from the installed game. Respect existing files, the previous addon and its saved data. No automatic import, installation, migration, reset, deletion or overwrite. Keep test packages local. Do not initialize Git, create branches, commit, push, publish or release without explicit permission. A test build is never a release approval.
- Use Wooty Portals for workflow and design, Deadbolt for behavior and the previous main branch for edge cases. Do not import their codebases, starters, media or tests. Respect the [attribution notes](docs/RESEARCH.md). No unapproved network features, external messaging or data sharing.
- Use a private addon namespace, clear names, short functions and explicit load order. Keep WoW event/API handling, decision logic, display and persistence separate. Introduce modules when there is a real caller. Avoid frameworks, general event buses, global state and unrelated cleanup. Use the screenshot's design as recorded in the research notes.
- Verify against the **Forever** client. Record build, interface, locale and source revision. Treat client restrictions, missing data, secret values and load timing explicitly. Never bypass protected actions or defer a player's click into an unsolicited action.
- Prefer small, deterministic offline Lua tests using a thin fake client and a controlled clock. Cover positive, negative, exact boundaries, duplicate events, stale callbacks, cancellation, reordered events and reloads as applicable. For a bug, demonstrate a failing regression first, fix the cause, then rerun the full suite. Keep examples synthetic.
- Maintain a single local **python build.py** entry point after Slice 01 is approved. Check production files in manifest order, run offline checks and produce a repeatable allowlisted test ZIP. Exclude tests, private data, machine paths and development files. Never install or publish as a build side effect.
- Report offline results, live results and unverified assumptions separately. A passing simulation cannot establish actual client behavior. When client evidence differs, update the notes, regression and implementation. Record exact package version and reproducible steps.

## Player control and data accuracy

- Every class gets /wlp and, when available, personal box loot statistics and the Personal Loot export. Track verified personal openings independently of shop state, window visibility, lockpicking skill and who unlocked the box.
- Enable shop, customer service, Pick Lock, Pick Pocket and business reporting only for a verified ROGUE. Apply the class check to navigation, controls, command dispatch, event registration, data access and actions. Treat missing class evidence as personal access only. Start each session with the shop closed. Check rogue → other class → rogue transitions for stale controls and mixed totals.
- Separate listening, board visibility, notifications, invitations and reporting. Reject self, disabled channels, blocked or ignored sources, unrelated chat, recruitment and item sales. Separate offers from customers. Recheck eligibility and identity immediately before an action. Unknown facts stay unknown.
- Ads and trade acceptance always require the player's deliberate action. Keep invitations manual unless the separate strict option is approved and explicitly enabled. Default **OFF**. No ambiguous, keyword-only or ad-window-only auto-invites. Never automatically reinvite, retry or decline invitations. Respect combat, group, channel, location, skill, block and ignore checks.
- Record a sale only from verified completed service. Group qualifying trades for the same customer within five minutes. Estimates, requests, invitations, suggested prices, pending money, an unlock click or a closed window cannot create sales. Never infer a payment from a balance change alone.
- Keep customer mail orders separate. Never offer to open customer items. Unresolved ownership blocks addon opening actions, including key bindings. Distinguish unlocks, openings and actual loot. Never manufacture missing events, money or quantities. Exercise instant autoloot, macros, interruptions and rapid consecutive actions.
- Minimize stored data. Keep private conversations ephemeral, avoid mail bodies and raw chat logs, and keep exports local and intentional. Discuss storage scope, retention, identifiers, deduplication, validation, migrations and export compatibility with LJay before implementing or changing them. Record agreed contracts in the data notes.
