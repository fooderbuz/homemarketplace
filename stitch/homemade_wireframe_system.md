---
name: "Homemade — Wireframe System"
description: "A crisp, structural mobile wireframe design system for Homemade, a local homemade food and crafts marketplace."
---

## Overview

Homemade is a local marketplace mobile app connecting neighborhood makers of homemade food, baked goods, and handmade crafts with nearby buyers. Because this phase focuses on static wireframes, the visual language is intentionally restrained, structural, and scannable: high-contrast slate ink on clean paper surfaces, crisp hairline borders instead of heavy shadows, and monospace metadata for prices, distances, and wireframe annotations. Sample product photography is framed cleanly inside standard containers so vendors can later swap in uploaded photos.

## Colors

The wireframe palette pairs an elegant forest green (`primary`) for buttons and active states with crisp white and cool off-white paper surfaces. Color is reserved for primary actions, active navigation states, and status badges rather than decorative flair.

- **Primary & Surface:** Deep forest green (`#003629`, hover `#1B4D3E`) on warm mustard yellow surfaces (`#F5BF22`) and pure white cards (`#FFFFFF`).
- **Containers & Outlines:** Soft neutral tiers (`#F5F3F5`, `#EFEDEF`) paired with `1px` structural borders (`#C5C6CD`) to define wireframe regions clearly.
- **Status:** Semantic error (`#BA1A1A`) and subtle warm tertiary (`#38270A`) reserved strictly for alerts, ratings, and stock/delivery states.

```yaml
colors:
  light:
    primary: "#003629"
    on-primary: "#FFFFFF"
    primary-container: "#1B4D3E"
    on-primary-container: "#FFFFFF"
    secondary: "#50625B"
    on-secondary: "#FFFFFF"
    secondary-container: "#D0E4DA"
    on-secondary-container: "#003629"
    tertiary: "#38270A"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFEEDA"
    on-tertiary-container: "#38270A"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F5BF22"
    on-background: "#1B1B1D"
    surface: "#F5BF22"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F5F3F5"
    surface-container: "#EFEDEF"
    surface-container-high: "#EAE7E9"
    surface-container-highest: "#E4E2E4"
    on-surface: "#1B1B1D"
    surface-variant: "#E1E2E9"
    on-surface-variant: "#44474C"
    outline: "#75777D"
    outline-variant: "#C5C6CD"
  dark:
    primary: "#B9C7E0"
    on-primary: "#233144"
    primary-container: "#334155"
    on-primary-container: "#FFFFFF"
    secondary: "#C2C6D1"
    on-secondary: "#2C3139"
    secondary-container: "#424750"
    on-secondary-container: "#E4E2E4"
    tertiary: "#DFC299"
    on-tertiary: "#3F2D10"
    tertiary-container: "#503D1E"
    on-tertiary-container: "#FFEEDA"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#131315"
    on-background: "#E4E2E4"
    surface: "#131315"
    surface-container-lowest: "#0E0E10"
    surface-container-low: "#1B1B1D"
    surface-container: "#1F1F21"
    surface-container-high: "#2A2A2B"
    surface-container-highest: "#343536"
    on-surface: "#E4E2E4"
    surface-variant: "#44474C"
    on-surface-variant: "#C5C6CD"
    outline: "#8E9197"
    outline-variant: "#44474C"
```

## Typography

**Afacad Flux** gives section headings and product titles crisp geometric clarity. **Instrument Sans** handles body copy, descriptions, and form labels with high legibility at small mobile sizes. **Source Code Pro** is used for prices, distances, quantities, and wireframe metadata.

```yaml
typography:
  display-lg:
    fontFamily: "Afacad Flux"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Afacad Flux"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Afacad Flux"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Afacad Flux"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Instrument Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Instrument Sans"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Instrument Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Source Code Pro"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile screens use a `390px` fluid single-column layout with `16px` horizontal page margins and a strict `4px`/`8px` spacing rhythm. Product grids use 2 columns with `12px` gutters (`gutter-sm` + `gutter-xs`). Bottom navigation bars are fixed at the bottom with matching bottom padding on `<main>` so content never hides behind the bar.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  page-margin: 16px
```

## Elevation & Depth

Wireframes rely on **low-contrast structural outlines** (`1px solid outline-variant`) and subtle tonal surface stepping (`surface` → `surface-container-lowest` for cards → `surface-container-low` for inputs and chips) rather than drop shadows. Only sticky bottom bars or floating CTAs use a subtle top border (`border-t border-light-outline-variant`).

## Shapes

Corners are crisp and functional: `8px` (`DEFAULT`) for cards and inputs, `4px` (`sm`) for small wireframe badges and thumbnails, and `9999px` (`full`) for filter pills and step indicators.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are immediate and understated (`100ms` state changes on taps and filter chips). Static wireframes avoid decorative animations.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone:** Clear, neighborly, and concise. Use real local neighborhood names (e.g., "Austin, TX — Zilker & South Congress"), realistic maker names, and authentic homemade item titles.
- **Capitalisation:** Sentence case for headings, buttons, and labels; uppercase only for tiny `label-sm` category tags if needed.
- **Action Labels:** Specific verb-first CTAs (`Add to Cart — $14.00`, `Set Area`, `Apply Filters`).
- **Numbers:** Use `tabular-nums` with `mono-md` for prices (`$12.50`), distances (`0.8 mi`), and ratings (`4.9`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Searchbar** → `@components/searchbar.html` — `searchbar-standard`, `searchbar-with-suggestions`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`

## Do's and Don'ts

- **Do** keep every screen unmistakably wireframe-clean: light paper background, crisp `1px` borders, clear section structure, and zero decorative gradients.
- **Do** include realistic sample product images inside clean framed containers (`aspect-square` or `aspect-[4/3]`).
- **Don't** invent arbitrary hex colors, generic Tailwind color names, or drop-shadow-heavy cards.
- **Don't** crowd cards with more than 3–4 data points (image, title, maker/distance, price).
