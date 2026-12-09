# Executive A4 Portrait PDF One-Pager Generation Standards

Automatically generate branded, single-page **A4 portrait (`210mm × 297mm`)** PDF executive one-pagers across the demo suite:

1. **Suite Overview One-Pager (repository root):** `<Suite> Demo Overview.pdf` (`<Suite>` = simplified company name for company-branded demos, or target domain/area for generic demos) — executive rollup summarizing all demo workflows, combined AMP runtime, verified live results, side-by-side HTML report screenshots, synchronized deliverables, and Alteryx One platform governance pillars.
2. **Per-Use-Case One-Pagers (each use-case folder):** `<Use Case Title>\<Use Case Title>.pdf` — focused single-workflow brief featuring an inline `.yxmd` vector `<svg>` diagram and live interactive HTML output screenshot.

Execute this phase **after** workflows have run cleanly on the local Alteryx Engine so screenshots capture real live HTML outputs and every KPI, `Live Result`, and AMP runtime badge reflects actual execution timing and verified numbers.

---

## Step 1: Capture Real Output Screenshots via Headless Chrome

Render each use-case's live generated interactive HTML report/dashboard (`<Use Case Title>\data\output\<Interactive_Report>.html`) using **`chrome.exe`** (never `msedge`) with all required flags:

- `--headless=new`
- `--disable-gpu`
- `--hide-scrollbars` (**mandatory** so no vertical or horizontal scrollbar appears in the captured HTML output screenshot)
- `--disable-features=AutofillAiWalletPrivatePasses`
- `--user-data-dir=<temp_profile>` (**mandatory** so headless Chrome does not silently hand off to an already-open desktop Chrome window)
- `--window-size=1360,860`
- `--screenshot=<out.png>`

Launch **synchronously** (`subprocess.run(..., check=True)` in Python or `Start-Process -Wait` in PowerShell) and clean up `<temp_profile>` after capture.

```python
import subprocess, tempfile
from pathlib import Path

with tempfile.TemporaryDirectory(prefix="chrome_onepager_") as tmp_profile:
    subprocess.run(
        [
            chrome_exe,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--disable-features=AutofillAiWalletPrivatePasses",
            f"--user-data-dir={tmp_profile}",
            "--window-size=1360,860",
            f"--screenshot={out_png}",
            Path(report_html).resolve().as_uri(),
        ],
        check=True,
    )
```

---

## Step 2: Render Crisp Vector Workflow Visuals Directly from `.yxmd` XML

Parse each use-case's `.yxmd` XML directly (`GuiSettings`, `Properties/Annotation`, `Connections`, `ToolContainer`) to generate an **inline `<svg>` canvas diagram** instead of low-DPI canvas screenshots:

- **Stage Containers (`ToolContainer`):**
  - Style with Alteryx Brand Guidelines: `Dove #F0F0F0` fill, `Slate #1E1E1E` header bar with `Snow #FFFFFF` bold stage caption, and **uniform top alignment across all stages**.
- **Color-Coded Tool Nodes:**
  - Group and color-code tool icons/badges by functional category:
    - **Input / Output** (e.g., `DbFileInput`, `DbFileOutput`, `TextInput`)
    - **Prep** (e.g., `AlteryxSelect`, `Filter`, `Formula`, `Sort`, `Sample`, `DataCleansePro`, `Message`)
    - **Join** (e.g., `Join`, `Union`, `AppendFields`, `FindReplace`)
    - **Transform** (e.g., `Summarize`, `CrossTab`, `Transpose`, `RegEx`, `TextToColumns`)
    - **Macro / API** (e.g., `Download`, `JSONParse`, custom `.yxmc` macros)
    - **Reporting** (e.g., HTML report assembly / reporting outputs)
  - Render clean, functional **2-line annotations** underneath each node (sourced from `<Annotation>`).
- **Connections:**
  - Draw smooth **cubic Bezier curves** between connected tool anchors.
  - Use **solid strokes** for standard connections and **dashed strokes** (`stroke-dasharray`) for `Wireless="True"` connections.

---

## Step 3: Assemble Self-Contained A4 Portrait HTML (`210mm × 297mm`)

Generate a self-contained HTML file (zero external CDN dependencies; all images embedded as base64 data URIs) enforcing exact single-page print geometry:

```css
@page {
  size: A4 portrait;
  margin: 0;
}

* {
  box-sizing: border-box;
  -webkit-print-color-adjust: exact;
  print-color-adjust: exact;
}

html, body {
  margin: 0;
  padding: 0;
  width: 210mm;
  height: 297mm;
  overflow: hidden;
  font-family: "Inter", Arial, sans-serif;
  color: #1E1E1E;
  background: #FFFFFF;
}

.page {
  width: 210mm;
  height: 297mm;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}
```

### Mandatory Top-to-Bottom Page Layout — Per-Use-Case One-Pager (`<Use Case Title>.pdf`)

1. **Top Accent Bar:** `2.2mm` tall `45° Sunrise` gradient (`linear-gradient(45deg, #FFC500 0%, #F569FF 100%)`).
2. **Hero Header (`Slate #1E1E1E` + `Ocean #006FE5` bottom rule):**
   - **Left:** Use-case title (simplified, no arbitrary numbers) & concise business subtitle.
   - **Right:** Crisp base64-embedded monochrome `Snow #FFFFFF` `alteryx` wordmark (plus inline `<svg>` company emblem lockup when company-branded; pure `alteryx` wordmark when generic), paired with the domain pill.
3. **4-Card Impact KPI Strip:**
   - Four equal-width KPI cards with `4px` left accent bars in official brand tokens: **`Ocean #006FE5`**, **`Sunflower #FFC500`**, **`Mint #00F2A2`**, and **`Slate #1E1E1E`**.
4. **Section 01 — Executive Overview & Value Summary:**
   - 3-column brief: **The Business Challenge**, **The Alteryx Solution**, **Value Delivered** — written strictly in functional, non-technical CODE voice, emphasizing **Alteryx One** platform governance, automation, and controls (combining flexibility through the **Designer** business-friendly interface with a secure production platform) and never mentioning *"end user compute"* / *"EUC"*.
5. **Section 02 — Automated Alteryx Workflow:**
   - Inline `.yxmd` vector `<svg>` diagram constrained to `max-height: 52mm`.
   - Caption bar showing governed visual lineage and a **`white-space: nowrap`** AMP runtime badge (e.g., `AMP Engine • 1.8s`).
6. **Section 03 — Executive Output in Action:**
   - Embedded base64 PNG screenshot of the live HTML report styled with `max-height: 75mm; object-fit: contain; object-position: top center;`.
   - **Synchronized Deliverables** caption bar listing all generated output files (Excel client pack, exception/control log, interactive HTML report, AI-ready CSV).
7. **Pinned Slate Footer (`margin-top: auto;`):**
   - Dark `Slate #1E1E1E` bar with `Snow #FFFFFF` text: `Alteryx × <Client> • Get your data ready for anything.` (company-branded) or `Alteryx • Get your data ready for anything.` (generic).

### Mandatory Top-to-Bottom Page Layout — Demo Suite Overview One-Pager (`<Suite> Demo Overview.pdf`)

Use the exact same A4 portrait (`210mm × 297mm`) print CSS and zero-CDN self-contained HTML structure, structured top-to-bottom as follows:

1. **Top Accent Bar:** `2.2mm` tall `45° Sunrise` gradient (`linear-gradient(45deg, #FFC500 0%, #F569FF 100%)`).
2. **Hero Header (`Slate #1E1E1E` + `Ocean #006FE5` bottom rule):**
   - **Left:** Suite title (e.g., domain headline such as `Financial Control & Reporting`) & concise 2-line business subtitle summarizing the end-to-end scope.
   - **Right:** Crisp base64-embedded monochrome `Snow #FFFFFF` `alteryx` wordmark (plus `|` inline `<svg>` company emblem and simplified company name when company-branded; pure `alteryx` wordmark when generic), paired with an `Ocean #006FE5` **`Demo Suite Overview`** pill.
3. **4-Card Suite Impact KPI Strip:**
   - Four equal-width KPI cards with `4px` left accent bars in official brand tokens (`Ocean #006FE5`, `Sunflower #FFC500`, `Mint #00F2A2`, `Slate #1E1E1E`) rolling up live suite metrics:
     1. **Modules / Workflows** (e.g., `2 Workflows` / `3 Workflows`)
     2. **Exceptions / Controls Isolated** (total verified exceptions flagged across all modules)
     3. **Synchronized Outputs** (e.g., `8 Deliverables` / `12 Deliverables` — Excel packs, logs, HTML & AI)
     4. **Combined Runtime** (total AMP Engine runtime across all workflows, e.g., `1.4 Seconds`)
4. **Section `01` — Executive Overview & Value Summary:**
   - 3-column brief with top accent bars: **The Business Challenge**, **The Alteryx Solution**, **Value Delivered** — written in functional, non-technical CODE voice, emphasizing **Alteryx One** platform governance, automation, and controls alongside **Designer's** business-friendly interface (never mentioning *"end user compute"* / *"EUC"*).
5. **Section `02` — End-to-End Suite Breakdown:**
   - Framed `Dove #F0F0F0` container holding one equal-width card per workflow (2-column or 3-column grid, connected by subtle `Ocean` `→` flow arrows when modules form a logical sequence):
     - **Card Header (`Slate #1E1E1E`):** Domain pill/badge (using distinct brand accents such as `Ocean`, `Mint`, `Sunflower`) on the left + actual per-workflow AMP runtime (e.g., `0.4s`) on the right.
     - **Card Body (`Snow #FFFFFF`):** Workflow title (no arbitrary numbers unless sequential), concise 1–2 sentence functional summary, 3 business-outcome bullets, and a highlighted **`Live Result:`** callout box displaying verified numbers computed from actual workflow execution.
   - **Suite Narrative Footer Row (inside Section 02):** One-line unified flow narrative on the left + **`AMP Engine • <total>s Total`** pill (`Slate #1E1E1E` background, `Mint #00F2A2` text, `white-space: nowrap`) on the right.
6. **Section `03` — Executive Outputs & Governance in Action:**
   - **Side-by-Side Live Output Previews:** Equal-width columns (matching the workflow count) embedding the base64 `1360×860` headless Chrome screenshot of each workflow's live HTML report, each with a clean subtle frame, workflow title, and 1-line verified KPI caption directly below.
   - **Synchronized Suite Deliverables Bar** (`Dove #F0F0F0` background with `4px Ocean #006FE5` left accent): Concise summary of all generated deliverables per run (formatted Excel packs, exception/control logs, interactive HTML reports, and multi-period AI-ready datasets).
   - **3-Column Platform Value Pillars:** Three compact equal-width cards directly below the deliverables bar highlighting the dual value of Alteryx:
     1. **Business-Friendly Interface** (visual, business-friendly Designer workflow building without code or IT bottlenecks)
     2. **Platform-Wide Governance** (Alteryx One controlled versioning, role-based access, automation, controls, and click-through audit lineage)
     3. **AI-Ready Intelligence** (clean multi-period outputs powering natural-language queries in Auto Insights & Agent Studio)
7. **Pinned Slate Footer (`margin-top: auto;`):**
   - Dark `Slate #1E1E1E` bar with `Snow #FFFFFF` text: `Alteryx × <Client> • Get your data ready for anything.` (company-branded) or `Alteryx • Get your data ready for anything.` (generic) on the left, and `<Domain> Demonstration Suite` on the right.

---

## Step 4: Print to Single-Page PDF & Visually Verify via PNG Preview

1. **Print Every One-Pager to PDF via Headless Chrome** (synchronously, using a fresh `--user-data-dir` for both `<Suite> Demo Overview.pdf` and every `<Use Case Title>\<Use Case Title>.pdf`):

```text
chrome.exe --headless=new --disable-gpu --disable-features=AutofillAiWalletPrivatePasses --user-data-dir=<temp_profile> --no-pdf-header-footer --print-to-pdf="<Output_One_Pager.pdf>" "<one_pager_html_uri>"
```

2. **Assert Single-Page PDF (`pages == 1`):**
   - Verify **every** generated PDF (Suite Overview + every use-case) contains exactly **1 page** (e.g., via `pypdf` / `pymupdf` or counting `/Type /Page` markers excluding `/Type /Pages`). Fail the build if `pages != 1`.
3. **Render `794×1123` PNG Previews & Visually Inspect:**
   - Capture an A4-proportioned preview for each one-pager using `--window-size=794,1123 --screenshot=<preview.png>` (same headless Chrome flags + `--user-data-dir=<temp_profile>`).
   - Inspect every rendered PNG image directly to confirm:
     - **Zero vertical overflow or clipped footers** (`Alteryx × <Client> • Get your data ready for anything.` or `Alteryx • Get your data ready for anything.` sits cleanly pinned at the bottom).
     - **Uniform alignment:** Uniform top alignment of workflow stage containers (per-use-case one-pagers) and equal-height workflow cards + aligned live screenshot previews (Suite Overview one-pager).
     - **Clean wrapping** on caption bars, AMP runtime badges (`white-space: nowrap`), and KPI cards.
   - If any element clips, wraps awkwardly, or overflows, iterate vertical spacing (`padding`, `gap`, `max-height`), regenerate both the PDF and PNG preview, and re-verify until crisp.
   - Remove temporary preview PNGs/HTML intermediates before final delivery (keep `<Suite> Demo Overview.pdf` at the repo root and `<Use Case Title>\<Use Case Title>.pdf` in each use-case folder).
