# PHASE BLUEPRINT: `T2b` — Simulink Execution, Corners & Unit Tests

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `SimulinkEngineer`
- **Editable Construction Zone (Allowed Wall):** `results & plots`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `9` total (`3` deterministic 0-token, `6` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `mutex_matlab`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T2b` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `results & plots`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T2a.11`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T2a.11` | `T2a` | T2a Sign-off (model scripts ready) | `scripts` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T2b.01` (mutex_matlab)
- **Wave 2** (1 task(s)): `T2b.02` (mutex_matlab)
- **Wave 3** (1 task(s)): `T2b.03` (mutex_matlab)
- **Wave 4** (1 task(s)): `T2b.04` (mutex_matlab)
- **Wave 5** (3 task(s)): `T2b.05` (mutex_matlab), `T2b.06` (mutex_matlab), `T2b.07` (cpu_shell)
- **Wave 6** (1 task(s)): `T2b.08` (cpu_shell)
- **Wave 7** (1 task(s)): `T2b.09` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T2b.01` | Build & save Simulink .slx model | `mutex_matlab` | `llm_micro` | `T2a.11` | `models` | `glob_count` | 420s / 2 |
| `T2b.02` | Verify model compiles with zero algebraic-loop errors | `mutex_matlab` | `llm_micro` | `T2b.01` | `.commander/matlab_pipeline.log` | `file_exists` | 360s / 2 |
| `T2b.03` | Run nominal operating point simulation | `mutex_matlab` | `llm_micro` | `T2b.02` | `results/nominal_metrics.csv` | `csv_rows` | 360s / 2 |
| `T2b.04` | Run multi-corner sweep (>= 6 corners) | `mutex_matlab` | `llm_micro` | `T2b.03` | `results/corner_sweep.csv` | `csv_rows` | 480s / 2 |
| `T2b.05` | Generate high-DPI Simulink waveform plots | `mutex_matlab` | `llm_micro` | `T2b.04` | `plots` | `glob_count` | 300s / 2 |
| `T2b.06` | Run MATLAB unit test suite | `mutex_matlab` | `llm_micro` | `T2b.04` | `.commander/matlab_pipeline.log` | `regex` | 360s / 2 |
| `T2b.07` | Check numerical bounds (no NaN/Inf/efficiency>100%) | `cpu_shell` | `deterministic` | `T2b.03, T2b.04` | `results/corner_sweep.csv` | `regex` | 240s / 2 |
| `T2b.08` | Confirm plot files non-empty & fresh | `cpu_shell` | `deterministic` | `T2b.05` | `plots` | `glob_count` | 240s / 2 |
| `T2b.09` | T2b Sign-off (Simulink execution verified) | `cpu_shell` | `deterministic` | `T2b.06, T2b.07, T2b.08` | `results/corner_sweep.csv` | `file_exists` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T2b.01` — Build & save Simulink .slx model
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2a.11`
- **Allowed Repair Scope (Only Editable Paths):** `models, scripts/build*.m`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.slx", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Build & save Simulink .slx model'. Produce/verify models and stop immediately once the validator contract passes. Never edit files outside models, scripts/build*.m.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.02` — Verify model compiles with zero algebraic-loop errors
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2b.01`
- **Allowed Repair Scope (Only Editable Paths):** `models, scripts`
- **Validator Contract:** `{"type": "file_exists", "path": ".commander/matlab_pipeline.log", "min_bytes": 10}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify model compiles with zero algebraic-loop errors'. Produce/verify .commander/matlab_pipeline.log and stop immediately once the validator contract passes. Never edit files outside models, scripts.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.03` — Run nominal operating point simulation
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2b.02`
- **Allowed Repair Scope (Only Editable Paths):** `results/nominal_metrics.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "results/nominal_metrics.csv", "min_rows": 2}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run nominal operating point simulation'. Produce/verify results/nominal_metrics.csv and stop immediately once the validator contract passes. Never edit files outside results/nominal_metrics.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.04` — Run multi-corner sweep (>= 6 corners)
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2b.03`
- **Allowed Repair Scope (Only Editable Paths):** `results/corner_sweep.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "results/corner_sweep.csv", "min_rows": 6}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run multi-corner sweep (>= 6 corners)'. Produce/verify results/corner_sweep.csv and stop immediately once the validator contract passes. Never edit files outside results/corner_sweep.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.05` — Generate high-DPI Simulink waveform plots
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2b.04`
- **Allowed Repair Scope (Only Editable Paths):** `plots`
- **Validator Contract:** `{"type": "glob_count", "pattern": "plots/*.png", "min_count": 2}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Generate high-DPI Simulink waveform plots'. Produce/verify plots and stop immediately once the validator contract passes. Never edit files outside plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.06` — Run MATLAB unit test suite
- **Owner / Lane / Mode:** `SimulinkEngineer` | `mutex_matlab` | `llm_micro`
- **Dependencies:** `T2b.04`
- **Allowed Repair Scope (Only Editable Paths):** `tests, scripts`
- **Validator Contract:** `{"type": "regex", "path": ".commander/matlab_pipeline.log", "must_match": ["failed\\s*=\\s*0"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run MATLAB unit test suite'. Produce/verify .commander/matlab_pipeline.log and stop immediately once the validator contract passes. Never edit files outside tests, scripts.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.07` — Check numerical bounds (no NaN/Inf/efficiency>100%)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.03, T2b.04`
- **Allowed Repair Scope (Only Editable Paths):** `results/corner_sweep.csv`
- **Validator Contract:** `{"type": "regex", "path": "results/corner_sweep.csv", "must_not_match": ["\\bNaN\\b", "\\bInf\\b"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Check numerical bounds (no NaN/Inf/efficiency>100%)'. Produce/verify results/corner_sweep.csv and stop immediately once the validator contract passes. Never edit files outside results/corner_sweep.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.08` — Confirm plot files non-empty & fresh
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.05`
- **Allowed Repair Scope (Only Editable Paths):** `plots`
- **Validator Contract:** `{"type": "glob_count", "pattern": "plots/*.png", "min_count": 2}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Confirm plot files non-empty & fresh'. Produce/verify plots and stop immediately once the validator contract passes. Never edit files outside plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2b.09` — T2b Sign-off (Simulink execution verified)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.06, T2b.07, T2b.08`
- **Allowed Repair Scope (Only Editable Paths):** `results`
- **Validator Contract:** `{"type": "file_exists", "paths": ["results/nominal_metrics.csv", "results/corner_sweep.csv"], "min_bytes": 40}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T2b Sign-off (Simulink execution verified)'. Produce/verify results/corner_sweep.csv and stop immediately once the validator contract passes. Never edit files outside results.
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

Phase `T2b` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `9` micro-tasks in `T2b` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T2b.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T2b`
