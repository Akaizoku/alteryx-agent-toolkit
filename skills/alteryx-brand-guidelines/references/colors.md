# Alteryx Color Reference

Exact values from **Brand Guidelines (July 2026)** — Core Palette (p.26), Extended Palette
(p.27), Accessibility tints (p.28), Usage Ratios (p.29), Correct/Incorrect Usage (pp.30–31).

---

## Core palette — exact specifications

| Name | HEX | RGB | CMYK | PMS |
|:---|:---|:---|:---|:---|
| **Snow** | `#FFFFFF` | 255, 255, 255 | C0 M0 Y0 K0 | — |
| **Dove** | `#F0F0F0` | 240, 240, 240 | C0 M0 Y0 K5 | Cool Gray 1 C |
| **Slate** | `#1E1E1E` | 30, 30, 30 | C0 M0 Y0 K95 | PMS 419 C |
| **Ocean** | `#006FE5` | 0, 111, 229 | C82 M57 Y0 K0 | PMS 285 C |
| **Orchid** | `#F569FF` | 245, 105, 255 | C12 M74 Y0 K0 | PMS 238 C |
| **Sunflower** | `#FFC500` | 255, 197, 0 | C0 M23 Y100 K0 | PMS 7408 C |
| **Mint** | `#00F2A2` | 0, 242, 162 | C55 M0 Y39 K0 | PMS 338 C |

### Roles
- **Snow** — primary background color; clean, open, and modern.
- **Dove** — background color; supports layouts, adds softness and balance.
- **Slate** — background color; also used for text, lines, and structure.
- **Ocean** — lead action color; the primary accent for text on Snow and Dove backgrounds.
- **Orchid / Sunflower / Mint** — secondary colors; used in illustrations and as text on Slate backgrounds.

> Naming: the magenta is **Orchid** (not "Violet"). The blue is **Ocean** `#006FE5` (not `#0066CC`).

---

## Gradients

Apply at a **45° angle** unless otherwise specified. Do **not** change angles or color-stop positions.

| Name | Stops | Angle | Notes |
|:---|:---|:---|:---|
| **Sunrise** | Sunflower `#FFC500` → Orchid `#F569FF` | 45° | Signature gradient; energy + warmth. Use sparingly. |
| **Glacier** | Dove `#F0F0F0` → Snow `#FFFFFF` | 45° | Subtle; digital applications |
| **Carbon** | Slate `#1E1E1E` → Slate 90 | 45° | Dark; digital applications |

```css
/* Sunrise */
background: linear-gradient(45deg, #FFC500 0%, #F569FF 100%);
/* Glacier */
background: linear-gradient(45deg, #F0F0F0 0%, #FFFFFF 100%);
/* Carbon */
background: linear-gradient(45deg, #1E1E1E 0%, #2A2A2A 100%); /* Slate 90 ≈ #2A2A2A */
```

---

## Extended palette — tints (10–90)

Each core accent and Slate has a full tint ramp. Tints are used **for illustrations and to meet
accessibility/contrast requirements** — e.g., "Ocean 40" or "Orchid 60" as called out in the
pairing rules below. Higher numbers = darker/deeper; lower numbers = lighter. Snow and Dove sit at
the light end of the Slate ramp.

Ramps available: **Slate 10–90**, **Ocean 10–90**, **Orchid 10–90**, **Sunflower 10–90**,
**Mint 10–90** (plus the base color and Snow/Dove as the neutral anchors).

> When you need an exact tint hex not listed here, request it from the brand kit / brand@alteryx.com
> rather than guessing — accessibility depends on the precise value.

---

## Usage ratios

Neutrals (Snow, Dove, Slate) are the pillars of every composition. Roughly:

| Band | Share |
|:---|:---|
| Snow / Dove / Slate (neutral base) | ~75% |
| Sunrise | ~10% |
| Ocean | ~6% |
| Orchid / Sunflower / Mint | ~3% each |

Treat these as guidance, not arithmetic — the point is neutrals dominate and accents punctuate.

---

## Approved text/background pairings

| Background | Approved text colors |
|:---|:---|
| **Snow** | Slate, Ocean, Orchid 60, Sunflower 70, Mint 60 |
| **Dove** | Slate, Ocean, Orchid 60, Sunflower 70, Mint 60 |
| **Slate** | Snow, Dove, Ocean 40, Orchid, Sunflower, Mint |

Note the asymmetry: on Slate, use **Ocean 40** (a lighter tint) — **never full-strength Ocean text on Slate.** On light backgrounds, the accents step to deeper tints (Orchid 60, Sunflower 70, Mint 60) for legibility.

---

## DO
- Use Snow, Dove, and Slate as primary background colors.
- Ensure proper color contrast ratios for accessibility.
- Keep accent colors limited to 1-2 per composition.
