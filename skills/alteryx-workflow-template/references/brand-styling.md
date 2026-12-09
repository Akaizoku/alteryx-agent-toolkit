# Alteryx Brand Guidelines — Workflow Template Styling Reference

Maps the official **[Alteryx Brand Guidelines (July 2026)](https://brand.alteryx.com/guidelines/guide/ae8b19ba-f328-4cd8-885c-dc55f7e93517/page/c68b6bff-b9ed-4c0b-9ec4-ac9e146f58b1)** to Alteryx Designer Desktop workflow templates (`.yxtd`).

---

## 1. Color Palette Mapping (Legacy vs. Current)

| Element | Legacy (Pre-2026) | Alteryx Brand Guidelines | HEX / RGB |
|:---|:---|:---|:---|
| **Dark Banner Base** | Deep Space `#00263E` (`0, 38, 62`) | **Slate** | `#1E1E1E` (`30, 30, 30`) |
| **Light Banner Base** | Gold `#AA9767` (`170, 151, 103`) | **Dove** | `#F0F0F0` (`240, 240, 240`) |
| **Canvas / TextBox Fill** | White `#FFFFFF` | **Snow** | `#FFFFFF` (`255, 255, 255`) |
| **Title & Description Text** | `#00263E` (`0, 38, 62`) | **Slate** | `#1E1E1E` (`30, 30, 30`) |
| **Banner Category Block (Lead)** | `#1276BD` | **Ocean** | `#006FE5` (`0, 111, 229`) |
| **Banner Corner Accent Bar** | Gold `#AA9767` | **Sunrise Gradient (45°)** | `#FFC500` → `#F569FF` at `45°` |
| **Secondary Block Accents** | — | **Orchid / Sunflower / Mint** | `#F569FF` / `#FFC500` / `#00F2A2` |
| **ToolContainer Fill** | `#ECF2F2` | **Dove** | `#F0F0F0` (`240, 240, 240`) |
| **ToolContainer Text & Border** | `#314C4A` | **Slate** (or **Ocean** `#006FE5`) | `#1E1E1E` (`30, 30, 30`) |

### Approved Text / Background Pairings in Banners & Containers
- **On `Slate` (`#1E1E1E`):** `Snow` (`#FFFFFF`), `Dove` (`#F0F0F0`), `Ocean 40` (never full-strength Ocean text on Slate), `Orchid`, `Sunflower`, `Mint`.
- **On `Dove` (`#F0F0F0`) or `Snow` (`#FFFFFF`):** `Slate` (`#1E1E1E`), `Ocean` (`#006FE5`), `Orchid 60`, `Sunflower 70`, `Mint 60`.
- **On `Ocean` (`#006FE5`) Category Block:** `Snow` (`#FFFFFF`).
- **On `Sunrise`, `Orchid`, `Sunflower`, or `Mint` Category Block:** `Slate` (`#1E1E1E`).

### Usage Ratio
- **Neutrals (`Snow`, `Dove`, `Slate`):** ~75%
- **Sunrise Gradient (`#FFC500` → `#F569FF`, 45°):** ~10%
- **Ocean (`#006FE5`):** ~6%
- **Orchid / Sunflower / Mint:** ~3% each (never exceed 2 accent colors in a single composition).

---

## 2. Wordmark & Lockup Rules

- **Monochrome Wordmark Only:** The lowercase `alteryx` wordmark (`assets/alteryx-wordmark.png`) must be rendered strictly in **`Snow` (`#FFFFFF`)** on dark (`Slate`) banners or **`Slate` (`#1E1E1E`)** on light (`Dove`/`Snow`) banners.
- **Minimum Clear Space:** Maintain clear space of at least **1× the height of the letter `"x"`** on all sides of the wordmark.
  - In the `1920×96` banner, the wordmark is rendered at `x=40, y=28, width=135, height=40`. The height of `"x"` is `22.5px`, giving `28px` vertical clear space and `>= 40px` horizontal clear space.
- **Optional Text Lockup (`--tagline`):**
  - Placed to the right of the `alteryx` wordmark, separated by a vertical pipe (`|`) of height `40px` (= height of the wordmark) and spaced `24px` (`~1× width of "x"`) on each side.

---

## 3. Banner Illustration & Shape Construction (`1920×96`)

Alteryx Brand Guidelines explicitly prohibit **particle waves**. Instead, the middle-right transition zone (`x=848..1312`) uses official foundational shapes and line elements:
1. **Uniform 8px Data Grid:** Regular matrix of crisp `3px` dots spaced on an `8px` grid (`x=848..944, y=16..80` and `x=1248..1304, y=16..64`).
2. **Forward Horizontal Arrow:** `2px` (`>= 1.5pt`) right-pointing line arrow (`x=920..992, y=48`). Arrows must never point downward.
3. **Foundational Geometric Shapes:** Subtle neutral semicircle (`x=960..1120`) and twin forward-pointing chevrons (`x=1120..1248`) in `Slate 90` (`#2A2A2A` / `#333333`) on Dark theme or stepped `Dove` (`#E2E2E2` / `#D6D6D6`) on Light theme, visualizing data-to-insight momentum without competing with text.
4. **Category Block & 45° Sunrise Accent Bar:**
   - Category block at `x=1312, y=16, width=608, height=64` (`8px` modular increments).
   - Overlapped at its bottom-left corner (`x=1264, y=72, width=96, height=12`) by the signature **45° `Sunrise` gradient bar** (`#FFC500` → `#F569FF`).

---

## 4. Theme Assignment Across Template Categories

When generating a suite of templates (like the 17 templates in `templates/`), use:
- **Dark Theme (`Slate #1E1E1E` banner):** Technical, horizontal, and platform templates (`Advanced Analytics`, `Computer Vision`, `Enablement`, `Live Demo`, `Location Insights`, `Machine Learning`, `Snowflake`, `Solution Engineering`, `Text Mining`).
- **Light Theme (`Dove #F0F0F0` banner):** Industry vertical and line-of-business templates (`CPG + Retail`, `Education`, `Healthcare`, `Human Resources`, `Office of Finance`, `Public Sector`, `Sales Operations`, `State & Local Government`).

---

## 5. CODE Tone of Voice for Workflow Text

When populating `Title`, `Description`, and `ToolContainer` captions, follow **CODE**:
- **Conversational:** Human, natural phrasing (e.g., `"Prepare and blend customer records"` rather than `"Execution of ETL sub-routine"`).
- **Open:** Accessible to both business analysts and builders; explain *why* a stage exists.
- **Direct:** Concise, active-verb headings and descriptions with zero filler.
- **Engaging:** Confident, outcome-focused copy that turns data into action.
