# Explorer Box UI, External Launcher & Interactive HTML5 Report Standards

Rules for building IE11-safe Explorer Box pages (`overview.html`, `summary.html`), the zero-flash `alteryx-chrome:` launcher, and natively generated interactive HTML5 executive reports.

## 1. Explorer Box (`IE11` / Trident) Compatibility

Alteryx Designer's `HtmlBox` renders via embedded IE11 / Trident. Every `overview.html` and `summary.html` must follow these rules:

- Always include `<meta http-equiv="X-UA-Compatible" content="IE=edge" />` as the first tag in `<head>`.
- Use **`display: table` / `display: table-cell`** for multi-column layouts inside Explorer Boxes — **avoid CSS Grid and Flexbox** in `overview.html` and `summary.html`.
- **Fixed `1200px` Proportional Zoom Lock:** Prevent reflow and scrollbars at any Designer canvas zoom level:

```css
html, body {
  margin: 0;
  overflow: hidden;
}
body {
  width: 1200px;
}
```

```javascript
function fitToBox() {
  var w = document.documentElement.clientWidth || window.innerWidth || 1200;
  if (w > 0) {
    document.body.style.zoom = (w / 1200);
  }
}
fitToBox();
window.onload = fitToBox;
window.onresize = fitToBox;
```

- **Crisp Logos in IE11:**
  - Pre-render raster PNG wordmarks at exact **1:1 display pixel dimensions** (e.g., `assets/alteryx-wordmark-snow.png` at `101×30 px` using `.NET` `HighQualityBicubic` resampling).
  - Lock explicit `width="101" height="30"` attributes and `-ms-interpolation-mode: bicubic;` so IE11 never performs pixelated downscaling.
  - *Customer-branded demos only:* embed the client emblem as clean inline `<svg>` (`assets/<client>-icon.svg`). Omit completely for generic demos.

## 2. Overview Page (`overview.html`) Layout

Rendered inside `<Suite> Demo Overview.yxmd` at **`width="1200" height="1092"`** (sized for zero scrollbars):

- **Hero Banner:**
  - Dark `Slate #1E1E1E` background, **`5px 45° Sunrise` (`#FFC500` → `#F569FF`) top strip**, **`4px Ocean #006FE5` bottom border**.
  - **Left column:** `Alteryx in Action` title + intentional **2-line subtitle** (`<br />`).
  - **Right column (`.hero-right-stack`):**
    - *Customer-branded demos:* Top-aligned `alteryx | [Client Emblem] Client Name` lockup directly above an evergreen `Executive Briefing` card (`width: 100%` so it matches the exact width of the logo lockup).
    - *Generic demos (no customer specified):* Top-aligned monochrome `alteryx` wordmark (optionally `alteryx | <Domain>` text lockup — no customer logo or customer name) directly above an evergreen `Executive Briefing` (or `<Domain> Showcase`) card.
    - Never hardcode a session date.
- **Value Section:** Concise audience-facing headline + value copy (emphasizing **Alteryx One** platform governance, automation, and controls — uniting **flexibility** through the **Designer business-friendly interface** with a **secure production platform**; **never** mentioning *"end user compute"* / *"end-user compute"* / *"EUC"*) + callout box + 3-column (`display: table`) value pillars. Never include internal presenter labels (`"Platform Positioning:"`) or instructions (`"Click any card to open…"`).
- **Workflow Cards:**
  - **No arbitrary numbers** (`Use Case 1` / `Use Case 2`) unless workflows are a mandatory sequential pipeline.
  - Top row: workflow title + **`Open Workflow →`** button.
  - Dedicated **`.workflow-badges-row`** directly underneath the title so outcome badges never wrap awkwardly.
  - Functional business-outcome description + deliverables summary (never tool mechanics like `RegEx`, `3-Way Join`, `L/J/R`, `CSV`).
- **Outputs Preview Bar:** Dark `Slate #1E1E1E` bar with 1-click external links (`↗`) to HTML reports, Excel client packs, and AI-ready datasets.

## 3. Embedded Workflow Brief (`summary.html`) Layout

Rendered inside each use-case `.yxmd` at **`x="54" y="210" width="1200" height="336"`** (zero scrollbars):

- Set **`body { padding: 0; width: 1200px; }`** so the brief spans edge-to-edge flush with the `1200px` banner, title, and subtitle above it.
- Structure top-to-bottom:
  1. Top `45° Sunrise` accent strip.
  2. Header row: workflow title + **`← Back to Overview`** link + domain pill (no arbitrary use-case numbers).
  3. 3-column `display: table` summary: **1. The Business Issue**, **2. The Alteryx Solution**, **3. Value Delivered** (emphasizing Alteryx One governance, automation, and controls alongside Designer's business-friendly flexibility — never mentioning *"end user compute"* or *"EUC"*).
  4. Dark `Slate #1E1E1E` deliverables footer bar with 1-click links (`↗`) to outputs.

## 4. Relative Link Resolution & Zero-Flash `alteryx-chrome:` Protocol

### Why a Custom Protocol Handler Is Required

Embedded IE11 disables ActiveX, opens `file:///` links inside IE or the Explorer Box, and normalizes `C:\...` to `file:///C:/...` (causing Designer to open duplicate `.yxmd` tabs even when workflows are already open via `.yxwg`). Windows 11 blocks `.vbs`, and `powershell.exe -WindowStyle Hidden` flashes a console window.

### Runtime Link Resolution in `overview.html` & `summary.html`

Store relative paths in `data-rel="..."` (with relative `href` fallback) and rewrite links dynamically from `window.location.href`:

```javascript
(function bindRelativeLinks() {
  var baseUrl = window.location.href.split("?")[0].split("#")[0];
  var baseDir = baseUrl.replace(/^file:\/+/i, "").replace(/[^\/\\]+$/, "");
  baseDir = decodeURIComponent(baseDir).replace(/\//g, "\\");

  function resolveWinPath(rel) {
    var parts = (baseDir + rel.replace(/\//g, "\\")).split("\\");
    var stack = [];
    for (var i = 0; i < parts.length; i++) {
      var p = parts[i];
      if (!p || p === ".") continue;
      if (p === "..") {
        if (stack.length > 1) stack.pop();
      } else {
        stack.push(p);
      }
    }
    return stack.join("\\");
  }

  var links = document.querySelectorAll("a[data-rel]");
  for (var i = 0; i < links.length; i++) {
    var target = resolveWinPath(links[i].getAttribute("data-rel"));
    links[i].setAttribute("href", "alteryx-chrome:" + encodeURI(target));
  }
})();
```

### Launcher & Registration

- Compile `scripts/OpenInChrome.exe` using [../scripts/Build-OpenInChrome.ps1](../scripts/Build-OpenInChrome.ps1):
  - Tiny ~4.6 KB C# `WindowsApplication` executable (zero console subsystem = zero flash).
  - Strips `alteryx-chrome:`, decodes `%20` / URI escapes, normalizes to canonical Windows backslashes (`C:\...`).
  - Launches `.xlsx` and `.yxmd` via Windows Shell (`UseShellExecute = true`) so Excel opens directly and Designer switches to the already-open `.yxmd` tab with zero duplicates.
  - Launches `.html` reports and folder paths in **Google Chrome** with `--disable-features=AutofillAiWalletPrivatePasses` (never `msedge`).
- Register per-user `HKCU\Software\Classes\alteryx-chrome` and `HKCU\Software\Microsoft\Internet Explorer\ProtocolExecute\alteryx-chrome\WarnOnOpen = 0` via [../scripts/Register-AlteryxChromeProtocol.ps1](../scripts/Register-AlteryxChromeProtocol.ps1) (supports `-Uninstall`, requires no admin rights).
- Document the setup and uninstall steps in `scripts/EXPLORER_BOX_CHROME_LAUNCHER.md`.

## 5. Interactive HTML5 Executive Report Standards

Every generated interactive HTML5 report (`<Use Case Title>/data/output/<Interactive_Report>.html`) runs in modern Chrome (modern CSS Grid/Flexbox allowed here). Generate it using the **HTML Report** (`alteryx-html-report`, `HTMLReport_*`) custom tool in **Custom HTML Template mode** (`.\data\template\report_shell.html` with `{{JSON_DATA}}` and optional `{{REPORT_TITLE}}`, `{{GENERATED_AT}}`, `{{ROW_COUNT}}`, `{{COLUMN_COUNT}}`, `{{GROUP_VALUE}}`) whenever installed locally (falling back to the native `\0` pipeline only if `HTMLReport` is not installed). Every report must satisfy all of these standards:

- **100% Offline-Safe:** Zero external CDN dependencies (no Google Fonts CDN, no Chart.js CDN, no external CSS/JS URLs).
- **Standardized Header:** Matches `overview.html`:
  - `5px 45° Sunrise` top strip (`#FFC500` → `#F569FF`)
  - Dark `Slate #1E1E1E` header bar with `4px Ocean #006FE5` bottom accent
  - Self-contained embedded base64 monochrome Snow `alteryx` wordmark
  - *Customer-branded demos:* inline client emblem `<svg>` and simplified client name next to the wordmark; *generic demos:* omit client emblem and name completely (pure `alteryx` wordmark)
  - Domain pill and **Print / Save PDF** button (`window.print()`)
- **Single Report-Wide Currency Indicator:**
  - Display **`All figures in EUR`** (or target currency) **once** in the hero badge strip.
  - Remove redundant currency symbols (`€`, `$`, `£`) and `(EUR)` suffixes from KPI cards, chart titles, and table headers.
- **Consistent KPI Left Accent Bars:**
  - Give **every** KPI card a `4px` left accent bar using official brand tokens:
    - `Ocean #006FE5` — lead KPI
    - `Slate #1E1E1E` — supporting financials
    - `Sunflower #FFC500` — exceptions / attention items
    - `Mint #00F2A2` — balanced / pass controls
- **Audit-Intuitive Exception Badges:**
  - Warnings / tolerances: **amber** (`#FEF3C7` background / `#92400E` text).
  - Escalations / errors: **audit red** (`#FEE2E2` background / `#B91C1C` text).
  - **Never** use magenta or purple for audit exceptions.
- **Symmetrical Side-by-Side Charts:**
  - Equal `1fr 1fr` card widths.
  - Identical `.bar-row` grid column widths so left and right bar tracks align symmetrically.
  - Right-aligned `tabular-nums` values (`.num, th.num, td.num`).
  - Tight spacing with minimal dead whitespace.
  - Inline color legends (e.g., `● Debit (+)  ● Credit (−)` or `● Matched  ● Bank Fee  ● Escalation`).
- **Interactive Tables:**
  - **Click-to-sort headers:** `Ocean` hover/active highlight, `↕` / `▲` / `▼` indicators, smart numeric / text / days parsing.
  - **Drag-to-resize column handles:** `.col-resizer` with `cursor: col-resize` calling `e.stopPropagation()` so resizing never triggers column sorting.
  - Live search input and filter chips/tabs.
