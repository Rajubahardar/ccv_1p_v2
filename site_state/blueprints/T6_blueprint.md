# PHASE BLUEPRINT: `T6` — LaTeX Engineering Report & Visual Audit

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `ReportWriter`
- **Editable Construction Zone (Allowed Wall):** `report_kit`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `12` total (`11` deterministic 0-token, `1` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T6` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `report_kit`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T3.25`, `T4.11`, `T5.10`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T3.25` | `T3` | T3 Permanent Gate Sign-off (t3_gate.json) | `hardware/audit/t3_gate.json` |
| `T4.11` | `T4` | T4 Sign-off (HDL RTL + Yosys verified) | `chip/audit/T4_HDL_AUDIT.md` |
| `T5.10` | `T5` | T5 Sign-off (3D mechanical assets verified) | `blender` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (2 task(s)): `T6.01` (cpu_shell), `T6.02` (cpu_shell)
- **Wave 2** (2 task(s)): `T6.03` (cpu_shell), `T6.04` (cpu_shell)
- **Wave 3** (1 task(s)): `T6.05` (cpu_shell)
- **Wave 4** (1 task(s)): `T6.06` (llm_io)
- **Wave 5** (1 task(s)): `T6.07` (cpu_shell)
- **Wave 6** (1 task(s)): `T6.08` (cpu_shell)
- **Wave 7** (1 task(s)): `T6.09` (cpu_shell)
- **Wave 8** (2 task(s)): `T6.10` (cpu_shell), `T6.11` (cpu_shell)
- **Wave 9** (1 task(s)): `T6.12` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T6.01` | Re-verify CSV SHA-256 parity before report assembly | `cpu_shell` | `deterministic` | `T3.25` | `report_kit/corner_sweep.csv`, `report_kit/nominal_metrics.csv` | `csv_parity` | 240s / 2 |
| `T6.02` | Verify visual evidence audit (0 missing domains) | `cpu_shell` | `deterministic` | `T3.25, T4.11, T5.10` | `audit_visuals/VISUAL_AUDIT.md` | `file_exists` | 240s / 2 |
| `T6.03` | Sync references.bib into report_kit/ | `cpu_shell` | `deterministic` | `T6.01` | `report_kit/references.bib` | `file_exists` | 240s / 2 |
| `T6.04` | Stage figures (Simulink + SPICE + KiCad 3D + Blender) | `cpu_shell` | `deterministic` | `T6.02` | `report_kit` | `glob_count` | 240s / 2 |
| `T6.05` | Check pure-B&W block/flowchart style compliance | `cpu_shell` | `deterministic` | `T6.04` | `report_kit` | `dir_exists` | 240s / 2 |
| `T6.06` | Generate/update report_kit/main.tex | `llm_io` | `llm_micro` | `T6.01, T6.03, T6.04, T6.05` | `report_kit/main.tex` | `file_exists` | 240s / 2 |
| `T6.07` | Compile LaTeX pass 1 with Tectonic | `cpu_shell` | `deterministic` | `T6.06` | `report_kit/main.pdf` | `pdf_basic` | 240s / 2 |
| `T6.08` | Check LaTeX warnings/undefined citations in main.log | `cpu_shell` | `deterministic` | `T6.07` | `report_kit/main.log` | `regex` | 240s / 2 |
| `T6.09` | Verify PDF page count & non-empty rendering | `cpu_shell` | `deterministic` | `T6.08` | `report_kit/main.pdf` | `pdf_basic` | 240s / 2 |
| `T6.10` | Package clean Overleaf ZIP | `cpu_shell` | `deterministic` | `T6.09` | `report_kit` | `glob_count` | 240s / 2 |
| `T6.11` | Audit HV fabrication notes included in report | `cpu_shell` | `deterministic` | `T6.09` | `report_kit/main.tex` | `regex` | 240s / 2 |
| `T6.12` | T6 Sign-off (PDF report + Overleaf ZIP ready) | `cpu_shell` | `deterministic` | `T6.10, T6.11` | `report_kit/main.pdf` | `pdf_basic` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T6.01` — Re-verify CSV SHA-256 parity before report assembly
- **Owner / Lane / Mode:** `ParityGuard` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.25`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv`
- **Validator Contract:** `{"type": "csv_parity", "pairs": [["results/corner_sweep.csv", "report_kit/corner_sweep.csv"], ["results/nominal_metrics.csv", "report_kit/nominal_metrics.csv"]]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Re-verify CSV SHA-256 parity before report assembly'. Produce/verify report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv and stop immediately once the validator contract passes. Never edit files outside report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.02` — Verify visual evidence audit (0 missing domains)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.25, T4.11, T5.10`
- **Allowed Repair Scope (Only Editable Paths):** `audit_visuals/VISUAL_AUDIT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "audit_visuals/VISUAL_AUDIT.md", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify visual evidence audit (0 missing domains)'. Produce/verify audit_visuals/VISUAL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside audit_visuals/VISUAL_AUDIT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.03` — Sync references.bib into report_kit/
- **Owner / Lane / Mode:** `ReportWriter` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.01`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/references.bib`
- **Validator Contract:** `{"type": "file_exists", "path": "report_kit/references.bib", "min_bytes": 100}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Sync references.bib into report_kit/'. Produce/verify report_kit/references.bib and stop immediately once the validator contract passes. Never edit files outside report_kit/references.bib.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.04` — Stage figures (Simulink + SPICE + KiCad 3D + Blender)
- **Owner / Lane / Mode:** `ReportWriter` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.02`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/figures`
- **Validator Contract:** `{"type": "glob_count", "pattern": "report_kit/**/*.png", "min_count": 3}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Stage figures (Simulink + SPICE + KiCad 3D + Blender)'. Produce/verify report_kit and stop immediately once the validator contract passes. Never edit files outside report_kit/figures.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.05` — Check pure-B&W block/flowchart style compliance
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.04`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["report_kit"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Check pure-B&W block/flowchart style compliance'. Produce/verify report_kit and stop immediately once the validator contract passes. Never edit files outside report_kit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.06` — Generate/update report_kit/main.tex
- **Owner / Lane / Mode:** `ReportWriter` | `llm_io` | `llm_micro`
- **Dependencies:** `T6.01, T6.03, T6.04, T6.05`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/main.tex`
- **Validator Contract:** `{"type": "file_exists", "path": "report_kit/main.tex", "min_bytes": 800}`
- **Worker Prompt / Specification:** Assemble main.tex quoting ONLY verified numbers from report_kit/*.csv, spice/SPICE_AUDIT.md, hardware/audit/t3_gate.json, and chip/audit/T4_HDL_AUDIT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.07` — Compile LaTeX pass 1 with Tectonic
- **Owner / Lane / Mode:** `ReportWriter` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.06`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/main.tex, report_kit/main.pdf`
- **Validator Contract:** `{"type": "pdf_basic", "path": "report_kit/main.pdf", "min_pages": 4}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Compile LaTeX pass 1 with Tectonic'. Produce/verify report_kit/main.pdf and stop immediately once the validator contract passes. Never edit files outside report_kit/main.tex, report_kit/main.pdf.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.08` — Check LaTeX warnings/undefined citations in main.log
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.07`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/main.tex`
- **Validator Contract:** `{"type": "regex", "path": "report_kit/main.log", "must_not_match": ["^!\\s+Emergency stop", "Fatal error occurred"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Check LaTeX warnings/undefined citations in main.log'. Produce/verify report_kit/main.log and stop immediately once the validator contract passes. Never edit files outside report_kit/main.tex.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.09` — Verify PDF page count & non-empty rendering
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.08`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/main.tex`
- **Validator Contract:** `{"type": "pdf_basic", "path": "report_kit/main.pdf", "min_pages": 6}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify PDF page count & non-empty rendering'. Produce/verify report_kit/main.pdf and stop immediately once the validator contract passes. Never edit files outside report_kit/main.tex.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.10` — Package clean Overleaf ZIP
- **Owner / Lane / Mode:** `ReportWriter` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.09`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit`
- **Validator Contract:** `{"type": "glob_count", "pattern": "report_kit/*.zip", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Package clean Overleaf ZIP'. Produce/verify report_kit and stop immediately once the validator contract passes. Never edit files outside report_kit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.11` — Audit HV fabrication notes included in report
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.09`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/main.tex`
- **Validator Contract:** `{"type": "regex", "path": "report_kit/main.tex", "must_match": ["creepage|61010|62368"], "ignore_case": true}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Audit HV fabrication notes included in report'. Produce/verify report_kit/main.tex and stop immediately once the validator contract passes. Never edit files outside report_kit/main.tex.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T6.12` — T6 Sign-off (PDF report + Overleaf ZIP ready)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T6.10, T6.11`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit`
- **Validator Contract:** `{"type": "pdf_basic", "path": "report_kit/main.pdf", "min_pages": 4}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T6 Sign-off (PDF report + Overleaf ZIP ready)'. Produce/verify report_kit/main.pdf and stop immediately once the validator contract passes. Never edit files outside report_kit.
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

Phase `T6` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `12` micro-tasks in `T6` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T6.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T6`
