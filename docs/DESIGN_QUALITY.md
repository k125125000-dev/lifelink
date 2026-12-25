# Design quality layer

The app-wide polish pass lives in `mobile/lib/design_system/quality/` and is wired from
`app_theme.dart` and `app.dart`, so screens inherit it without being edited one by one.

## What it adds

| File | Adds |
| --- | --- |
| `canvas_kit.dart` | Catmull-Rom splines, teardrop path, brush presets, cached procedural film grain |
| `depth.dart` | Layered elevation presets, rim-light border, `LLAtmosphere` (top glow + vignette + grain over the whole app) |
| `motion_widgets.dart` | `LLPressable` (press squeeze + haptics), `LLAppear`/`LLStagger` (entrance), `LLShimmer`, `LLPulse` |
| `page_transitions.dart` | One fade-through transition shared by every platform |

## Rules

- **No raw values.** Colours, durations and radii come from `design_tokens.dart` /
  `motion_tokens.dart`; `tool/design_lint.dart` fails the build otherwise.
- **Reduced motion is a first-class state.** Every looping widget checks
  `LLMotionPreferences.shouldDisableAnimations(context)` and renders a still frame.
- **No timers in entrances.** `LLAppear` expresses its delay as an `Interval` inside one
  controller, so widget tests never end with a pending timer.
- **Cached, not per-frame.** Grain is a `ui.Picture` built once per size and colour;
  painters return `shouldRepaint => false` unless their inputs change.
- **Depth is two shadows.** One soft ambient plus one tight contact shadow; a single large
  blur reads as a sticker.

## Where it shows up

- Theme: gradient-free Material defaults replaced by tuned dialogs, sheets, snack bars,
  chips, dividers, progress, tooltips and text selection.
- `LLButton` (filled variants): diagonal gradient, red key-light glow, rim light, press
  squeeze and haptics, while keeping the 48dp target and button semantics.
- `LLCard`, `LLGlassCard`: gradient surface, layered shadow, rim light, true backdrop blur.
- `LLSkeleton`: shimmering placeholder instead of a flat block.
- `LLEmptyState`: painted halo behind the glyph.
- `LLBottomNav`: backdrop-blurred glass, animated selection pill, slow centre-action beat.
- `LLDialog`, `LLBottomSheet`, `LLToast`: rounded glass surfaces with an icon badge.
- Splash: grain, top glow, lit wave crest and a heartbeat that draws itself once.
- Hero art: cast shadow under the drop, specular sheen, gradient countdown arc with a lit
  tip, and route lines with a white casing on the map card.

## Known limits

- Motion is verified by code review and by the reduced-motion goldens only; nothing here is
  measured on a physical device yet.
- The grain picture cache is keyed by size, so a screen that changes size constantly
  (rotation, foldables) builds a new picture per size. The cache is small and deliberate.

## Preview

`docs/visual/quality_pass.jpg` shows the splash, inbox, profile and donor-ask screens as
rendered by the golden suite.
