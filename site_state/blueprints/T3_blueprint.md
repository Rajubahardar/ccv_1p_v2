# PHASE BLUEPRINT: `T3` — Hardware KiCad PCB, Fab, SPICE & Parity

- **Project Slug:** `ccv_1p_v2`
- **Track:** `hardware`
- **Owner Specialist:** `HardwarePCB`
- **Editable Construction Zone (Allowed Wall):** `hardware & spice`
- **Generated:** `2026-12-22 22:09:34`
- **Micro-Tasks:** `25` total (`25` deterministic 0-token, `0` micro-LLM, `0` human gate)
- **Lanes Required:** `cpu_shell`, `mutex_kicad`

---

## 1. Project Context & House-Builder Boundary Contract

> **Project Goal:** Adopted existing project ccv_1p_v2

Think of this phase like a single trade crew (electrician, plumber, mason, or inspector) on a construction site. Each micro-task below is **one atomic job** (e.g., fitting one window frame or testing one breaker). The **Site Supervisor** verifies every micro-task immediately after completion using its deterministic contract validator. If **one** micro-task fails, the Supervisor triggers a **surgical repair on ONLY that micro-task's `repair_scope`**, snapshots all passing sibling files with SHA-256 hashes, and **never** tears down or redesigns passing upstream walls.

### 1.1 Boundary Rules (Mandatory)
1. **Allowed Write Zone:** Workers in `T3` may modify ONLY the `repair_scope` paths listed for their assigned micro-task inside `hardware & spice`.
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

- **Wave 1** (2 task(s)): `T3.01` (cpu_shell), `T3.24` (cpu_shell)
- **Wave 2** (4 task(s)): `T3.04` (mutex_kicad), `T3.20` (cpu_shell), `T3.21` (cpu_shell), `T3.22` (cpu_shell)
- **Wave 3** (5 task(s)): `T3.05` (cpu_shell), `T3.06` (mutex_kicad), `T3.08` (mutex_kicad), `T3.09` (mutex_kicad), `T3.23` (cpu_shell)
- **Wave 4** (4 task(s)): `T3.02` (cpu_shell), `T3.03` (cpu_shell), `T3.07` (cpu_shell), `T3.10` (mutex_kicad)
- **Wave 5** (1 task(s)): `T3.11` (cpu_shell)
- **Wave 6** (7 task(s)): `T3.12` (cpu_shell), `T3.13` (mutex_kicad), `T3.14` (mutex_kicad), `T3.16` (mutex_kicad), `T3.17` (mutex_kicad), `T3.18` (mutex_kicad), `T3.19` (mutex_kicad)
- **Wave 7** (1 task(s)): `T3.15` (cpu_shell)
- **Wave 8** (1 task(s)): `T3.25` (cpu_shell)

## 4. Complete Atomic Micro-Task Specification Table

| ID | Title | Lane | Mode | Depends On | Expected Output(s) | Validator | Timeout / Retries |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `T3.01` | Hygiene sweep: archive stray .lck & test_*.cir | `cpu_shell` | `deterministic` | `T2c.08` | `hardware/_scratch_archive` | `no_scratch` | 30s / 2 |
| `T3.02` | Audit schematic symbol library references | `cpu_shell` | `deterministic` | `T3.06` | `hardware/audit/erc.json` | `file_exists` | 240s / 2 |
| `T3.03` | Audit footprint library strings (F1/Cf1/H1-H4 class) | `cpu_shell` | `deterministic` | `T3.06` | `hardware/audit/erc.json` | `kicad_erc` | 240s / 2 |
| `T3.04` | Generate KiCad schematic, routed PCB & BOM | `mutex_kicad` | `deterministic` | `T3.01` | `hardware/ccv_1p_v2.kicad_sch`, `hardware/ccv_1p_v2.kicad_pcb` | `file_exists` | 300s / 2 |
| `T3.05` | Verify router self-test (routed=N/N, failed=0, dup_vias=0) | `cpu_shell` | `deterministic` | `T3.04` | `hardware/ccv_1p_v2.kicad_pcb` | `file_exists` | 240s / 2 |
| `T3.06` | Run kicad-cli schematic ERC JSON export | `mutex_kicad` | `deterministic` | `T3.04` | `hardware/audit/erc.json` | `file_exists` | 240s / 2 |
| `T3.07` | Enforce ERC severity gate (errors == 0) | `cpu_shell` | `deterministic` | `T3.06` | `hardware/audit/erc.json` | `kicad_erc` | 240s / 2 |
| `T3.08` | Export KiCad netlist | `mutex_kicad` | `deterministic` | `T3.04` | `hardware/audit/ccv_1p_v2.net` | `file_exists` | 240s / 2 |
| `T3.09` | Export schematic PDF | `mutex_kicad` | `deterministic` | `T3.04` | `hardware/audit/ccv_1p_v2_schematic.pdf` | `pdf_basic` | 240s / 2 |
| `T3.10` | Run kicad-cli PCB DRC JSON export | `mutex_kicad` | `deterministic` | `T3.05` | `hardware/audit/drc.json` | `file_exists` | 240s / 2 |
| `T3.11` | Enforce DRC gate (errors=0, unconn=0, parity=0) | `cpu_shell` | `deterministic` | `T3.10` | `hardware/audit/drc.json` | `kicad_drc` | 240s / 2 |
| `T3.12` | Generate HV trace-width & creepage safety note | `cpu_shell` | `deterministic` | `T3.11` | `hardware/audit/T3_HARDWARE_AUDIT.md` | `file_exists` | 240s / 2 |
| `T3.13` | Export Gerber layers | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/fab/gerbers` | `glob_count` | 240s / 2 |
| `T3.14` | Export Excellon drill file | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/fab/gerbers` | `glob_count` | 240s / 2 |
| `T3.15` | Zip Gerbers & verify package integrity | `cpu_shell` | `deterministic` | `T3.13, T3.14` | `hardware/fab/ccv_1p_v2_gerbers.zip` | `file_exists` | 240s / 2 |
| `T3.16` | Export 3D STEP model | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/fab/ccv_1p_v2.step` | `file_exists` | 240s / 2 |
| `T3.17` | Export CPL pick-and-place CSV | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/cpl.csv` | `csv_rows` | 240s / 2 |
| `T3.18` | Export PCB layers PDF | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/audit/ccv_1p_v2_pcb_layers.pdf` | `pdf_basic` | 240s / 2 |
| `T3.19` | Render PCB 3D top & bottom PNGs | `mutex_kicad` | `deterministic` | `T3.11` | `hardware/audit/pcb_3d_top.png`, `hardware/audit/pcb_3d_bottom.png` | `file_exists` | 240s / 2 |
| `T3.20` | SPICE deck #1 (blocking/interlock) run + plot [PARALLEL] | `cpu_shell` | `deterministic` | `T3.01` | `spice/ccv_blocking_interlock.cir` | `spice_deck` | 240s / 2 |
| `T3.21` | SPICE deck #2 (gate drive) run + plot [PARALLEL] | `cpu_shell` | `deterministic` | `T3.01` | `spice/ccv_gate_drive.cir` | `spice_deck` | 240s / 2 |
| `T3.22` | SPICE deck #3 (snubber dv/dt) run + plot [PARALLEL] | `cpu_shell` | `deterministic` | `T3.01` | `spice/ccv_snubber_dvdt.cir` | `spice_deck` | 240s / 2 |
| `T3.23` | Compile SPICE_AUDIT.md across all 3 decks | `cpu_shell` | `deterministic` | `T3.20, T3.21, T3.22` | `spice/SPICE_AUDIT.md` | `glob_count` | 240s / 2 |
| `T3.24` | Sync CSV parity (results -> report_kit, SHA-256) | `cpu_shell` | `deterministic` | `T2c.08` | `report_kit/corner_sweep.csv`, `report_kit/nominal_metrics.csv` | `csv_parity` | 60s / 2 |
| `T3.25` | T3 Permanent Gate Sign-off (t3_gate.json) | `cpu_shell` | `deterministic` | `T3.02, T3.03, T3.07, T3.08, T3.09, T3.12, T3.15, T3.16, T3.17, T3.18, T3.19, T3.23, T3.24` | `hardware/audit/t3_gate.json` | `json_fields` | 90s / 2 |

## 5. Detailed Micro-Worker Execution Playbook

Follow each micro-task card strictly in order of unlocked waves. Do NOT combine multiple cards into one LLM prompt.

### Card `T3.01` — Hygiene sweep: archive stray .lck & test_*.cir
- **Owner / Lane / Mode:** `HygieneGuard` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.08`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/_scratch_archive`
- **Validator Contract:** `{"type": "no_scratch", "patterns": ["test_*.cir", "~*.lck"]}`
- **Direct Deterministic Command:** `python -c import pathlib, shutil, time; r=pathlib.Path('.').resolve(); arch=r/'hardware'/'_scratch_archive'; arch.mkdir(parents=True, exist_ok=True); [shutil.move(str(p), str(arch/(p.stem+'_'+str(int(time.time()))+p.suffix))) for pat in ('test_*.cir','~*.lck') for p in r.rglob(pat) if p.is_file() and '_scratch_archive' not in p.parts and '_archive_stale' not in p.parts]`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Hygiene sweep: archive stray .lck & test_*.cir'. Produce/verify hardware/_scratch_archive and stop immediately once the validator contract passes. Never edit files outside hardware/_scratch_archive.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.02` — Audit schematic symbol library references
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.06`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/audit/erc.json", "min_bytes": 50, "repair_hint": "run_kicad_erc"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Audit schematic symbol library references'. Produce/verify hardware/audit/erc.json and stop immediately once the validator contract passes. Never edit files outside hardware.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.03` — Audit footprint library strings (F1/Cf1/H1-H4 class)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.06`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "kicad_erc", "path": "hardware/audit/erc.json", "max_errors": 0, "strict_footprint_links": false}`
- **Worker Prompt / Specification:** Flag mismatched library footprint strings (e.g. Fuseholder 5x20 vs 6.3x32, MKS4 L32 vs L31.5/33, MountingHole_3.7mm_M3.5) for T9 physical check.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.04` — Generate KiCad schematic, routed PCB & BOM
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.01`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "file_exists", "paths": ["hardware/ccv_1p_v2.kicad_sch", "hardware/ccv_1p_v2.kicad_pcb", "hardware/bom.csv"], "min_bytes": 200}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Generate KiCad schematic, routed PCB & BOM'. Produce/verify hardware/ccv_1p_v2.kicad_sch, hardware/ccv_1p_v2.kicad_pcb, hardware/bom.csv and stop immediately once the validator contract passes. Never edit files outside hardware.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.05` — Verify router self-test (routed=N/N, failed=0, dup_vias=0)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.04`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/ccv_1p_v2.kicad_pcb", "min_bytes": 500}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Verify router self-test (routed=N/N, failed=0, dup_vias=0)'. Produce/verify hardware/ccv_1p_v2.kicad_pcb and stop immediately once the validator contract passes. Never edit files outside hardware.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.06` — Run kicad-cli schematic ERC JSON export
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.04`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/erc.json`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/audit/erc.json", "min_bytes": 50, "repair_hint": "run_kicad_erc"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run kicad-cli schematic ERC JSON export'. Produce/verify hardware/audit/erc.json and stop immediately once the validator contract passes. Never edit files outside hardware/audit/erc.json.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.07` — Enforce ERC severity gate (errors == 0)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.06`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "kicad_erc", "path": "hardware/audit/erc.json", "max_errors": 0}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Enforce ERC severity gate (errors == 0)'. Produce/verify hardware/audit/erc.json and stop immediately once the validator contract passes. Never edit files outside hardware.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.08` — Export KiCad netlist
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.04`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/ccv_1p_v2.net`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/audit/ccv_1p_v2.net", "min_bytes": 200}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export KiCad netlist'. Produce/verify hardware/audit/ccv_1p_v2.net and stop immediately once the validator contract passes. Never edit files outside hardware/audit/ccv_1p_v2.net.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.09` — Export schematic PDF
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.04`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/ccv_1p_v2_schematic.pdf`
- **Validator Contract:** `{"type": "pdf_basic", "path": "hardware/audit/ccv_1p_v2_schematic.pdf", "min_pages": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export schematic PDF'. Produce/verify hardware/audit/ccv_1p_v2_schematic.pdf and stop immediately once the validator contract passes. Never edit files outside hardware/audit/ccv_1p_v2_schematic.pdf.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.10` — Run kicad-cli PCB DRC JSON export
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.05`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/drc.json`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/audit/drc.json", "min_bytes": 50, "repair_hint": "run_kicad_drc"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Run kicad-cli PCB DRC JSON export'. Produce/verify hardware/audit/drc.json and stop immediately once the validator contract passes. Never edit files outside hardware/audit/drc.json.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.11` — Enforce DRC gate (errors=0, unconn=0, parity=0)
- **Owner / Lane / Mode:** `Inspector` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.10`
- **Allowed Repair Scope (Only Editable Paths):** `hardware`
- **Validator Contract:** `{"type": "kicad_drc", "path": "hardware/audit/drc.json", "max_errors": 0}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Enforce DRC gate (errors=0, unconn=0, parity=0)'. Produce/verify hardware/audit/drc.json and stop immediately once the validator contract passes. Never edit files outside hardware.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.12` — Generate HV trace-width & creepage safety note
- **Owner / Lane / Mode:** `HardwarePCB` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/T3_HARDWARE_AUDIT.md`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/audit/T3_HARDWARE_AUDIT.md", "min_bytes": 100}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Generate HV trace-width & creepage safety note'. Produce/verify hardware/audit/T3_HARDWARE_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside hardware/audit/T3_HARDWARE_AUDIT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.13` — Export Gerber layers
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/fab/gerbers`
- **Validator Contract:** `{"type": "glob_count", "pattern": "hardware/fab/gerbers/*", "min_count": 8}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export Gerber layers'. Produce/verify hardware/fab/gerbers and stop immediately once the validator contract passes. Never edit files outside hardware/fab/gerbers.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.14` — Export Excellon drill file
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/fab/gerbers`
- **Validator Contract:** `{"type": "glob_count", "pattern": "hardware/fab/gerbers/*.drl", "min_count": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export Excellon drill file'. Produce/verify hardware/fab/gerbers and stop immediately once the validator contract passes. Never edit files outside hardware/fab/gerbers.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.15` — Zip Gerbers & verify package integrity
- **Owner / Lane / Mode:** `HardwarePCB` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.13, T3.14`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/fab/ccv_1p_v2_gerbers.zip`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/fab/ccv_1p_v2_gerbers.zip", "min_bytes": 1024}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Zip Gerbers & verify package integrity'. Produce/verify hardware/fab/ccv_1p_v2_gerbers.zip and stop immediately once the validator contract passes. Never edit files outside hardware/fab/ccv_1p_v2_gerbers.zip.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.16` — Export 3D STEP model
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/fab/ccv_1p_v2.step`
- **Validator Contract:** `{"type": "file_exists", "path": "hardware/fab/ccv_1p_v2.step", "min_bytes": 1024}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export 3D STEP model'. Produce/verify hardware/fab/ccv_1p_v2.step and stop immediately once the validator contract passes. Never edit files outside hardware/fab/ccv_1p_v2.step.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.17` — Export CPL pick-and-place CSV
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/cpl.csv`
- **Validator Contract:** `{"type": "csv_rows", "path": "hardware/cpl.csv", "min_rows": 5}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export CPL pick-and-place CSV'. Produce/verify hardware/cpl.csv and stop immediately once the validator contract passes. Never edit files outside hardware/cpl.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.18` — Export PCB layers PDF
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/ccv_1p_v2_pcb_layers.pdf`
- **Validator Contract:** `{"type": "pdf_basic", "path": "hardware/audit/ccv_1p_v2_pcb_layers.pdf", "min_pages": 1}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Export PCB layers PDF'. Produce/verify hardware/audit/ccv_1p_v2_pcb_layers.pdf and stop immediately once the validator contract passes. Never edit files outside hardware/audit/ccv_1p_v2_pcb_layers.pdf.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.19` — Render PCB 3D top & bottom PNGs
- **Owner / Lane / Mode:** `HardwarePCB` | `mutex_kicad` | `deterministic`
- **Dependencies:** `T3.11`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/pcb_3d_top.png, hardware/audit/pcb_3d_bottom.png`
- **Validator Contract:** `{"type": "file_exists", "paths": ["hardware/audit/pcb_3d_top.png", "hardware/audit/pcb_3d_bottom.png"], "min_bytes": 2048}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Render PCB 3D top & bottom PNGs'. Produce/verify hardware/audit/pcb_3d_top.png, hardware/audit/pcb_3d_bottom.png and stop immediately once the validator contract passes. Never edit files outside hardware/audit/pcb_3d_top.png, hardware/audit/pcb_3d_bottom.png.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.20` — SPICE deck #1 (blocking/interlock) run + plot [PARALLEL]
- **Owner / Lane / Mode:** `SpiceWorker1` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.01`
- **Allowed Repair Scope (Only Editable Paths):** `spice/ccv_blocking_interlock.cir, spice/plots`
- **Validator Contract:** `{"type": "spice_deck", "deck": "spice/ccv_blocking_interlock.cir"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'SPICE deck #1 (blocking/interlock) run + plot [PARALLEL]'. Produce/verify spice/ccv_blocking_interlock.cir and stop immediately once the validator contract passes. Never edit files outside spice/ccv_blocking_interlock.cir, spice/plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.21` — SPICE deck #2 (gate drive) run + plot [PARALLEL]
- **Owner / Lane / Mode:** `SpiceWorker2` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.01`
- **Allowed Repair Scope (Only Editable Paths):** `spice/ccv_gate_drive.cir, spice/plots`
- **Validator Contract:** `{"type": "spice_deck", "deck": "spice/ccv_gate_drive.cir"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'SPICE deck #2 (gate drive) run + plot [PARALLEL]'. Produce/verify spice/ccv_gate_drive.cir and stop immediately once the validator contract passes. Never edit files outside spice/ccv_gate_drive.cir, spice/plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.22` — SPICE deck #3 (snubber dv/dt) run + plot [PARALLEL]
- **Owner / Lane / Mode:** `SpiceWorker3` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.01`
- **Allowed Repair Scope (Only Editable Paths):** `spice/ccv_snubber_dvdt.cir, spice/plots`
- **Validator Contract:** `{"type": "spice_deck", "deck": "spice/ccv_snubber_dvdt.cir"}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'SPICE deck #3 (snubber dv/dt) run + plot [PARALLEL]'. Produce/verify spice/ccv_snubber_dvdt.cir and stop immediately once the validator contract passes. Never edit files outside spice/ccv_snubber_dvdt.cir, spice/plots.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.23` — Compile SPICE_AUDIT.md across all 3 decks
- **Owner / Lane / Mode:** `SpiceSupervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.20, T3.21, T3.22`
- **Allowed Repair Scope (Only Editable Paths):** `spice/SPICE_AUDIT.md`
- **Validator Contract:** `{"type": "glob_count", "pattern": "spice/plots/*.png", "min_count": 3}`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Compile SPICE_AUDIT.md across all 3 decks'. Produce/verify spice/SPICE_AUDIT.md and stop immediately once the validator contract passes. Never edit files outside spice/SPICE_AUDIT.md.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.24` — Sync CSV parity (results -> report_kit, SHA-256)
- **Owner / Lane / Mode:** `ParityGuard` | `cpu_shell` | `deterministic`
- **Dependencies:** `T2c.08`
- **Allowed Repair Scope (Only Editable Paths):** `report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv`
- **Validator Contract:** `{"type": "csv_parity", "pairs": [["results/corner_sweep.csv", "report_kit/corner_sweep.csv"], ["results/nominal_metrics.csv", "report_kit/nominal_metrics.csv"]]}`
- **Direct Deterministic Command:** `python .\OpenClaw\eda_guard_kit\scripts\fix_csv_parity.py .`
- **Worker Prompt / Specification:** Execute only the atomic objective 'Sync CSV parity (results -> report_kit, SHA-256)'. Produce/verify report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv and stop immediately once the validator contract passes. Never edit files outside report_kit/corner_sweep.csv, report_kit/nominal_metrics.csv.
- **Completion Evidence:** Exit code `0`, validator `ok=True`, output SHA-256 snapshotted in `.site_snapshots/`, zero scratch files left behind.

### Card `T3.25` — T3 Permanent Gate Sign-off (t3_gate.json)
- **Owner / Lane / Mode:** `Supervisor` | `cpu_shell` | `deterministic`
- **Dependencies:** `T3.02, T3.03, T3.07, T3.08, T3.09, T3.12, T3.15, T3.16, T3.17, T3.18, T3.19, T3.23, T3.24`
- **Allowed Repair Scope (Only Editable Paths):** `hardware/audit/t3_gate.json`
- **Validator Contract:** `{"type": "json_fields", "path": "hardware/audit/t3_gate.json", "equals": {"t3_gate_pass": true}}`
- **Direct Deterministic Command:** `python .\OpenClaw\eda_guard_kit\scripts\t3_permanent_gate.py . --min-spice 3 --out-json hardware/audit/t3_gate.json`
- **Worker Prompt / Specification:** Execute only the atomic objective 'T3 Permanent Gate Sign-off (t3_gate.json)'. Produce/verify hardware/audit/t3_gate.json and stop immediately once the validator contract passes. Never edit files outside hardware/audit/t3_gate.json.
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

Phase `T3` is marked **DONE** in `site_state/swarm_board.json` (and synced to `.commander/todos.json` when enabled) ONLY when:
1. All `25` micro-tasks in `T3` report `status = pass` (or approved `human_gate`).
2. Every output file listed in Section 4 has a fresh SHA-256 digest saved under `site_state/snapshots_manifest.json`.
3. Zero unauthorized modifications occurred to upstream locked zones (`collateral_restores == 0`).
4. Zero stray `test_*.cir`, `~*.lck`, or temporary probe files exist outside `_scratch_archive/`.
5. Downstream dependent phases are notified automatically without human babysitting.

### 7.1 Operator Quick Commands (Telegram)
- Status dashboard: `/skill site status ccv_1p_v2`
- Repair ONLY one broken item: `/skill site fix ccv_1p_v2 T3.01`
- Inspect this blueprint: `/skill site blueprint ccv_1p_v2 T3`
