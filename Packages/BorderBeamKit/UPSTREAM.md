# Upstream source

This package began as the Swift package subtree from:

- Repository: https://github.com/Jakubantalik/border-beam.git
- Tag: `1.4.0`
- Commit: `36d4d491d1603a8ccb2eed454ba32435f7dc2749`
- Path: `ports/ios/BorderBeamKit`

The upstream repository does not place a `Package.swift` at its root, so the
standard remote SwiftPM declaration cannot resolve it directly. The tagged
Swift package subtree is kept here to make normal Xcode clones reproducible.
The upstream MIT license is included in `LICENSE`.

## Local renderer changes

The rotate-family renderer now adapts large surfaces while preserving the
upstream rendering for its original 348 × 122 card:

- Fixed-pixel color blobs scale with the rendered perimeter.
- Large surfaces use two beam heads in the existing Metal passes.
- The nine source blobs become 18 rounded-perimeter spans.
- Beam travel and blob falloff use rounded-rectangle arc length.
- Perimeter blobs animate their hue independently over an eight-second cycle.
- The line family has an opt-in rounded-perimeter layout. Its default remains
  the upstream bottom-only line, while the adapted layout maps the original
  travel, breathe, spike, palette, and bloom data around a closed path.
