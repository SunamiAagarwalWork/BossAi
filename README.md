# BossAi — Pharmaceutical & Life-Science AI Website (Flutter Web)

A dark, scroll-driven, animation-heavy company website for **BossAi** (Jaipur, India), built exclusively in **Flutter (Dart)**.

## Architecture & File Structure

```text
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart       # #05060F dark navy, #6C63FF accent, pure white glow palette
│   │   └── app_content.dart      # Company copy, Three Layers labels, placeholder outcomes
│   ├── scroll/
│   │   └── scroll_engine.dart    # Central scroll-progress controller (0.0..1.0 per section + inertia)
│   └── theme/
│       └── app_theme.dart        # Sora + Manrope typography & dark Material 3 theme
├── painters/
│   ├── ambient_glow_painter.dart # Radial indigo/violet glow pools + upward vertical white beams
│   ├── hero_field_painter.dart   # Hero white particle & constellation line field
│   ├── problem_nodes_painter.dart# Messy scattered nodes -> organized grid transition
│   └── three_layers_painter.dart # Hub curves, upward streaks, line/donut charts, waveform
├── sections/
│   ├── hero_section.dart         # Section 1: Hero + CTAs
│   ├── problem_section.dart      # Section 2: Slow, Expensive, Messy Data
│   ├── three_layers_section.dart # Section 3: Pinned 3-stage story (Foundation -> Knowledge -> Agents)
│   ├── services_section.dart     # Section 4: Glassmorphic service cards with hover glow
│   ├── why_bossai_section.dart   # Section 5: Outcomes with scroll-driven placeholder counters
│   ├── about_section.dart        # Section 6: Mr. Naresh Kumar, Jaipur, team size 2–10
│   └── contact_section.dart      # Section 7: Glass contact form + Jaipur details + footer
├── utils/
│   ├── math_utils.dart           # Smoothstep, remap, bandWeight, deterministic seeded PRNG
│   └── responsive.dart           # Breakpoints (<600 mobile, <1024 tablet, >=1024 desktop)
├── widgets/
│   ├── glass_card.dart           # BackdropFilter + ClipRRect glassmorphism container
│   ├── glow_button.dart          # Pill CTA buttons with hover bloom
│   ├── left_timeline_rail.dart   # Left-edge vertical line with traveling sparkle marker
│   ├── section_measurer.dart     # Dynamic layout size reporter for ScrollEngine
│   └── sticky_navbar.dart        # Transparent -> frosted glass sticky navigation bar
└── main.dart                     # App entry point & full-viewport layout coordinator
```

## Setup & Run

Prerequisites: **Flutter stable SDK (3.19+)** with Chrome installed for web debugging.

1. Fetch dependencies:
   ```bash
   flutter pub get
   ```
2. Generate platform web assets if needed (note: `web/index.html` and `web/manifest.json` are already provided; if your Flutter version requires `web/icons/`, run `flutter create --platforms=web .` or add PNG icons):
   ```bash
   flutter run -d chrome
   ```
3. Run tests and static analysis:
   ```bash
   flutter analyze
   flutter test
   ```
4. Build for production web:
   ```bash
   flutter build web --release
   ```

## How to Customize Content & Colors

- **Colors & Glow**: Edit `lib/core/constants/app_colors.dart` (`background`, `accent`, `pureWhite`, glass opacity tokens).
- **Company Copy, Founder, Placeholders & Services**: Edit `lib/core/constants/app_content.dart`. All outcome metrics are labeled `[Placeholder Target]` and can be swapped for verified figures anytime.
- **Typography**: Edit `lib/core/theme/app_theme.dart` (uses `google_fonts` with `Sora` headings and `Manrope` body text).
- **Scroll Speed & Inertia**: Tune the exponential smoothing factor in `lib/core/scroll/scroll_engine.dart` (`_onTick`) or adjust the Three Layers runway height in `ThreeLayersSection.runwayHeight`.

## Limitations & Alternatives

1. **Google Fonts offline caching**: `google_fonts` fetches `Sora` and `Manrope` over HTTPS on first load in Flutter Web unless bundled locally as `.ttf` assets under `assets/fonts/` and declared in `pubspec.yaml`.
2. **BackdropFilter performance on low-end GPUs**: Multiple stacked `BackdropFilter` blurs can impact frame times on older mobile browsers; mobile (`< 600px`) automatically disables or reduces blur sigma, and all heavy `CustomPainter`s are isolated in `RepaintBoundary` widgets.
3. **Contact form submission**: As a pure client-side Flutter app, the contact form validates inputs and displays a local confirmation toast/state. For production email delivery, wire `_handleSubmit` in `lib/sections/contact_section.dart` to a backend endpoint (e.g., Formspree, Cloud Functions, or an API route).
4. **Optional FragmentProgram shaders**: Custom `.frag` shaders were omitted in favor of `MaskFilter.blur` + `RadialGradient`/`LinearGradient` inside `CustomPainter` so the app runs reliably across both HTML/CanvasKit and SkWasm renderers without extra shader asset compilation setup.
