# PHASE BLUEPRINT: `T4` — Chip / HDL RTL, Sim & Yosys Synthesis

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `ChipHDL`
- **Editable Construction Zone (Allowed Wall):** `chip`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `11` total (`9` deterministic 0-token, `2` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `llm_io`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T4` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `chip`.
2. **Locked Upstream Walls:** Every output produced by upstream phases (`T2c.08`) is **read-only and SHA-256 guarded**. Any unauthorized modification is automatically rolled back from `.site_snapshots/`.
3. **No Monolith Sessions:** Micro-LLM workers receive ONLY the blueprint excerpt for their single micro-task (or surgical Work Order on repair), run in a fresh short `--session-id`, and terminate cleanly after writing their output.
4. **Honesty Rule:** Never mark a step PASS by assumption, narrative, or stub file. A step passes **only** when its deterministic validator returns `ok=True`.
5. **No Unapproved Side Effects:** Never run `git push`, `gh release create`, external purchases, or physical PCB fabrication commands.

## 2. Pre-Flight Entry Gate & Upstream Dependencies

All of the following upstream micro-tasks must hold `status = pass` with verified SHA-256 snapshots before this phase starts:

| Upstream ID | Phase | Title | Primary Output |
| :--- | :--- | :--- | :--- |
| `T2c.08` | `T2c` | T2c Sign-off (Simulink truth gate locked) | `REPORT.md` |

## 3. Concurrency Plan & Parallel Wave Schedule

Micro-tasks are grouped into topological waves. Inside any wave, tasks in **`cpu_shell`** run up to **4 in parallel** (0 LLM tokens!). Tasks in **`llm_io`** obey the rate-limit semaphore (`max_llm_workers=1` default to protect free NVIDIA/OpenRouter quotas and SQLite leases). Heavy desktop/EDA tools (`mutex_matlab`, `mutex_kicad`, `mutex_blender`, `mutex_git`) run strictly **1 at a time** to prevent `.lck` files, memory spikes (16 GB RAM), and corrupted outputs.

- **Wave 1** (1 task(s)): `T4.01` (cpu_shell)
- **Wave 2** (1 task(s)): `T4.02` (llm_io)
- **Wave 3** (1 task(s)): `T4.03` (llm_io)
- **Wave 4** (1 task(s)): `T4.04` (cpu_shell)
- **Wave 5** (1 task(s)): `T4.05` (cpu_shell)
- **Wave 6** (1 task(s)): `T4.06` (cpu_shell)
- **Wave 7** (2 task(s)): `T4.07` (cpu_shell), `T4.08` (cpu_shell)
- **Wave 8** (1 task(s)): `T4.09` (cpu_shell)
- **Wave 9** (1 task(s)): `T4.10` (cpu_shell)
- **Wave 10** (1 task(s)): `T4.11` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T4.01` | Create chip/ scaffold & pinout interface spec | `cpu_shell` | `deterministic` | `T2c.08` | `chip/audit` | `dir_exists` | 240s / 2 |
| `T4.02` | Author Verilog RTL modules | `llm_io` | `llm_micro` | `T4.01` | `chip` | `glob_count` | 240s / 2 |
| `T4.03` | Author self-checking Verilog testbench | `llm_io` | `llm_micro` | `T4.02` | `chip` | `glob_count` | 240s / 2 |
| `T4.04` | Run iverilog -Wall syntax lint | `cpu_shell` | `deterministic` | `T4.02, T4.03` | `chip/audit` | `dir_exists` | 240s / 2 |
| `T4.05` | Compile simulation binary with iverilog | `cpu_shell` | `deterministic` | `T4.04` | `chip/audit` | `glob_count` | 240s / 2 |
| `T4.06` | Execute vvp simulation | `cpu_shell` | `deterministic` | `T4.05` | `chip/audit/T4_HDL_AUDIT.md` | `file_exists` | 240s / 2 |
| `T4.07` | Check testbench PASS assertions (0 failures) | `cpu_shell` | `deterministic` | `T4.06` | `chip/audit/T4_HDL_AUDIT.md` | `regex` | 240s / 2 |
| `T4.08` | Verify VCD/waveform artifact exists | `cpu_shell` | `deterministic` | `T4.06` | `chip` | `glob_count` | 240s / 2 |
| `T4.09` | Run Yosys synthesis & cell stats | `cpu_shell` | `deterministic` | `T4.07` | `chip/audit/T4_HDL_AUDIT.md` | `file_exists` | 240s / 2 |
| `T4.10` | Audit timing/resource summary in T4_HDL_AUDIT.md | `cpu_shell` | `deterministic` | `T4.09` | `chip/audit/T4_HDL_AUDIT.md` | `file_exists` | 240s / 2 |
| `T4.11` | T4 Sign-off (HDL RTL + Yosys verified) | `cpu_shell` | `deterministic` | `T4.08, T4.10` | `chip/audit/T4_HDL_AUDIT.md` | `file_exists` | 240s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T4.01` — Create chip/ scaffold & pinout interface spec
- **Owner / Lane / Mode:** `SiteScaffold` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.08`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["chip", "chip/audit"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Create chip/ scaffold & pinout interface spec'. Produce/verify chip/audit and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.02` — Author Verilog RTL modules
- **Owner / Lane / Mode:** `ChipHDL` | `llm_io` | `llm_micro`
- **Dependencies:** `T4.01`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "glob_count", "pattern": "chip/**/*.v", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Author Verilog RTL modules'. Produce/verify chip and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.03` — Author self-checking Verilog testbench
- **Owner / Lane / Mode:** `ChipHDL` | `llm_io` | `llm_micro`
- **Dependencies:** `T4.02`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "glob_count", "pattern": "chip/**/*tb*.v", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Author self-checking Verilog testbench'. Produce/verify chip and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.04` — Run iverilog -Wall syntax lint
- **Owner / Lane / Mode:** `ChipHDL` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.02, T4.03`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "dir_exists", "paths": ["chip/audit"]}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run iverilog -Wall syntax lint'. Produce/verify chip/audit and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.05` — Compile simulation binary with iverilog
- **Owner / Lane / Mode:** `ChipHDL` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.04`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "glob_count", "pattern": "chip/**/*.v", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Compile simulation binary with iverilog'. Produce/verify chip/audit and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.06` — Execute vvp simulation
- **Owner / Lane / Mode:** `ChipHDL` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.05`
- **Allowed Repair Scope (Only Editable Paths):** `chip/audit`
- **Validator Contract:** `{"type": "file_exists", "path": "chip/audit/T4_HDL_AUDIT.md", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Execute vvp simulation'. Produce/verify chip/audit/T4_HDL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside chip/audit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.07` — Check testbench PASS assertions (0 failures)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.06`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "regex", "path": "chip/audit/T4_HDL_AUDIT.md", "must_match": ["PASS|verified|yosys"], "ignore_case": true}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Check testbench PASS assertions (0 failures)'. Produce/verify chip/audit/T4_HDL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.08` — Verify VCD/waveform artifact exists
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.06`
- **Allowed Repair Scope (Only Editable Paths):** `chip`
- **Validator Contract:** `{"type": "glob_count", "pattern": "chip/**/*.vcd", "min_count": 0}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify VCD/waveform artifact exists'. Produce/verify chip and stop immediately once the validator contract passes. Never edit files outside chip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.09` — Run Yosys synthesis & cell stats
- **Owner / Lane / Mode:** `ChipHDL` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.07`
- **Allowed Repair Scope (Only Editable Paths):** `chip/audit`
- **Validator Contract:** `{"type": "file_exists", "path": "chip/audit/T4_HDL_AUDIT.md", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run Yosys synthesis & cell stats'. Produce/verify chip/audit/T4_HDL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside chip/audit.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.10` — Audit timing/resource summary in T4_HDL_AUDIT.md
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.09`
- **Allowed Repair Scope (Only Editable Paths):** `chip/audit/T4_HDL_AUDIT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "chip/audit/T4_HDL_AUDIT.md", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Audit timing/resource summary in T4_HDL_AUDIT.md'. Produce/verify chip/audit/T4_HDL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside chip/audit/T4_HDL_AUDIT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T4.11` — T4 Sign-off (HDL RTL + Yosys verified)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T4.08, T4.10`
- **Allowed Repair Scope (Only Editable Paths):** `chip/audit`
- **Validator Contract:** `{"type": "file_exists", "path": "chip/audit/T4_HDL_AUDIT.md", "min_bytes": 50}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T4 Sign-off (HDL RTL + Yosys verified)'. Produce/verify chip/audit/T4_HDL_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside chip/audit.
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

Phase `T4` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `11` micro-tasks in `T4` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T4.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T4`
