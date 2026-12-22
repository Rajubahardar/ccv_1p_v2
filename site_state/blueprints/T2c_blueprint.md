# PHASE BLUEPRINT: `T2c` — Simulink Truth Gate & Report Synthesis

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `SimulinkEngineer`
- **Editable Construction Zone (Allowed Wall):** `REPORT.md & golden CSVs`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `8` total (`6` deterministic 0-token, `2` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T2c` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `REPORT.md & golden CSVs`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T2b.09`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T2b.09` | `T2b` | T2b Sign-off (Simulink execution verified) | `results/corner_sweep.csv` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (3 task(s)): `T2c.01` (cpu_shell), `T2c.02` (cpu_shell), `T2c.03` (cpu_shell)
- **Wave 2** (2 task(s)): `T2c.04` (llm_io), `T2c.06` (cpu_shell)
- **Wave 3** (1 task(s)): `T2c.05` (llm_io)
- **Wave 4** (1 task(s)): `T2c.07` (cpu_shell)
- **Wave 5** (1 task(s)): `T2c.08` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T2c.01` | Verify verified_summary.json exists & parses | `cpu_shell` | `deterministic` | `T2b.09` | `results/verified_summary.json` | `json_fields` | 240s / 2 |
| `T2c.02` | Cross-check nominal_metrics vs corner_sweep headers | `cpu_shell` | `deterministic` | `T2b.09` | `results/nominal_metrics.csv` | `csv_rows` | 240s / 2 |
| `T2c.03` | Verify plots count & non-corrupt PNG headers | `cpu_shell` | `deterministic` | `T2b.09` | `plots` | `glob_count` | 240s / 2 |
| `T2c.04` | Generate SPEC target compliance matrix | `llm_io` | `llm_micro` | `T2c.01, T2c.02` | `results/spec_compliance.md` | `file_exists` | 240s / 2 |
| `T2c.05` | Write standalone REPORT.md from verified CSV/JSON | `llm_io` | `llm_micro` | `T2c.04` | `REPORT.md` | `file_exists` | 240s / 2 |
| `T2c.06` | Verify TRUTH_GATE_REPORT.md exists | `cpu_shell` | `deterministic` | `T2c.01` | `TRUTH_GATE_REPORT.md` | `file_exists` | 240s / 2 |
| `T2c.07` | Snapshot golden Simulink CSV SHA-256 baseline | `cpu_shell` | `deterministic` | `T2c.05, T2c.06` | `results/nominal_metrics.csv`, `results/corner_sweep.csv` | `file_exists` | 240s / 2 |
| `T2c.08` | T2c Sign-off (Simulink truth gate locked) | `cpu_shell` | `deterministic` | `T2c.07` | `REPORT.md` | `file_exists` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T2c.01` — Verify verified_summary.json exists & parses
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.09`
- **Allowed Repair Scope (Only Editable Paths):** `results/verified_summary.json`
- **Validator Contract:** `{"type": "json_fields", "path": "results/verified_summary.json"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify verified_summary.json exists & parses'. Produce/verify results/verified_summary.json and stop immediately once the validator contract passes. Never edit files outside results/verified_summary.json.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.02` — Cross-check nominal_metrics vs corner_sweep headers
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.09`
- **Allowed Repair Scope (Only Editable Paths):** `results/nominal_metrics.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "results/nominal_metrics.csv", "min_rows": 2}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Cross-check nominal_metrics vs corner_sweep headers'. Produce/verify results/nominal_metrics.csv and stop immediately once the validator contract passes. Never edit files outside results/nominal_metrics.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.03` — Verify plots count & non-corrupt PNG headers
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2b.09`
- **Allowed Repair Scope (Only Editable Paths):** `plots`
- **Validator Contract:** `{"type": "glob_count", "pattern": "plots/*.png", "min_count": 2}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify plots count & non-corrupt PNG headers'. Produce/verify plots and stop immediately once the validator contract passes. Never edit files outside plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.04` — Generate SPEC target compliance matrix
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2c.01, T2c.02`
- **Allowed Repair Scope (Only Editable Paths):** `results/spec_compliance.md`
- **Validator Contract:** `{"type": "file_exists", "path": "results/spec_compliance.md", "min_bytes": 120}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Generate SPEC target compliance matrix'. Produce/verify results/spec_compliance.md and stop immediately once the validator contract passes. Never edit files outside results/spec_compliance.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.05` — Write standalone REPORT.md from verified CSV/JSON
- **Owner / Lane / Mode:** `SimulinkEngineer` | `llm_io` | `llm_micro`
- **Dependencies:** `T2c.04`
- **Allowed Repair Scope (Only Editable Paths):** `REPORT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "REPORT.md", "min_bytes": 400}`
- **Worker Prompt / Specification:** Write REPORT.md quoting ONLY numbers verbatim from results/nominal_metrics.csv, results/corner_sweep.csv, and verified_summary.json.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.06` — Verify TRUTH_GATE_REPORT.md exists
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.01`
- **Allowed Repair Scope (Only Editable Paths):** `TRUTH_GATE_REPORT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "TRUTH_GATE_REPORT.md", "min_bytes": 100}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify TRUTH_GATE_REPORT.md exists'. Produce/verify TRUTH_GATE_REPORT.md and stop immediately once the validator contract passes. Never edit files outside TRUTH_GATE_REPORT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.07` — Snapshot golden Simulink CSV SHA-256 baseline
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.05, T2c.06`
- **Allowed Repair Scope (Only Editable Paths):** `results`
- **Validator Contract:** `{"type": "file_exists", "paths": ["results/nominal_metrics.csv", "results/corner_sweep.csv"], "min_bytes": 40}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Snapshot golden Simulink CSV SHA-256 baseline'. Produce/verify results/nominal_metrics.csv, results/corner_sweep.csv and stop immediately once the validator contract passes. Never edit files outside results.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T2c.08` — T2c Sign-off (Simulink truth gate locked)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.07`
- **Allowed Repair Scope (Only Editable Paths):** `REPORT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "REPORT.md", "min_bytes": 200}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T2c Sign-off (Simulink truth gate locked)'. Produce/verify REPORT.md and stop immediately once the validator contract passes. Never edit files outside REPORT.md.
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

Phase `T2c` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `8` micro-tasks in `T2c` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T2c.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T2c`
