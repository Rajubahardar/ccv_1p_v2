# PHASE BLUEPRINT: `T8` — LinkedIn ToS-Safe Launch Kit

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `SocialMedia`
- **Editable Construction Zone (Allowed Wall):** `linkedin_kit`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `8` total (`4` deterministic 0-token, `4` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T8` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `linkedin_kit`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T7.09`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T7.09` | `T7` | T7 Sign-off (GitHub kit audited) | `README.md` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T8.01` (cpu_shell)
- **Wave 2** (2 task(s)): `T8.02` (llm_io), `T8.03` (llm_io)
- **Wave 3** (2 task(s)): `T8.04` (cpu_shell), `T8.06` (llm_io)
- **Wave 4** (1 task(s)): `T8.05` (llm_io)
- **Wave 5** (1 task(s)): `T8.07` (cpu_shell)
- **Wave 6** (1 task(s)): `T8.08` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T8.01` | Extract verified metrics block for social posts | `cpu_shell` | `deterministic` | `T7.09` | `linkedin_kit` | `dir_exists` | 240s / 2 |
| `T8.02` | Draft Post A (technical engineering breakdown) | `llm_io` | `llm_micro` | `T8.01` | `linkedin_kit/post_a.md` | `file_exists` | 240s / 2 |
| `T8.03` | Draft Post B (bug/fix engineering story) | `llm_io` | `llm_micro` | `T8.01` | `linkedin_kit/post_b.md` | `file_exists` | 240s / 2 |
| `T8.04` | Build 4:5 carousel PDF | `cpu_shell` | `deterministic` | `T8.02` | `linkedin_kit` | `glob_count` | 240s / 2 |
| `T8.05` | Generate alt text for visual attachments | `llm_io` | `llm_micro` | `T8.04` | `linkedin_kit/alt_text.md` | `file_exists` | 240s / 2 |
| `T8.06` | Draft first-comment link block | `llm_io` | `llm_micro` | `T8.02` | `linkedin_kit/first_comment.txt` | `file_exists` | 240s / 2 |
| `T8.07` | Validate linkedin_kit/content.json schema | `cpu_shell` | `deterministic` | `T8.02, T8.03, T8.05, T8.06` | `linkedin_kit/content.json` | `json_fields` | 240s / 2 |
| `T8.08` | T8 Sign-off (Social kit ready) | `cpu_shell` | `deterministic` | `T8.07` | `linkedin_kit/content.json` | `file_exists` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T8.01` — Extract verified metrics block for social posts
- **Owner / Lane / Mode:** `SocialMedia` | `cpu_shell` | `deterministic`
- **Dependencies:** `T7.09`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["linkedin_kit"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Extract verified metrics block for social posts'. Produce/verify linkedin_kit and stop immediately once the validator contract passes. Never edit files outside linkedin_kit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.02` — Draft Post A (technical engineering breakdown)
- **Owner / Lane / Mode:** `SocialMedia` | `llm_io` | `llm_micro`
- **Dependencies:** `T8.01`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit/post_a.md`
- **Validator Contract:** `{"type": "file_exists", "path": "linkedin_kit/post_a.md", "min_bytes": 150}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Draft Post A (technical engineering breakdown)'. Produce/verify linkedin_kit/post_a.md and stop immediately once the validator contract passes. Never edit files outside linkedin_kit/post_a.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.03` — Draft Post B (bug/fix engineering story)
- **Owner / Lane / Mode:** `SocialMedia` | `llm_io` | `llm_micro`
- **Dependencies:** `T8.01`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit/post_b.md`
- **Validator Contract:** `{"type": "file_exists", "path": "linkedin_kit/post_b.md", "min_bytes": 150}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Draft Post B (bug/fix engineering story)'. Produce/verify linkedin_kit/post_b.md and stop immediately once the validator contract passes. Never edit files outside linkedin_kit/post_b.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.04` — Build 4:5 carousel PDF
- **Owner / Lane / Mode:** `SocialMedia` | `cpu_shell` | `deterministic`
- **Dependencies:** `T8.02`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit`
- **Validator Contract:** `{"type": "glob_count", "pattern": "linkedin_kit/*.pdf", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Build 4:5 carousel PDF'. Produce/verify linkedin_kit and stop immediately once the validator contract passes. Never edit files outside linkedin_kit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.05` — Generate alt text for visual attachments
- **Owner / Lane / Mode:** `SocialMedia` | `llm_io` | `llm_micro`
- **Dependencies:** `T8.04`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit/alt_text.md`
- **Validator Contract:** `{"type": "file_exists", "path": "linkedin_kit/alt_text.md", "min_bytes": 60}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Generate alt text for visual attachments'. Produce/verify linkedin_kit/alt_text.md and stop immediately once the validator contract passes. Never edit files outside linkedin_kit/alt_text.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.06` — Draft first-comment link block
- **Owner / Lane / Mode:** `SocialMedia` | `llm_io` | `llm_micro`
- **Dependencies:** `T8.02`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit/first_comment.txt`
- **Validator Contract:** `{"type": "file_exists", "path": "linkedin_kit/first_comment.txt", "min_bytes": 30}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Draft first-comment link block'. Produce/verify linkedin_kit/first_comment.txt and stop immediately once the validator contract passes. Never edit files outside linkedin_kit/first_comment.txt.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.07` — Validate linkedin_kit/content.json schema
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T8.02, T8.03, T8.05, T8.06`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit/content.json`
- **Validator Contract:** `{"type": "json_fields", "path": "linkedin_kit/content.json"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Validate linkedin_kit/content.json schema'. Produce/verify linkedin_kit/content.json and stop immediately once the validator contract passes. Never edit files outside linkedin_kit/content.json.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T8.08` — T8 Sign-off (Social kit ready)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T8.07`
- **Allowed Repair Scope (Only Editable Paths):** `linkedin_kit`
- **Validator Contract:** `{"type": "file_exists", "path": "linkedin_kit/content.json", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T8 Sign-off (Social kit ready)'. Produce/verify linkedin_kit/content.json and stop immediately once the validator contract passes. Never edit files outside linkedin_kit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

## 6. Surgical "Fix Only the Window" Failure-Mode Matrix

When any micro-task fails its validator, the Site Supervisor follows a strict 3-level escalation ladder — **never** resetting the whole phase:

| Level | Trigger | Action | Files Allowed to Change | Files Strictly Locked |
| :---: | :--- | :--- | :--- | :--- |
| **L1** | Known deterministic fault (missing dir, stray `.lck` / `test_*.cir`, CSV hash mismatch, stale `erc.json`/`drc.json`, single SPICE deck, stuck `queue.json`) | Run targeted Python/CLI auto-fixer immediately (0 LLM tokens) | Exact broken file or `_scratch_archive/` | All other `PASS` artifacts in this & upstream phases |
| **L2** | Code/content/assertion defect after L1 (or no L1 rule) | Emit `site_state/work_orders/WO_<id>_try<N>.md` with failing assertion + tail logs; launch tiny fresh repair session (max 2 tries) | ONLY `repair_scope` of `<id>` | Every locked SHA-256 file outside `repair_scope` (auto-restored on drift!) |
| **L3** | Still failing after max retries OR missing external tool | Mark ONLY `<id>` and its strict transitive dependents `paused_branch`; keep all independent branches running; send ONE Telegram alert | None (awaits `/skill site fix`) | Whole project preserved at last green checkpoint |

### 6.1 Phase-Specific Hard Guardrails (Lessons Learned from `ccv_1p_v2` & `hetauda_400kv_substation`)
- **No Zombie Background Edits:** Always pass an explicit short `--session-id` with wall-clock timeout; never spawn overlapping Gateway embedded runs against the same project directory.
- **Real Tool Outputs Only:** Parse JSON severity (`severity == 'error'`) for KiCad ERC/DRC — never count info/warning lines as errors or hide errors behind string scraping.
- **No Stale v1 Parity Bugs:** Sync CSVs with SHA-256 check (`results/` -> `report_kit/`); archive stale files to `_archive_stale/` before copying.
- **PowerShell 5.1 Safe Quoting:** Single-line prompts without unescaped double quotes; UTF-8 without BOM for all JSON files; never leave `queue.json` stuck in `pending` when `autopilot_worker.ps1` expects `queued`.
- **Physical Safety First (HV Projects):** Prototype auto-routed traces pass DRC cleanly but MUST be widened (2 oz Cu / busbars) with verified >=8.0 mm IEC 61010/62368 creepage slots and verified datasheet pad pitch/drills (`F1`, `Cf1`, `H1-H4` class) at `T9` before physical fabrication.

## 7. Supervisor Exit Sign-Off Contract

Phase `T8` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `8` micro-tasks in `T8` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T8.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T8`
