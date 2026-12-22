# PHASE BLUEPRINT: `T2a` — Simulink Model Build & Static Checks

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `SimulinkEngineer`
- **Editable Construction Zone (Allowed Wall):** `models & scripts`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `11` total (`3` deterministic 0-token, `8` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`, `mutex_matlab`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T2a` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `models & scripts`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T1.12`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T1.12` | `T1` | T1 Sign-off & freeze spec snapshot | `00_spec/SPEC.md` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T2a.01` (cpu_shell)
- **Wave 2** (1 task(s)): `T2a.02` (llm_io)
- **Wave 3** (1 task(s)): `T2a.03` (llm_io)
- **Wave 4** (1 task(s)): `T2a.04` (llm_io)
- **Wave 5** (3 task(s)): `T2a.05` (cpu_shell), `T2a.06` (llm_io), `T2a.10` (llm_io)
- **Wave 6** (2 task(s)): `T2a.07` (llm_io), `T2a.08` (llm_io)
- **Wave 7** (1 task(s)): `T2a.09` (mutex_matlab)
- **Wave 8** (1 task(s)): `T2a.11` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T2a.01` | Confirm MATLAB/Simulink scripts directory | `cpu_shell` | `deterministic` | `T1.12` | `scripts` | `dir_exists` | 240s / 2 |
| `T2a.02` | Create plant parameter initializer (init_params.m) | `llm_io` | `llm_micro` | `T2a.01` | `scripts/init_params.m` | `file_exists` | 240s / 2 |
| `T2a.03` | Create control/firing logic script | `llm_io` | `llm_micro` | `T2a.02` | `scripts/design_controller.m` | `file_exists` | 240s / 2 |
| `T2a.04` | Author real sps_lib model builder script | `llm_io` | `llm_micro` | `T2a.02, T2a.03` | `scripts/build_model.m` | `glob_count` | 240s / 2 |
| `T2a.05` | Static check: zero behavioral plant bypass | `cpu_shell` | `deterministic` | `T2a.04` | `scripts` | `glob_count` | 240s / 2 |
| `T2a.06` | Write corner sweep script (run_corners.m) | `llm_io` | `llm_micro` | `T2a.04` | `scripts/run_corners.m` | `glob_count` | 240s / 2 |
| `T2a.07` | Write sweep verification script (verify_sweep.m) | `llm_io` | `llm_micro` | `T2a.06` | `scripts/verify_sweep.m` | `glob_count` | 240s / 2 |
| `T2a.08` | Write MATLAB unit test suite (tests/test_*.m) | `llm_io` | `llm_micro` | `T2a.04, T2a.06` | `tests` | `glob_count` | 240s / 2 |
| `T2a.09` | Run MATLAB checkcode static lint (notes=0) | `mutex_matlab` | `llm_micro` | `T2a.05, T2a.07, T2a.08` | `.commander/checkcode.log` | `file_exists` | 240s / 2 |
| `T2a.10` | Verify solver type, sample time & stiffness settings | `llm_io` | `llm_micro` | `T2a.04` | `scripts` | `glob_count` | 240s / 2 |
| `T2a.11` | T2a Sign-off (model scripts ready) | `cpu_shell` | `deterministic` | `T2a.09, T2a.10` | `scripts` | `glob_count` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T2a.01` — Confirm MATLAB/Simulink scripts directory
- **Owner / Lane / Mode:** `SiteScaffold` | `cpu_shell` | `deterministic`
- **Dependencies:** `T1.12`
- **Allowed Repair Scope (Only Editable Paths):** `scripts`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["models", "scripts", "tests", "results", "plots"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Confirm MATLAB/Simulink scripts directory'. Produce/verify scripts and stop immediately once the validator contract passes. Never edit files outside scripts.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.02` — Create plant parameter initializer (init_params.m)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.01`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/init_params.m`
- **Validator Contract:** `{"type": "file_exists", "path": "scripts/init_params.m", "min_bytes": 150}`
- **Worker Prompt / Specification:** Define all SI electrical/control constants matching 00_spec/SPEC.md; zero magic numbers inside model builder.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.03` — Create control/firing logic script
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.02`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/design_controller.m`
- **Validator Contract:** `{"type": "file_exists", "path": "scripts/design_controller.m", "min_bytes": 150}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Create control/firing logic script'. Produce/verify scripts/design_controller.m and stop immediately once the validator contract passes. Never edit files outside scripts/design_controller.m.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.04` — Author real sps_lib model builder script
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.02, T2a.03`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/build*.m`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/build*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Wire real sps_lib/Simscape Electrical blocks via PortHandles ONLY. Never substitute behavioral MATLAB Function plant bypass.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.05` — Static check: zero behavioral plant bypass
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2a.04`
- **Allowed Repair Scope (Only Editable Paths):** `scripts`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/build*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Scan scripts/build*.m to ensure real sps_lib blocks are wired and no behavioral bypass flags exist.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.06` — Write corner sweep script (run_corners.m)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.04`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/*corner*.m`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/*corner*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Write corner sweep script (run_corners.m)'. Produce/verify scripts/run_corners.m and stop immediately once the validator contract passes. Never edit files outside scripts/*corner*.m.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.07` — Write sweep verification script (verify_sweep.m)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.06`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/verify*.m`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/verify*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Write sweep verification script (verify_sweep.m)'. Produce/verify scripts/verify_sweep.m and stop immediately once the validator contract passes. Never edit files outside scripts/verify*.m.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.08` — Write MATLAB unit test suite (tests/test_*.m)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.04, T2a.06`
- **Allowed Repair Scope (Only Editable Paths):** `tests`
- **Validator Contract:** `{"type": "glob_count", "pattern": "tests/test*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Write MATLAB unit test suite (tests/test_*.m)'. Produce/verify tests and stop immediately once the validator contract passes. Never edit files outside tests.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.09` — Run MATLAB checkcode static lint (notes=0)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2a.05, T2a.07, T2a.08`
- **Allowed Repair Scope (Only Editable Paths):** `scripts, tests`
- **Validator Contract:** `{"type": "file_exists", "path": ".commander/checkcode.log", "min_bytes": 1}`
- **Worker Prompt / Specification:** Run checkcode on scripts/*.m and tests/*.m; fix only flagged lines until checkcode notes=0.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.10` — Verify solver type, sample time & stiffness settings
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2a.04`
- **Allowed Repair Scope (Only Editable Paths):** `scripts/build*.m`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/build*.m", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify solver type, sample time & stiffness settings'. Produce/verify scripts and stop immediately once the validator contract passes. Never edit files outside scripts/build*.m.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2a.11` — T2a Sign-off (model scripts ready)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2a.09, T2a.10`
- **Allowed Repair Scope (Only Editable Paths):** `scripts`
- **Validator Contract:** `{"type": "glob_count", "pattern": "scripts/*.m", "min_count": 3}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T2a Sign-off (model scripts ready)'. Produce/verify scripts and stop immediately once the validator contract passes. Never edit files outside scripts.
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

Phase `T2a` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `11` micro-tasks in `T2a` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T2a.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T2a`
