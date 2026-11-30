---
name: "AstraVeda"
description: "Editorial minimalist light-mode design system for AstraVeda, a multi-tradition AI astrology and wellness platform."
---

## Overview

AstraVeda pairs the quiet warmth of a luxury editorial wellness journal with the clarity of a modern spiritual companion. Designed exclusively in Light Mode, the interface rests on warm alabaster cream surfaces, crisp pure-white cards framed by hairline warm-gray borders, and generous breathing room.

- **Brand Personality:** Serene, perceptive, culturally fluent, and grounded.
- **Target Audience:** Mindful, design-conscious seekers exploring Hindu/Vedic, Western, Islamic/Lunar & Abjad, and Chinese/BaZi astrological traditions.
- **Design Style:** Editorial minimalism with subtle glassmorphism on floating navigation and badges, paired with soft diffused ambient shadows.

## Colors

The palette is anchored in warm alabaster cream (`#FAF8F5`) and deep charcoal (`#18181B`), accented by vibrant electric indigo (`#5B46E8`) for primary actions and active states, and warm terracotta coral (`#D97757`) for celestial and secondary accents.

- **Alabaster Cream (`#FAF8F5`):** Primary canvas background across all screens.
- **Pure White (`#FFFFFF`) & Warm Gray Border (`#EAE6DF`):** Elevated card surfaces with crisp 1px hairline borders.
- **Electric Indigo (`#5B46E8`):** Primary CTA buttons, active selection borders, and active tab indicators, paired with a soft lavender tint (`#F3EEFF`).
- **Terracotta Coral (`#D97757`):** Secondary celestial accents, planetary/lunar icons, and warm peach mesh highlights (`#FFEDE8`).

```yaml
colors:
  alabaster-cream: "#FAF8F5"
  pure-white: "#FFFFFF"
  warm-gray-border: "#EAE6DF"
  electric-indigo: "#5B46E8"
  terracotta-coral: "#D97757"
  deep-charcoal: "#18181B"
  primary: "#5B46E8"
  on-primary: "#FFFFFF"
  primary-tint: "#F3EEFF"
  primary-container: "#E4DFFF"
  on-primary-container: "#160066"
  secondary: "#D97757"
  on-secondary: "#18181B"
  secondary-tint: "#FFEDE8"
  secondary-text: "#99462A"
  surface: "#FAF8F5"
  on-surface: "#18181B"
  surface-card: "#FFFFFF"
  on-surface-card: "#18181B"
  surface-muted: "#F3F0EC"
  on-surface-muted: "#5F5E61"
  outline: "#EAE6DF"
  outline-strong: "#D4CFC7"
  camera-bg: "#0B0C10"
  camera-surface: "#16181D"
  camera-glass: "#1C1E24"
  camera-border: "#2E323B"
  camera-text: "#FAFAFA"
  camera-muted: "#A1A1AA"
  emerald-aligned: "#10B981"
  obsidian-charcoal: "#111210"
  dark-slate: "#1B1D1A"
  dark-slate-border: "#2A2D28"
  mint-sage: "#64B692"
  warm-copper: "#E58E58"
```

## Typography

AstraVeda pairs **Playfair Display** for editorial serif headings with **Raleway** for clean geometric sans-serif UI labels, body copy, and controls, and **Red Hat Mono** for tabular astronomical degrees, timestamps, and cycle metrics.

```yaml
typography:
  display-lg:
    fontFamily: "Playfair Display"
    fontSize: 36px
    fontWeight: 600
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Playfair Display"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Playfair Display"
    fontSize: 26px
    fontWeight: 600
    lineHeight: 32px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Playfair Display"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Raleway"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Raleway"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Raleway"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Raleway"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Raleway"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Raleway"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.3px
  label-sm:
    fontFamily: "Raleway"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.4px
  mono-sm:
    fontFamily: "Red Hat Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
```

## Layout & Spacing

Mobile-first single-column layout (`390px` frame) with generous `20px` horizontal page margins and an `8px` base rhythm (`4px` half-step for micro-gaps). Cards sit on `12px`–`16px` grid gutters, while major sections breathe with `24px`–`32px` vertical separation.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 20px
```

## Elevation & Depth

Hierarchy relies on tonal contrast (`#FAF8F5` canvas against `#FFFFFF` cards) reinforced by 1px hairline borders (`#EAE6DF`). Floating elements—such as the bottom navigation dock, active tradition switcher pill, and AI Guide status badge—use subtle frosted glassmorphism (`bg-surface-card/85 backdrop-blur-md`) paired with soft, warm-tinted ambient shadows (`0 8px 24px -4px rgba(24, 24, 27, 0.06)`). Never pair hairline borders with heavy dark drop shadows.

## Shapes

Generous, organic curvature softens every touchpoint: full pill radii (`9999px`) for primary CTAs, tradition switcher badges, segmented toggles, and quick-prompt chips; `20px`–`24px` (`xl`) for hero and feature cards; and `16px` (`lg`) for form inputs and grid tiles.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 16px
  lg: 20px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are unhurried and tactile, matching a calm wellness cadence. Interactive taps and toggle switches respond within `150ms`, while card selections and tab transitions ease smoothly over `220ms`. Animate only `transform`, `opacity`, and color properties.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of Voice:** Warm, poetic yet grounded, and culturally respectful. Avoids generic horoscopes or tech buzzwords.
- **Capitalisation:** Title Case for screen headings, card titles, and primary CTA buttons; Sentence case for subtitles, form helper text, and AI responses.
- **Terminology:** Use "Tradition" (not "System" or "Religion" in UI copy), "Cosmic Map" for charts, and "AI Guide" for the conversational assistant.
- **Numbers & Dates:** Use `tabular-nums` (`Red Hat Mono` or `tabular-nums` utility) for birth times, planetary degrees, and lunar percentages.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Toggle** → `@components/toggle.html` — `toggle-standard`, `toggle-label`, `toggle-description`
