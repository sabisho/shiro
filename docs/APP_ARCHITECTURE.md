# Universal App Architecture Guide

> **Purpose:** This document is a language-, OS-, and framework-agnostic blueprint for building **highly maintainable, consistent, and easily iterable applications**. It defines the **entire application stack** (Core, Platform/Host, State Bridge, UI Design Library, and App Frontend) with strict boundaries and single-source UI consistency.
>
> **For Coding Agents:** Treat this file as the authoritative engineering contract. Follow Section 0 first, then execute **Playbook A** (new app) or **Playbook B** (refactoring an existing app) strictly one phase at a time.

---

## 0. Agent Execution & Git Workflow Rules (Mandatory)

1. **Placement Map, Not a Feature Checklist (Omit Unused Modules):** Only create modules, layers, or subsystems that the application actually needs. If an app has no networking, omit networking. If it has no OS-specific services, omit `app-host`. If it is a simple single-process app, omit a heavy IPC bridge in `app-link`. **Never create empty placeholder folders, unused stubs, or unrequested features.**
2. **Packages or Folders (Language-Agnostic):** "Modules" below map to workspace packages/crates (e.g., Cargo crates, npm/monorepo packages, Swift/Dart packages) where supported, **or** to strict top-level directories (`src/core`, `src/host`, `src/ui`, `src/app`) enforced by linter/import rules in single-package projects.
3. **Dedicated Branch & Green Baseline (Existing Apps Only):** Before making any edits in Playbook B:
   * Verify the Git working tree is clean (if dirty, stop and ask the user).
   * Run the existing build and test suite to establish a working baseline.
   * Create and switch to a dedicated branch named `refactor/app-architecture`. Never refactor directly on `main` or `master`.
4. **One Phase at a Time (Hard Pause Gate):** Execute **only one phase** per turn. When a phase is complete, summarize what changed, report build/test results, and **stop and wait for explicit user approval** before starting the next phase.
5. **Commit After Each Phase:** Once a phase builds cleanly and passes its checks, create a focused Git commit for that phase before pausing.
6. **Preserve Existing Docs:** If `AGENTS.md` or `DESIGN.md` already exists in the repo, merge/append the rules from this guide rather than blindly overwriting project-specific instructions.

---

## 1. Whole-App Architecture (The 5 System Modules)

Every application is organized into up to **five modules** with a strict **one-way dependency graph** (omitting any optional module the app does not need). Never mix business logic, OS/network I/O, and UI rendering in the same files.

### Dependency Graph (Strictly Acyclic)

```text
           ┌──────────┐
           │ app-core │  (Pure domain logic, models, traits/interfaces, domain errors)
           └────▲─────┘
                │ implements core traits
     ┌──────────┼──────────┐
     │                     │
┌────┴─────┐         ┌─────┴────┐        ┌────────┐
│ app-host │         │ app-link │        │ app-ui │  (Zero domain knowledge)
│(optional)│         │(optional)│        └────▲───┘
└────▲─────┘         └─────▲────┘             │
     │                     │                  │
     └──────────┬──────────┴──────────────────┘
                │
           ┌────┴────┐
           │   app   │  (Thin screens, domain components, UI-local state)
           └─────────┘
```

### Canonical Directory Layout

```text
workspace/
├── ../AGENTS.md                 # Hard operational rules for coding agents (repo root)
├── docs/
│   ├── APP_ARCHITECTURE.md      # This architectural contract
│   ├── DESIGN.md                # Visual identity, aesthetic rules, motion, breakpoints
│   └── COMPONENT_CATALOG.md     # Inventory of all approved UI widgets & layout shells
├── packages/ (or crates/, src/)
│   ├── app-core/                # 1. Pure Domain Engine (Zero UI, Zero OS/Network)
│   ├── app-host/                # 2. Platform & I/O Services (FS, Network, DB, OS) [Optional]
│   ├── app-link/                # 3. State / Command Bridge (Core + Host <-> App) [Optional]
│   ├── app-ui/                  # 4. UI Design Library (Zero Domain Knowledge)
│   │   ├── tokens/              #    Tier 1 (Primitive) & Tier 3 (Component) tokens
│   │   ├── theme/               #    Tier 2 (Semantic) theme & native theme binding
│   │   ├── widgets/             #    Layer 3: Atomic controls (closed enum APIs)
│   │   ├── shells/              #    Layer 4: Slot-owned layout frames
│   │   ├── icons/               #    Centralized icon registry
│   │   ├── gallery/             #    Standalone visual kitchen-sink / explorer
│   │   └── tests/               #    Token, contrast, and visual/layout tests
│   └── app/                     # 5. Application Frontend (Zero Raw Styling)
│       ├── components/          #    Layer 5: Domain-specific UI components
│       ├── pages/               #    Layer 6: Thin declarative screens inside shells
│       ├── state/               #    UI-local state (routing, active modals, form drafts)
│       └── tests/               #    Multi-breakpoint layout & integration tests
└── scripts/
    └── check_consistency.*      # Platform-appropriate static lint / CI check
```

### Module Responsibilities & Data/Error Flow

| Module | Owns | Must NEVER Import |
| :--- | :--- | :--- |
| **1. `app-core` (Domain Engine)** | Pure business logic, domain models, validation, state machines, typed domain errors, and abstract I/O interfaces/traits. 100% unit-testable without a GUI or network. | UI framework, `app-ui`, `app-host`, `app` |
| **2. `app-host` (Platform / I/O)** *(Optional)* | File system, database, HTTP/network, OS keychain, notifications, audio, hardware/OS bridges. Implements interfaces defined in `app-core` and maps raw OS/IO failures to `app-core` error types. | UI framework, `app-ui`, `app` |
| **3. `app-link` (Bridge / Store)** *(Optional)* | Async orchestration, command dispatch, and reactive read-only state snapshots connecting `app-core` + `app-host` to `app`. Omit if `app` calls `app-core` directly in-process. | Raw UI rendering primitives |
| **4. `app-ui` (UI Design Library)** | Design tokens, themes, atomic controls, layout shells, icons, and animations. The **only** module allowed to call raw UI framework styling/layout APIs. | `app-core`, `app-host`, domain models |
| **5. `app` (App Frontend)** | Assembles screens and domain components using `app-ui`, translates typed domain errors into user-facing UI (toasts/dialogs), and binds events to `app-link` / `app-core`. | `app-ui` private tokens, raw framework styling APIs, direct OS/network I/O |

---

## 2. Core UI Principle: 100% Native Behavior + 100% Custom Visual Identity

Being **100% framework-native** does **not** mean the app must look like a generic default OS template. Every UI control has two distinct halves:

1. **Engine & Behavior (100% Native to the Framework):** Rendering pipeline, pointer/touch/keyboard input, focus management, roving tabindex, text editing/caret/selection, accessibility roles (WAI-ARIA / OS accessibility tree), navigation stack/gestures, safe areas, and native visual effects (e.g., GPU blur/materials, spring physics).
2. **Visual Skin (100% Your Brand Identity):** Colors, shapes, borders, shadows, typography, translucency, spacing, and iconography—driven exclusively by central design tokens.

### The Native-First Escalation Ladder (Inside `app-ui` Only)

Never rebuild what the framework already solves. When building any control in `app-ui`, start at Step 1 and only move down when the visual design requires it:

1. **Configure Official Styled Components & Slots:** If the framework provides a styled widget or shell (e.g., navigation bar, sidebar, button, dialog, text input) whose structure matches the design, wrap it in `app-ui` and configure it globally via the framework's native theme/metrics APIs.
2. **Skin Official Headless / Behavior Primitives:** If the visual identity is distinct from the framework's default look (e.g., custom-shaped buttons, custom search bars, floating glass-slab sidebars), wire the control through the framework's **native headless/behavior primitives**, **native text input engine**, **native navigation slots**, and **semantic accessibility roles**, then apply the custom visual skin using Tier 2–3 tokens.
3. **Use Low-Level Framework Primitives Only in an Isolated Module:** For genuinely bespoke rendering (e.g., a zoom/pan media viewport, canvas editor, or custom chart), build it once inside `app-ui` or a single explicitly allowlisted Layer 5 canvas module—never inline inside a screen. Bind all colors, borders, radii, and motion to Tier 2 semantic tokens.
4. **Centralize Missing Icons:** Prefer the framework's native icon API. For any custom or missing icon, register it in `app-ui/icons/` and tint/size it via semantic tokens. Never scatter raw inline SVGs or path data across app screens.

---

## 3. The 6-Layer UI Hierarchy

Inside `app-ui` and `app`, UI code is organized into **6 strict downward-only layers**.

| Layer | Module | Visibility to `app` | Responsibility | Forbidden Here |
| :--- | :--- | :--- | :--- | :--- |
| **1. Primitive Tokens** | `app-ui` | Private / Internal | Raw context-free scales (color ramps, spacing steps, radii, borders, font sizes, timings, breakpoints) | Semantic role names (`accent`, `bg_card`) |
| **2. Semantic Tokens & Themes** | `app-ui` | Public | Maps Tier 1 primitives to UI intent (`bg.surface`, `fg.muted`, `space.section_gap`, `text.body`) and configures the framework's native theme | Raw hex/RGBA or magic pixels in callers |
| **3. Component Tokens & Atomic Widgets** | `app-ui` | Metrics Private, Widgets Public | Closed-API controls (`Button`, `IconButton`, `Input`, `SearchBar`, `Toggle`, `Slider`, `Select`, `Badge`, `Toast`, `Menu`) wired to native behavior + locked geometry | Raw `.width(px)` / `.color(hex)` override props; reimplementing native input/focus logic |
| **4. Layout Shells** | `app-ui` | Public | Slot-owned structural frames (`AppShell`, `Sidebar`, `PageShell`, `Toolbar`, `DialogShell`, `MediaGrid`, `SettingsGroup`) plugged into native navigation/layout slots | Domain data models (`User`, `Order`, `Item`) |
| **5. Domain Components** | `app` | Internal to `app` | App-specific UI assembled from Layers 2–4 (`ItemCard`, `DetailRow`, `MediaHud`, or an allowlisted custom canvas) | Hand-rolled buttons, raw colors, arbitrary margins |
| **6. Screens / Pages** | `app` | App Entrypoints | Thin declarative wiring: connect `app-link` / `app-core` state and commands into Layout Shells + Domain Components | Direct framework styling, raw colors, pixel literals, business logic |

---

## 4. The 3-Tier Token System

**Single Source of Truth Rule:** Define tokens in **one** place only—either directly in `app-ui/tokens/` in the target language, **or** in a portable `docs/tokens.json` file that auto-generates `app-ui/tokens/`. Never maintain two hand-edited copies.

### Tier 1: Primitive Tokens (Private to `app-ui`)

Raw, context-free scales. App screens and domain components must **never** import these directly.

* **Color Ramps:** Neutral grayscale (`0`–`1000`), brand/accent ramps, status ramps (success, warning, danger, info), pure black/white.
* **Spacing Scale:** Fixed geometric steps (`0, 2, 4, 8, 12, 16, 24, 32, 48, 64`).
* **Radius Scale:** Fixed steps (`None, Sm, Md, Lg, Xl, Pill`) plus a mandatory **concentric radius helper** for nested containers:

  $$
  \text{inner\_radius} = \max(0,\ \text{outer\_radius} - \text{inset\_padding})
  $$
* **Border Widths:** `None (0)`, `Hairline (1)`, `Medium (2)`, `Thick (3)`.
* **Typography Primitives:** Font families, numeric size steps, weights, line heights, letter spacing.
* **Elevation & Z-Order:** Shadow tiers (`Flat, Low, Medium, High`), blur/material intensities, and fixed stacking layers (`Base, Sticky, Hud, Overlay, Popover, Modal, Toast`).
* **Motion:** Duration steps (`Instant, Fast, Normal, Slow`), easing curves, and spring physics parameters.
* **Breakpoints:** Named viewport thresholds (`Compact, Medium, Expanded, Wide`).

### Tier 2: Semantic Tokens & Themes (Public)

Maps Tier 1 primitives to **purpose**. Switching themes (Light, Dark, High-Contrast, Custom Skins) only swaps this mapping—zero widget or page code changes.

* **Surfaces:** `bg.canvas`, `bg.surface`, `bg.surface.raised`, `bg.surface.sunken`, `bg.chrome` (nav/header/sidebar), `bg.overlay`, `bg.scrim` (backdrop dimming).
* **Foregrounds:** `fg.primary`, `fg.secondary`, `fg.muted`, `fg.disabled`, `fg.on_accent`, `fg.on_scrim`.
* **Interactive States:** `accent.default`, `accent.hover`, `accent.active`, `accent.subtle`, `selection.bg`, `hover.tint`, `pressed.tint`, `focus.ring`.
* **Borders:** `border.subtle`, `border.default`, `border.strong`, `border.focus`.
* **Status:** `status.{success, warning, danger, info}.{fg, bg, border}`.
* **Semantic Layout Roles (the only layout tokens `app` may reference):**
  * *Spacing:* `space.inline`, `space.control`, `space.card_pad`, `space.grid_gap`, `space.section_gap`, `space.page_pad`.
  * *Radii:* `radius.control`, `radius.card`, `radius.panel`, `radius.dialog`, `radius.pill`.
  * *Text:* `text.display`, `text.page_title`, `text.section_title`, `text.card_title`, `text.body`, `text.body_strong`, `text.caption`, `text.mono`.

### Tier 3: Component Tokens (Private to `app-ui`)

Centralizes exact geometry for shared controls and shells so identical UI patterns stay visually locked across every screen.

* **Buttons (by semantic size, never raw pixels):**
  * `button.compact` (height, pad_x, icon_size, radius) — dense inline/filter actions
  * `button.regular` (height, pad_x, icon_size, radius) — forms, dialogs, standard actions
  * `button.chrome` (size, icon_size, radius) — header back button + neighboring toolbar/HUD icons
* **Inputs & Search:** `input.height`, `input.pad_x`, `search.min_width`, `search.max_width`.
* **Navigation & Chrome:** `nav.rail_width`, `nav.sidebar_width`, `header.height`, `toolbar.height`, `bottom_bar.height`.
* **Lists, Grids & Forms:** `row.compact_height`, `row.regular_height`, `grid.card_min_width`, `form.label_width`.
* **Overlays:** `dialog.min_width`, `dialog.max_width`, `popover.max_height`, `toast.width`, `scrollbar.width`.

---

## 5. The 6 Structural Laws

1. **Native Behavior, Custom Skin:** Always wire interactions, text editing, navigation, focus, and accessibility through the framework's native APIs and slots. Apply custom visual identity strictly inside `app-ui` via tokens.
2. **Closed Widget APIs (Intent Over Overrides):** Public widgets accept semantic enums (`variant`, `size`, `tone`, `density`), never raw pixel sizes or raw colors. If a screen genuinely needs a new style, add a semantic variant in Layer 3—never add a raw style escape hatch.
3. **Slot-Owned Sizing:** Layout shells dictate the size and spacing of everything placed in their slots. A page passes declarative actions into `PageShell.header_actions`; `PageShell` renders the back button and all neighboring toolbar buttons using `button.chrome`. Neighboring controls can never mismatch.
4. **Strict Module Isolation:** Business logic lives in `app-core`, OS/network I/O lives in `app-host` (when needed), and raw UI styling lives in `app-ui`. Layer 6 screens never import Tier 1 tokens, raw styling APIs, or direct I/O.
5. **Canonical State & Motion Completeness:** Every interactive widget in Layer 3 defines all applicable states (`Default`, `Hover`, `Focus`, `Pressed`, `Selected`, `Disabled`, `Loading`) using native state handling, Tier 1 motion tokens, and Tier 2 semantic colors.
6. **Single-Source Propagation:** Every change lives in exactly one place:
   * *Business rule, domain model, or error type* → `app-core`
   * *Network, storage, or OS integration* → `app-host`
   * *Header/toolbar button size* → Tier 3 (`button.chrome`)
   * *Colors, contrast, or active highlight* → Tier 2 (`theme`)
   * *Grid gaps or card padding* → Tier 1–2 (`space.*`)
   * *Corner roundness* → Tier 1 (`radius.*` + concentric helper)
   * *Page margins, sidebar, or header alignment* → Layer 4 (`AppShell` / `PageShell`)

---

## 6. Playbook A: Building a New App from Scratch

> **Gate Rule:** Execute **one phase at a time**, commit after each passing phase, and **stop for user approval** before starting the next phase.

### Phase 1: Contract & Minimal Module Plan

1. Read `docs/PRODUCT.md` (or the user's app description) and list **only** the system modules this app actually needs—explicitly noting which optional modules (e.g., `app-host`, `app-link`, networking) are omitted.
2. Create or update `docs/DESIGN.md`, `docs/COMPONENT_CATALOG.md`, and `../AGENTS.md` (plus `docs/tokens.json` if using JSON-driven codegen).
3. Commit (`docs(arch): phase 1 architecture contract and design spec`) and **pause for approval**.

### Phase 2: Workspace Scaffold & `app-ui` + Gallery

1. Scaffold only the approved modules with enforced dependency boundaries.
2. Implement Tier 1–3 tokens, Layer 3 native-backed widgets, Layer 4 layout shells, and the standalone `gallery` entrypoint.
3. Verify the gallery builds and renders every widget, state, shell, and theme. Commit (`feat(ui): phase 2 ui library and component gallery`) and **pause for approval**.

### Phase 3: `app-core` (and `app-host` / `app-link` if needed)

1. Implement core domain models, pure logic, typed errors, and unit tests in `app-core` (plus any required platform services in `app-host` and bridge in `app-link`).
2. Verify all core unit tests pass. Commit (`feat(core): phase 3 domain engine and tests`) and **pause for approval**.

### Phase 4: Domain Components & Thin Screens

1. Build Layer 5 domain components in `app/components/` strictly from Layers 2–4.
2. Assemble Layer 6 thin screens in `app/pages/` inside approved Layout Shells, wired to `app-core` / `app-link`.
3. Verify the app builds and runs. Commit (`feat(app): phase 4 domain components and screens`) and **pause for approval**.

### Phase 5: Automated Consistency Gates

1. Enable the module/visibility firewall, a platform-appropriate static style lint (`scripts/check_consistency.*` or native linter), WCAG token contrast tests, and multi-breakpoint visual/layout checks.
2. Verify all gates pass. Commit (`chore(ci): phase 5 automated consistency gates`) and present final summary.

---

## 7. Playbook B: Refactoring an Existing Functional App

> **Gate Rule:** Execute **one phase at a time**, keep the app compiling and working after every phase, commit after each passing phase, and **stop for user approval** before starting the next phase.

### Phase 1: Branch, Baseline & Audit (Zero Source-Code Edits)

1. Confirm the Git working tree is clean, run existing build/tests to verify a green baseline, and create/switch to branch `refactor/app-architecture`.
2. Map existing files to the 5-module architecture and explicitly list which optional modules will be **omitted** because this app does not use them.
3. Scan all UI files and list hardcoded colors, spacing values, corner radii, font sizes, button sizes, and repeated layouts. Collapse near-duplicates (e.g., `11px`, `12px`, `13px` → `space.md = 12`).
4. Map every existing control to the framework's native APIs (styled kit, headless primitives, native text input, native navigation slots).
5. Write/update `docs/COMPONENT_CATALOG.md`, `../AGENTS.md`, and a concise migration plan. Commit (`docs(arch): phase 1 audit and migration plan`) and **pause for approval**.

### Phase 2: Separate `app-core` (and `app-host` / `app-link` if needed)

1. Extract pure business logic, domain models, and typed errors into `app-core` (and OS/network I/O into `app-host` only if present), keeping all existing screens compiling and functional.
2. Add or migrate unit tests for `app-core` and verify the full app builds and passes all tests.
3. Commit (`refactor(core): phase 2 separate domain core and host services`) and **pause for approval**.

### Phase 3: Build `app-ui` (Tokens, Native-Backed Widgets, Shells & Gallery)

1. Create the isolated `app-ui` module with strict export boundaries.
2. Implement Tier 1 (Primitive), Tier 2 (Semantic Theme), and Tier 3 (Component) tokens based on Phase 1, keeping Tier 1 and Tier 3 private.
3. Implement Layer 3 widgets wired to the framework's native behavior/headless APIs with closed enum props and the app's visual skin, plus Layer 4 Layout Shells (`AppShell`, `Sidebar`, `PageShell`, `DialogShell`, etc.) with slot-owned sizing.
4. Build the standalone `gallery` entrypoint showing every widget, state, and shell across all themes.
5. Verify `gallery` and existing app tests pass. Commit (`refactor(ui): phase 3 ui library, layout shells, and gallery`) and **pause for approval**.

### Phase 4: Migrate Screens One by One

Refactor screens incrementally so functionality never regresses:

1. Wrap each screen in its Layer 4 Layout Shell.
2. Extract repeated domain blocks into Layer 5 (`app/components/`), built strictly from Layers 2–4.
3. Replace ad-hoc buttons, inputs, sidebars, icons, and modals with Layer 3–4 wrappers, and delete all local hex/RGBA colors, hardcoded pixel sizes, inline SVGs, and custom hover styles from the screen.
4. Verify the app builds and passes all tests. Commit (`refactor(app): phase 4 migrate screens to layout shells`) and **pause for approval**.

### Phase 5: Lock Consistency with Automated Gates

1. Enforce the dependency/visibility firewall so `app-core` has zero UI imports and Layer 6 screens cannot import Tier 1 primitives or raw styling APIs.
2. Add a platform-appropriate static lint (`scripts/check_consistency.*` or native linter) to fail CI if `app/pages/` contains raw color literals (`#hex`, `rgb(`, `rgba(`, `hsl(`), inline SVGs, or forbidden raw styling primitives outside allowlisted canvas modules.
3. Add WCAG AA contrast unit tests for all theme presets and multi-breakpoint layout/visual checks (`Compact`, `Medium`, `Expanded`).
4. Verify all gates pass. Commit (`chore(ci): phase 5 automated consistency gates`) and present final summary.

---

## 8. Mandatory Rules for Coding Agents

Merge these rules into the project's `AGENTS.md`:

1. **Omit Unused Modules:** Only create modules the app actually uses. Never add empty stub folders, unused networking/IPC layers, or unrequested features.
2. **Branch, Pause & Commit:** On existing apps, work on `refactor/app-architecture`. Execute one phase at a time, commit after each passing phase, and wait for user approval before starting the next phase.
3. **Respect the Module Boundaries:** Put business logic in `app-core`, OS/network I/O in `app-host` (when needed), state wiring in `app-link` (when needed), reusable UI/styling in `app-ui`, and thin screen assembly in `app`.
4. **Native Behavior, Custom Skin:** Always wire widgets, text inputs, navigation, focus, and accessibility through the framework's native APIs/headless primitives. Apply custom visual design strictly via `app-ui` tokens—never reimplement native interaction mechanics from scratch.
5. **Never patch visual issues locally in a screen/page file.** Edit the corresponding token, widget, or shell in `app-ui` so the change propagates everywhere.
6. **Never add raw style escape hatches to shared widgets.** Use semantic enums (`ButtonSize`, `ButtonVariant`, `SpaceRole`). If a needed variant does not exist, add it to `app-ui`, register it in `COMPONENT_CATALOG.md`, and showcase it in `gallery` first.
7. **Every new screen must use an approved Layout Shell.** Do not hand-roll sidebars, page headers, outer padding, or modal frames.
8. **Zero raw styling in Layer 6 (`app/pages/`).** No raw hex/RGBA colors, no magic pixel numbers, no inline SVGs, and no direct framework styling calls.
9. **Run all consistency gates before finishing any task:** core unit tests, static style lint, token/contrast tests, and multi-breakpoint visual/layout verification.