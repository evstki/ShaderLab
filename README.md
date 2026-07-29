# iOS 26 Shader Examples

iOS 26 Shader Examples is a SwiftUI app for exploring interactive Metal
experiments. Each shader has its own full-screen canvas, native back navigation,
and a system settings sheet for live parameter and palette changes.

## Shaders

- Wave Blur
- Dither Field
- Reaction Garden
- Glass Orbit
- Signal Ribbons
- Cellular Tides
- Julia Bloom
- Particle Flow
- Chromatic Halftone
- Chladni Plate
- Magnetic Flux
- Chrome Matter
- Kaleidoscope
- Moiré Lens
- Event Horizon
- Quasicrystal
- Supershape
- Oil Slick
- Neon Fold
- Border Beam

The collection spans stitchable SwiftUI shaders, procedural fields,
reaction-diffusion, particle simulation, fractals, cellular patterns, and
multi-screen halftoning, optical interference, mathematical visualization,
and a package-backed animated beam that follows the device screen edge.

## Implementation

- SwiftUI `NavigationStack`, toolbar, sheet, `Form`, `Picker`, `ColorPicker`,
  and `Slider`
- Metal stitchable shaders and dedicated renderers where stateful simulation
  is required
- Touch interaction where it fits, plus live controls for every experiment
- Reduce Motion support for timeline-driven shaders
- Color dithering on SwiftUI shader output to reduce visible gradient banding
- `BorderBeamKit` 1.4.0 SwiftUI and Metal core, sourced from
  [border-beam](https://github.com/Jakubantalik/border-beam), paired with a
  native `Canvas` glow field for dense device-edge color

## Requirements

- Xcode 26
- iOS 26

Open `iOS-26-by-Examples.xcodeproj` and run the
`iOS-26-by-Examples` scheme on a simulator or device.
