# End-to-End Pre-Delivery Verification Checklist

Run all 4 audit gates before declaring any Alteryx demo suite complete. Execute [../scripts/Test-DemoSuite.ps1](../scripts/Test-DemoSuite.ps1) (which delegates core `.yxmd` XML, brand, `<MetaInfo>`, container, comment-truncation, tool-spacing, and wire checks to `alteryx-workflow-builder/scripts/Test-Workflow.ps1`) to automate Gates 1, 3, and 4, and `Invoke-AlteryxWorkflow.ps1 -Json` (from `/alteryx-designer`) for Gate 2.

## Gate 1: Alteryx Brand Guidelines & Workflow XML Audit

- [ ] **Zero legacy pre-2026 hex colors** (`#00263E`, `#AA9767`, `#314C4A`, `#ECF2F2`) across all `.yxmd`, `.yxtd`, `.html`, `.css`, and `.py` files.
- [ ] **Typography:** `Inter` font configured across templates, banners, titles, subtitles, and stage container headers (never `Segoe UI` or `Helvetica`).
- [ ] **Exact `1200px` Header Stack** on every use-case `.yxmd`:
  - `ToolID 1` Banner: `x="54" y="54" width="1200" height="60"`, `<Shape shape="3" />`, matching `overview.html` (co-branded `alteryx | [Client Emblem] Client Name` lockup for company-branded demos, or pure `alteryx` / `alteryx | <Domain>` with no company name or logo for generic demos).
  - `ToolID 2` Title: `x="54" y="126" width="1200" height="40"`, `Inter 24pt Bold`, `<Shape shape="3" />`.
  - `ToolID 3` Subtitle: `x="54" y="174" width="1200" height="28"`, `Inter 9.75pt Regular`, `<Shape shape="3" />`.
  - Standalone `HtmlBox`: `x="54" y="210" width="1200" height="336"`, `<URL>.\summary.html</URL>`, `<HideAddressBar value="True" />` (no wrapping container).
- [ ] **Borderless Comments (`Shape = None`):** Every `TextBox` comment in every workflow (banner, title, subtitle, stage comments, and blank spacers) has `<Shape shape="3" />`.
- [ ] **Uniform Stage Containers, 1-Grid-Space Container Gap & Non-Truncating Comments:** All 5 stage `ToolContainer`s share the exact same top (`y="557"`) and bottom positions (using **`12×12` / 1×1 grid space** whitespace `<Shape shape="3" />` spacer comments containing a single space so they are selectable/movable and lock top/bottom extents), maintain at least **1 grid space (`12px` on Alteryx's `12px` grid)** of clear gap between adjacent container outer borders (both XML `<Position>` bounds and `<ChildNodes>` + `Margin` effective bounds so containers never overlap), and have top comment `TextBox`es at `y="606"`, `width >= 200px`, calculated `height` fitting full wrapped text with zero clipping (verified via GDI+ `MeasureString` in `Test-Workflow.ps1`), and `>= 20px` vertical clearance above the first row of tools.
- [ ] **Tool Spacing (Minimum 5 Grid Spaces Standard / 9 Grid Spaces Interface):** Every pair of standard workflow tools has at least **5 grid spaces (`60px`, one tool width) of empty gap** (`max(|x2 - x1|, |y2 - y1|) >= 120px`), and every pair of Interface tools (`Questions.*`, `Action`, `Condition`, `ErrorMessage`) has at least **9 grid spaces (`108px`) of empty gap** (`max(|x2 - x1|, |y2 - y1|) >= 168px`) on the `12px` grid so icons and annotations never overlap.
- [ ] **Native + Approved Custom `.yxi` Tools & Engine Settings:** Zero ad-hoc Python/R/Run Command tools (unless explicitly approved); `RunE2="T"`, `<RunWithE2 value="True" />`, `<LayoutType>Horizontal</LayoutType>`. When installed locally:
  - Interactive HTML reports are generated via **`HTMLReport_*`** ([`alteryx-html-report`](https://github.com/Akaizoku/alteryx-html-report)) in Custom HTML Template mode.
  - Workflows requiring FX conversion with **`EUR`** base currency use **`ECB_Euro_FX_Reference_Rates_*`** ([`alteryx-ecb-fx-rates`](https://github.com/Akaizoku/alteryx-ecb-fx-rates)), and workflows with **`GBP`** base currency use **`BoE_Spot_Rates_*`** ([`alteryx-boe-fx-rates`](https://github.com/Akaizoku/alteryx-boe-fx-rates)).
- [ ] **Populated `<MetaInfo>`:** `<NameIsFileName value="False" />` with non-empty `Name`, `Description`, `CategoryName`, `SearchTags`, `Author`, `Company`, and `Copyright` on every `.yxmd` (including `<Suite> Demo Overview.yxmd`).
- [ ] **Multi-Input Connection Names, Forward Flow & Wireless Feeds:** All `Union` / multi-input wires have business stream names (no `#1`/`#2`); **no visible connection goes backward** (`destination.x < origin.x` must use `Wireless="True"`); long cross-stage reference feeds also use `Wireless="True"`.
- [ ] **Copy Rules:** Simplified company brand name when company-branded (or zero company names/logos when building a generic domain/use-case demo), no hardcoded session dates, no `"Use Case 1"` / `"Use Case 2"` labels (unless sequential), no internal presenter labels, functional outcome copy only, **zero mentions of `"end user compute"` / `"end-user compute"` / `"end-user computing"` / `"EUC"`**, and clear positioning of **Alteryx One** platform governance, automation, and controls (combining flexibility through the **Designer** business-friendly interface with a secure production platform).

## Gate 2: Local Alteryx Engine Execution (`Invoke-AlteryxWorkflow.ps1 -Json`)

- [ ] Every use-case `.yxmd` executes cleanly via `Invoke-AlteryxWorkflow.ps1 -Json` with **0 errors**.
- [ ] Record diagnostics confirm substantive row counts through all 5 stages (no empty streams on primary paths).
- [ ] Every exception/unmatched stream emits the exact expected `Message` tool `Warning` (`Priority="High"`) in the Results log.

## Gate 3: Output Integrity

- [ ] **Formatted Excel Packs:** Range overwrite preserves all formulas, number formats, styles, and sheets; summary cells evaluate to the exact expected totals.
- [ ] **Interactive HTML Reports:**
  - Zero unresolved `{{...}}` placeholders.
  - Parseable live JSON embedded in the HTML matches Excel pack totals 100%.
  - Zero external CDN links (`http://` / `https://` `<script>` or `<link>` tags).
  - Single report-wide currency badge; 4px left accent bars on all KPI cards; amber/red exception badges (no magenta/purple); click-to-sort and `.col-resizer` drag-to-resize present.
- [ ] **Executive A4 Portrait PDF One-Pagers (Suite Overview + Per-Use-Case):**
  - Repository root contains `<Suite> Demo Overview.pdf` (`210mm × 297mm`, strictly `pages=1`) summarizing the full suite (4-Card KPI Strip, Executive Overview, workflow breakdown cards with verified `Live Result:` boxes, side-by-side `1360×860` HTML report screenshots, Synchronized Deliverables bar, and 3 platform value pillars).
  - Each use-case folder contains `<Use Case Title>.pdf` (`210mm × 297mm`, strictly `pages=1`), embedding an inline `.yxmd` vector SVG diagram and a live `1360×860` headless Chrome HTML report screenshot.
  - Every PDF is visually verified via a `794×1123` PNG preview for zero overflow, uniform alignment, and clean wrapping.
- [ ] **AI-Ready CSVs:** Clean UTF-8 headers, ISO `YYYY-MM-DD` dates, balanced totals matching Excel & HTML reports, and multi-period date coverage.
- [ ] **Presenter Script (`demo.md`) Structure & Accuracy:** `demo.md` includes a Table of Contents, cleanly separates **Part 1 — Configuration & Pre-Demo Setup** from **Part 2 — Live Demo Script** (Great Demo! flow starting in Agent Studio and peeling back to the underlying workflows), and all 5 live prompts have expected answers verified directly against the live CSV outputs.

## Gate 4: Portability, Link & Repeatability Audit

- [ ] **Zero hardcoded absolute repository paths** (e.g., `C:\Users\...`, `D:\...`) in `.yxmd`, `.yxwg`, `.html`, `.py`, `.ps1`, or `.md` files.
- [ ] **Relative Link Resolution:** Every `data-rel="..."`, `<File>`, `<URL>`, and `<document file="...">` reference resolves to an existing file or folder relative to its containing document.
- [ ] **Launcher Integrity:** `scripts/OpenInChrome.exe` exists, targets **Google Chrome** with `--disable-features=AutofillAiWalletPrivatePasses` (never `msedge`), and `scripts/Register-AlteryxChromeProtocol.ps1` supports both install and `-Uninstall`.
- [ ] **Optional Setup & `C:\demo` Junction Script:** `scripts/Setup-DemoEnvironment.ps1` and `scripts/Set-DemoJunction.ps1` are present in `scripts/` (not forced automatically during build, so users can run them manually if they want to). `Set-DemoJunction.ps1` creates the `C:\demo` NTFS directory junction, immediately runs `attrib +S C:\demo /L` (applying `+S` to the junction link itself rather than the target folder), writes `desktop.ini` with `IconResource=%SystemRoot%\System32\SHELL32.dll,207` (`Hidden, System`), refreshes the shell icon, and pins `C:\demo` to File Explorer Quick Access. Both `README.md` and `demo.md` Part 1 document this as an optional setup step.
- [ ] **100% Repeatability:** Running `scripts/Reset-DemoEnvironment.ps1` followed by re-running every workflow via `Invoke-AlteryxWorkflow.ps1 -Json` reproduces identical, clean outputs with 0 errors.
