# PHASE BLUEPRINT: `T1` — Research, Literature & Engineering Spec

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `Researcher`
- **Editable Construction Zone (Allowed Wall):** `00_spec & 01_research`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `12` total (`4` deterministic 0-token, `8` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T1` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `00_spec & 01_research`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (none — entry phase) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

This is the entry phase (`T1`) with zero upstream dependencies. Confirm disk space, Python 3.9+, and OpenClaw Gateway availability (`127.0.0.1:18789`) for LLM micro-tasks.

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T1.01` (cpu_shell)
- **Wave 2** (1 task(s)): `T1.02` (llm_io)
- **Wave 3** (1 task(s)): `T1.03` (llm_io)
- **Wave 4** (2 task(s)): `T1.04` (llm_io), `T1.06` (llm_io)
- **Wave 5** (3 task(s)): `T1.05` (cpu_shell), `T1.07` (llm_io), `T1.08` (llm_io)
- **Wave 6** (1 task(s)): `T1.09` (llm_io)
- **Wave 7** (1 task(s)): `T1.10` (llm_io)
- **Wave 8** (1 task(s)): `T1.11` (cpu_shell)
- **Wave 9** (1 task(s)): `T1.12` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T1.01` | Create project directory scaffold | `cpu_shell` | `deterministic` | `—` | `.commander`, `00_spec` | `dir_exists` | 30s / 2 |
| `T1.02` | Write topic query & keyword plan | `llm_io` | `llm_micro` | `T1.01` | `01_research/search_plan.md` | `file_exists` | 240s / 2 |
| `T1.03` | Fetch or collect candidate papers metadata | `llm_io` | `llm_micro` | `T1.02` | `01_research/topic_digest.csv` | `csv_rows` | 240s / 2 |
| `T1.04` | Compile references.bib entries | `llm_io` | `llm_micro` | `T1.03` | `01_research/references.bib` | `bib_quality` | 240s / 2 |
| `T1.05` | Audit BibTeX uniqueness & 4-digit years | `cpu_shell` | `deterministic` | `T1.04` | `01_research/references.bib` | `bib_quality` | 240s / 2 |
| `T1.06` | Extract governing physics & equations | `llm_io` | `llm_micro` | `T1.03` | `00_spec/equations.md` | `file_exists` | 240s / 2 |
| `T1.07` | Build component stress & derating table | `llm_io` | `llm_micro` | `T1.06` | `00_spec/derating.csv` | `csv_rows` | 240s / 2 |
| `T1.08` | Compile IEC 61010/62368 safety & creepage budget | `llm_io` | `llm_micro` | `T1.06` | `00_spec/safety_budget.md` | `file_exists` | 240s / 2 |
| `T1.09` | Draft acceptance thresholds JSON (spec_targets.json) | `llm_io` | `llm_micro` | `T1.06, T1.07` | `00_spec/spec_targets.json` | `json_fields` | 240s / 2 |
| `T1.10` | Synthesize canonical 00_spec/SPEC.md | `llm_io` | `llm_micro` | `T1.05, T1.07, T1.08, T1.09` | `00_spec/SPEC.md` | `file_exists` | 240s / 2 |
| `T1.11` | Verify SPEC.md has no forbidden TBDs/placeholders | `cpu_shell` | `deterministic` | `T1.10` | `00_spec/SPEC.md` | `regex` | 240s / 2 |
| `T1.12` | T1 Sign-off & freeze spec snapshot | `cpu_shell` | `deterministic` | `T1.11` | `00_spec/SPEC.md` | `file_exists` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T1.01` — Create project directory scaffold
- **Owner / Lane / Mode:** `SiteScaffold` | `cpu_shell` | `deterministic`
- **Dependencies:** `NONE`
- **Allowed Repair Scope (Only Editable Paths):** `.commander, 00_spec, 01_research`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["00_spec", "01_research", "hardware/audit", "spice", "chip", "report_kit"]}`
- **Direct Deterministic Command:** `python -c import pathlib; [pathlib.Path(d).mkdir(parents=True, exist_ok=True) for d in ['.commander','00_spec','01_research','models','scripts','tests','results','plots','hardware/audit','hardware/fab/gerbers','hardware/_scratch_archive','spice/plots','chip/audit','blender','report_kit','linkedin_kit','site_state']]`
- **Worker Prompt / Specification:** Ensure all canonical workspace subdirectories exist without touching existing files.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.02` — Write topic query & keyword plan
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.01`
- **Allowed Repair Scope (Only Editable Paths):** `01_research/search_plan.md`
- **Validator Contract:** `{"type": "file_exists", "path": "01_research/search_plan.md", "min_bytes": 120}`
- **Worker Prompt / Specification:** Write 5 IEEE/arXiv search queries, exclusion keywords, and target standards for: Adopted existing project ccv_1p_v2
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.03` — Fetch or collect candidate papers metadata
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.02`
- **Allowed Repair Scope (Only Editable Paths):** `01_research/topic_digest.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "01_research/topic_digest.csv", "min_rows": 6}`
- **Worker Prompt / Specification:** Populate 01_research/topic_digest.csv with verified paper metadata (title, year, authors, venue, key metric). Zero fabricated DOIs.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.04` — Compile references.bib entries
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.03`
- **Allowed Repair Scope (Only Editable Paths):** `01_research/references.bib`
- **Validator Contract:** `{"type": "bib_quality", "path": "01_research/references.bib", "min_entries": 8}`
- **Worker Prompt / Specification:** Create clean BibTeX entries with unique keys and 4-digit publication years matching topic_digest.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.05` — Audit BibTeX uniqueness & 4-digit years
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T1.04`
- **Allowed Repair Scope (Only Editable Paths):** `01_research/references.bib`
- **Validator Contract:** `{"type": "bib_quality", "path": "01_research/references.bib", "min_entries": 8}`
- **Worker Prompt / Specification:** Verify no duplicate citation keys and all entries contain 4-digit years.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.06` — Extract governing physics & equations
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.03`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/equations.md`
- **Validator Contract:** `{"type": "file_exists", "path": "00_spec/equations.md", "min_bytes": 300}`
- **Worker Prompt / Specification:** Derive steady-state & transient equations, harmonic/ripple bounds, and thermal loss formulas with SI units.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.07` — Build component stress & derating table
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.06`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/derating.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "00_spec/derating.csv", "min_rows": 6}`
- **Worker Prompt / Specification:** Tabulate voltage/current/thermal ratings, operating peaks, and derating margins (no placeholder TBD values).
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.08` — Compile IEC 61010/62368 safety & creepage budget
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.06`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/safety_budget.md`
- **Validator Contract:** `{"type": "file_exists", "path": "00_spec/safety_budget.md", "min_bytes": 200}`
- **Worker Prompt / Specification:** State voltage class, pollution degree, overvoltage category, creepage/clearance targets, and isolation barrier specs.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.09` — Draft acceptance thresholds JSON (spec_targets.json)
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.06, T1.07`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/spec_targets.json`
- **Validator Contract:** `{"type": "json_fields", "path": "00_spec/spec_targets.json"}`
- **Worker Prompt / Specification:** Write machine-readable numeric pass/fail thresholds (efficiency, THD, ripple, overshoot, settling, creepage).
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.10` — Synthesize canonical 00_spec/SPEC.md
- **Owner / Lane / Mode:** `Researcher` | `llm_io` | `llm_micro`
- **Dependencies:** `T1.05, T1.07, T1.08, T1.09`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/SPEC.md`
- **Validator Contract:** `{"type": "file_exists", "path": "00_spec/SPEC.md", "min_bytes": 800}`
- **Worker Prompt / Specification:** Assemble complete SPEC.md combining goals, equations, derating, safety budget, test matrix, and verification gates.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.11` — Verify SPEC.md has no forbidden TBDs/placeholders
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T1.10`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/SPEC.md`
- **Validator Contract:** `{"type": "regex", "path": "00_spec/SPEC.md", "must_not_match": ["\\bLOREM IPSUM\\b", "\\bINSERT_HERE\\b"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify SPEC.md has no forbidden TBDs/placeholders'. Produce/verify 00_spec/SPEC.md and stop immediately once the validator contract passes. Never edit files outside 00_spec/SPEC.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T1.12` — T1 Sign-off & freeze spec snapshot
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T1.11`
- **Allowed Repair Scope (Only Editable Paths):** `00_spec/SPEC.md`
- **Validator Contract:** `{"type": "file_exists", "paths": ["00_spec/SPEC.md", "01_research/references.bib"], "min_bytes": 100}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T1 Sign-off & freeze spec snapshot'. Produce/verify 00_spec/SPEC.md and stop immediately once the validator contract passes. Never edit files outside 00_spec/SPEC.md.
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

Phase `T1` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `12` micro-tasks in `T1` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T1.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T1`
