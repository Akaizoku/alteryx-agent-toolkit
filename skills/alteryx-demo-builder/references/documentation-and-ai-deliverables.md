# Dummy Data, Reset Tooling, Documentation & AI Deliverables

Standards for synthetic data generation, environment resets, AI-ready CSVs, non-expert READMEs, and the live Auto Insights & Agent Studio presenter script.

## 1. Deterministic Dummy Datasets & Excel Templates

- Generate all dummy input files and pristine target Excel templates via a single deterministic Python script: `scripts/generate_demo_data.py`.
- Execute via `uv run --with openpyxl scripts/generate_demo_data.py` (no global `pip install`).
- Anchor all paths relatively: `ROOT = Path(__file__).resolve().parent.parent`.
- **Plant Realistic Real-World Anomalies:**
  - Messy metadata header rows above the true header row
  - Embedded subtotal/total rows and trailing/leading whitespace
  - Signed single-column amounts or mixed date/number formatting
  - Unmapped chart-of-accounts / entity codes
  - Unstructured remittance or narrative text requiring parsing
  - Within-tolerance variances (e.g., bank fees) vs. material variances requiring escalation
  - Overdue/aging items and unidentified cash receipts
- **Multi-Period Coverage:** Span multiple dates/periods (e.g., 3 consecutive months or Q3 + Q4) so Alteryx Auto Insights immediately detects time-series trends and period-over-period changes.
- **Pristine Template Backup:** Store untouched formatted Excel client pack templates in `<Use Case Title>/data/template/` and copy them to `data/output/` on reset.

## 2. One-Click Pre-Demo Reset (`scripts/Reset-DemoEnvironment.ps1`)

- Anchor root relatively: `$root = Split-Path -Parent $PSScriptRoot`.
- Perform a clean, repeatable reset in ~1 second:
  1. Restore pristine Excel client pack templates from `data/template/` into `data/output/`.
  2. Remove generated control/exception logs, HTML5 reports, and `auto_insights/*.csv` outputs so live workflow execution visibly regenerates every deliverable.
  3. Print a concise summary of restored templates and cleared outputs.

## 3. AI-Ready CSVs (`data/output/auto_insights/<Dataset>_AI_Ready.csv`)

- Flat, granular, denormalized **UTF-8** CSVs with clean snake_case or business-readable column headers.
- **ISO `YYYY-MM-DD`** dates on every date column.
- Clear categorical segments (e.g., Fund, Legal Entity, Counterparty, Exception Status, Account Category) and additive numeric measures.
- Totals must reconcile 100% with the Excel client pack and HTML5 executive report.

## 4. Non-Expert Repository `README.md`

Design the root `README.md` so any executive, sales lead, or non-technical stakeholder can understand the demo in minutes:

- **Plain-English Narrative:** Explain the business challenge (tailored to the client when customer-branded, or the target industry/domain when generic) and each demonstration in clear, jargon-free language using the CODE tone of voice. Emphasize **Alteryx One** platform governance, automation, and controls (combining flexibility through the **Designer** business-friendly interface with a secure production platform), and **never** mention *"end user compute"* / *"end-user compute"* / *"EUC"*.
- **High-Level Mermaid Process Diagrams:**
  - Include one `mermaid` `flowchart LR` diagram per use-case.
  - Quote node labels containing parentheses or special characters (e.g., `id["Bank Statement (CSV)"]`).
  - **Never** use HTML tags (`<br/>`, `<b>`, etc.) inside Mermaid labels.
- **Domain-Only Definitions & Alphabetical Glossary:**
  - Define industry, financial, regulatory, and domain-specific terms inline on first use.
  - Include an alphabetical **Glossary** table strictly for industry, financial, regulatory, and domain-specific terms.
  - **Never** define Alteryx product names (e.g., Auto Insights, Agent Studio, Alteryx Designer) in the glossary.
- **Expanded Repository Structure:**
  - Show all nested subfolders and key files in a fenced `text` block.
  - Vertically align all `#` inline comments **2 spaces past the longest path**.
- **Per-Use-Case `<Use Case Title>/README.md`:**
  - Detailed business walkthrough, inputs/outputs table, planted anomalies summary, and AI starter prompts.

## 5. Live Presenter Runbook (`demo.md`)

Write `demo.md` at the repository root as a presenter-ready runbook structured around the **Great Demo! methodology** (*Do the Last Thing First* — start with the executive payoff in **Agent Studio**, then peel back the layers down to the underlying Alteryx workflows).

### Required Structure of `demo.md`

1. **Table of Contents** (at the top of the document, immediately after the title and 1-sentence executive summary) with anchor links to both top-level parts and every subsection so presenters can jump cleanly between setup and live delivery.
2. **Part 1 — Configuration & Pre-Demo Setup** *(offline preparation before the meeting)*:
   - **Pre-Demo Environment Checklist:** Running the optional manual `scripts/Setup-DemoEnvironment.ps1` if desired (registers `alteryx-chrome:` and optionally creates the `C:\demo` NTFS junction with `attrib +S C:\demo /L`, `%SystemRoot%\System32\SHELL32.dll,207` custom folder icon, and Quick Access pin; supports `-SkipJunction` / `-SkipQuickAccess`), running `scripts/Reset-DemoEnvironment.ps1`, verifying `<Suite> Demo.yxwg` opens cleanly, confirming `alteryx-chrome:` links launch in Chrome, and verifying all live outputs exist.
   - **Auto Insights Dataset Upload & Schema Mapping:**
     - Exact relative CSV paths (`<Use Case Title>/data/output/auto_insights/<Dataset>_AI_Ready.csv`).
     - Date column(s), Segment columns, and a **Measure Polarity table** specifying `Good` / `Bad` / `Neutral` for `"Increase is…"` on every measure.
   - **Auto Insights Preset Report Setup Table:**
     - Columns: `Report Name` | `Dataset & Measure` | `Auto Insights Report Type` | `Copy-Paste Top Description`.
   - **Agent Studio Configuration:**
     - Exact `Agent Name`, `System Instructions`, attached Auto Insights dataset(s)/reports, and risk-prioritized `Analysis Approach`.
3. **Part 2 — Live Demo Script (Great Demo! Methodology)** *(live meeting narrative, ~20–30 min)*:
   - **Layer 1 — Do the Last Thing First (Alteryx Agent Studio, ~5–7 min):**
     - Open directly in **Agent Studio** with the executive payoff — no slideware, no raw file tours, no tool wiring upfront.
     - Include **5 ready-to-paste live prompts** mapped to distinct executive/operational personas (e.g., CFO, Head of Operations, Risk & Compliance Officer, Business Unit Lead, Client Director), ordered from high-level executive KPIs to exception drill-down.
     - Every prompt must include **verified expected answers computed directly from the live CSV outputs** produced by the executed workflows (never estimated or fabricated numbers) plus a 1-sentence *"Why it matters"* talk track.
   - **Layer 2 — Peel Back to Governed Insights (Auto Insights, ~3–5 min):**
     - Transition talk track showing where the agent's answers come from: open the Auto Insights preset report(s) to highlight automated period-over-period variance drivers, anomaly detection, and governed metric definitions.
   - **Layer 3 — Peel Back to Executive Deliverables (`<Suite> Demo Overview.yxmd`, HTML5 Reports & Excel Packs, ~4–6 min):**
     - Transition from cloud AI back to the local `<Suite> Demo Overview.yxmd` executive menu (`overview.html`) and launch the interactive HTML5 executive report and formatted Excel pack to show the exact numbers reconcile 100% across AI, web, and board-pack deliverables.
   - **Layer 4 — Peel Back to the Underlying Workflows (`<Use Case Title>.yxmd`, ~8–10 min):**
     - Walk through each use-case workflow left-to-right across the 5 branded stage containers (Inputs -> Cleansing/Standardization -> Business Logic/Reconciliation -> Exception Controls & `Message` Warnings -> Governed Outputs), proving full transparency, auditability, and zero black-box logic.
     - Include a brief **Live Proof / Repeatability Cue** (optional 1-second `Reset-DemoEnvironment.ps1` + live run) and **Depth / Objection Branches** (how to pivot deeper if a technical stakeholder asks about lineage, tolerance rules, scheduling, or governance — reinforcing **Alteryx One** governance, automation, and controls alongside Designer's business-friendly flexibility, and never framing Alteryx around *"end user compute"* / *"EUC"*).
