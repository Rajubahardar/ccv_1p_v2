# PHASE BLUEPRINT: `T5` — Blender 3D Mechanical Assembly & Renders

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `Blender3D`
- **Editable Construction Zone (Allowed Wall):** `blender`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `10` total (`4` deterministic 0-token, `6` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `mutex_blender`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T5` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `blender`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T3.16`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T3.16` | `T3` | Export 3D STEP model | `hardware/fab/ccv_1p_v2.step` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T5.01` (cpu_shell)
- **Wave 2** (1 task(s)): `T5.02` (cpu_shell)
- **Wave 3** (1 task(s)): `T5.03` (mutex_blender)
- **Wave 4** (1 task(s)): `T5.04` (mutex_blender)
- **Wave 5** (1 task(s)): `T5.05` (mutex_blender)
- **Wave 6** (2 task(s)): `T5.06` (mutex_blender), `T5.07` (mutex_blender)
- **Wave 7** (1 task(s)): `T5.08` (mutex_blender)
- **Wave 8** (1 task(s)): `T5.09` (cpu_shell)
- **Wave 9** (1 task(s)): `T5.10` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T5.01` | Check fresh STEP file availability | `cpu_shell` | `deterministic` | `T3.16` | `hardware/fab/ccv_1p_v2.step` | `file_exists` | 240s / 2 |
| `T5.02` | Verify/prepare Blender build script | `cpu_shell` | `deterministic` | `T5.01` | `blender` | `glob_count` | 240s / 2 |
| `T5.03` | Import board/STEP geometry into .blend scene | `mutex_blender` | `llm_micro` | `T5.02` | `blender` | `glob_count` | 360s / 2 |
| `T5.04` | Position heatsink, terminals & enclosure clearance | `mutex_blender` | `llm_micro` | `T5.03` | `blender` | `glob_count` | 240s / 2 |
| `T5.05` | Configure studio lighting, labels & camera rig | `mutex_blender` | `llm_micro` | `T5.04` | `blender` | `glob_count` | 240s / 2 |
| `T5.06` | Render hero still PNG | `mutex_blender` | `llm_micro` | `T5.05` | `blender` | `glob_count` | 420s / 2 |
| `T5.07` | Render ortho/exploded verification PNG | `mutex_blender` | `llm_micro` | `T5.05` | `blender` | `glob_count` | 360s / 2 |
| `T5.08` | Render turntable MP4 animation | `mutex_blender` | `llm_micro` | `T5.06` | `blender` | `glob_count` | 600s / 2 |
| `T5.09` | Verify hero/MP4 freshness vs regenerated STEP | `cpu_shell` | `deterministic` | `T5.06, T5.08` | `hardware/fab/ccv_1p_v2.step` | `file_exists` | 240s / 2 |
| `T5.10` | T5 Sign-off (3D mechanical assets verified) | `cpu_shell` | `deterministic` | `T5.07, T5.09` | `blender` | `glob_count` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T5.01` — Check fresh STEP file availability
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.16`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/fab/ccv_1p_v2.step", "min_bytes": 1024}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Check fresh STEP file availability'. Produce/verify hardware/fab/ccv_1p_v2.step and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.02` — Verify/prepare Blender build script
- **Owner / Lane / Mode:** `Blender3D` | `cpu_shell` | `deterministic`
- **Dependencies:** `T5.01`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.blend", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify/prepare Blender build script'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.03` — Import board/STEP geometry into .blend scene
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.02`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.blend", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Import board/STEP geometry into .blend scene'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.04` — Position heatsink, terminals & enclosure clearance
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.03`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.blend", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Position heatsink, terminals & enclosure clearance'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.05` — Configure studio lighting, labels & camera rig
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.04`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.blend", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Configure studio lighting, labels & camera rig'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.06` — Render hero still PNG
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.05`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*hero*.png", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Render hero still PNG'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.07` — Render ortho/exploded verification PNG
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.05`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.png", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Render ortho/exploded verification PNG'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.08` — Render turntable MP4 animation
- **Owner / Lane / Mode:** `Blender3D` | `mutex_blender` | `llm_micro`
- **Dependencies:** `T5.06`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.mp4", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Render turntable MP4 animation'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.09` — Verify hero/MP4 freshness vs regenerated STEP
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T5.06, T5.08`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/fab/ccv_1p_v2.step", "min_bytes": 1024}`
- **Worker Prompt / Specification:** Flag stale Blender renders if .blend/hero PNG mtime predates hardware/fab/*.step.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T5.10` — T5 Sign-off (3D mechanical assets verified)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T5.07, T5.09`
- **Allowed Repair Scope (Only Editable Paths):** `blender`
- **Validator Contract:** `{"type": "glob_count", "pattern": "**/*.mp4", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T5 Sign-off (3D mechanical assets verified)'. Produce/verify blender and stop immediately once the validator contract passes. Never edit files outside blender.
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

Phase `T5` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `10` micro-tasks in `T5` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T5.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T5`
