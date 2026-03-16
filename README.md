# Project Arcadia — OI Hackathon
### Luxury SUV Infotainment System
**Ottawa Infotainment UI/UX Innovation Challenge — Group 4, University of Windsor**

---

## Overview

Project Arcadia is a high-fidelity interactive prototype of a luxury SUV infotainment system, 
built in SwiftUI targeting iOS 26. The interface is designed around a circular, glass-inspired 
visual language that prioritizes driver safety and experiential elegance over feature complexity.

The prototype simulates a dual-screen vehicle configuration — an instrument cluster and an 
infotainment screen — rendered on a single iPad using a sliding viewport interaction.

---

## Team

| Name | Program |
|---|---|
| Fady Philips | Masters of Applied Computing |
| Joseph Fawzi | Visual Arts & the Built Environment |
| Harshitha Konduru Venkatesh | Masters of Applied Computing |
| Sudina K C | Masters of Applied Computing |

---

## Requirements

| Tool | Version |
|---|---|
| Xcode | 26 or later |
| iOS Deployment Target | 26.0 |
| Swift | 6.0 |
| macOS | Sequoia or later |
| Test Device | iPad running iOS 26 |

No third-party dependencies. All frameworks (SwiftUI, MapKit, UIKit, Combine) 
are part of the Apple SDK.

---

## Getting Started

1. Clone the repository
```bash
git clone https://github.com/FadyAPhilips/OI_Hackathon.git
```

2. Open the project in Xcode
```bash
cd OI_Hackathon
open OI_Hackathon.xcodeproj
```

3. Connect your iPad via USB and trust the computer when prompted

4. Enable Developer Mode on the iPad
   - Settings → Privacy & Security → Developer Mode → On

5. Select your iPad as the run destination in Xcode

6. Set your Apple ID as the signing team
   - Project target → Signing & Capabilities → Team

7. Press ⌘R to build and run

> **Note:** A free Apple Developer account generates a provisioning profile 
> that expires after 7 days. Re-run from Xcode to re-sign after expiry.

---

## Project Structure
```
OI_Hackathon/
├── ContentView.swift          # Root view and app entry point
├── ClusterView.swift          # Instrument cluster screen
├── MapView.swift              # Navigation screen
├── DashboardView.swift        # Home dashboard screen
├── MediaPlayerView.swift      # Media player screen
├── StatusBar.swift            # Persistent status bar overlay
├── ThreeFingerSwipe.swift     # UIKit gesture bridge
├── OI_HackathonApp.swift      # App entry point
└── Assets.xcassets/           # Album art and app assets
```

---

## Architecture

The app uses a dual-screen canvas architecture managed by `ContentView.swift`.

- The full canvas is rendered at **3840×720px** (two 1920×720 screens side by side)
- A `GeometryReader` scales the canvas to fit the iPad display while preserving aspect ratio
- A horizontal `offset` animation slides between the cluster (left) and infotainment (right)
- Screen navigation within the infotainment side is driven by an integer state variable

---

## Screens

### Instrument Cluster — `ClusterView.swift`
- Three animated gauge dials (speed, RPM, charge) built with SwiftUI `Circle` + `.trim`
- Arcs start at 150° and sweep 240° to produce a speedometer-style opening at the bottom
- Charge gauge uses reversed trim to fill anticlockwise
- `DriveMode` enum drives arc color: Sport (red `#DA001D`), Comfort (blue `#009ADA`), Eco (green `#00DA3A`)
- Gauge values driven by `Timer` publisher every 0.05s with lerp-style interpolation
- Turn signals implemented as custom Bezier paths (`TurnSignalArc`) with 0.5s blink timer
- Tap zones split the screen into left/right halves using a transparent `HStack` overlay
- Gear selector expands full word on tap with spring animation

### Navigation Screen — `MapView.swift`
- Real driving route fetched via `MKDirections` (Union Station → Yonge & Bloor, Toronto)
- Raw polyline resampled to evenly spaced ~10m points via custom interpolation function
- `Timer` advances position index; bearing calculated using forward azimuth formula
- `MapCamera` updated with position, heading, and 60° pitch for tilted 3D perspective
- `isAnimatingCamera` flag prevents `onMapCameraChange` from misidentifying programmatic 
  animations as user pan events
- Re-center button appears on manual pan and restores camera following on tap

### Home Dashboard — `DashboardView.swift`
- Combines live MapKit navigation with a floating `MediaWidget` on the right
- `MediaWidget` displays album art, track info, progress bar, and playback controls
- Map logic identical to `MapView.swift`

### Media Player — `MediaPlayerView.swift`
- Full-width 1920×720 layout with sidebar, track info, album art, and Up Next queue
- Progress bar implemented with `DragGesture` on `GeometryReader`
- `Timer` publisher advances progress in real time and triggers auto track advancement
- Playlist defined as array of `Track` structs with `imageName` mapping to `Assets.xcassets`

### Status Bar — `StatusBar.swift`
- Displays live clock and date updated every second via `Timer`
- Temperature fetched from Open-Meteo API (hardcoded Toronto coordinates)
- Background: black-to-transparent `LinearGradient` with dot pattern masked to same gradient
- Rendered as persistent overlay in `ContentView.swift` across all infotainment screens

---

## Gestures

| Gesture | Action |
|---|---|
| Tap — Cluster button | Switch between Cluster and Infotainment viewports |
| Tap — Drive mode button | Cycle Sport → Comfort → Eco |
| Tap — Left half of cluster | Toggle left turn signal |
| Tap — Right half of cluster | Toggle right turn signal |
| Tap — Gear selector | Expand selected gear full word |
| Swipe down — Nav bar | Collapse navigation bar to pill |
| Swipe up — Nav pill | Expand navigation bar |
| Tap — Re-center button | Resume camera following on map |
| Three-finger swipe | Switch infotainment screens (not confirmed functional on device) |

---

## Visual Design System

- **Liquid Glass** — iOS 26 native `.glassEffect()` applied to all overlay cards, nav bar, 
  and control panels
- **Dot pattern background** — rendered via SwiftUI `Canvas` API on cluster and media screens
- **Drive mode colors** — Sport `#DA001D` / Comfort `#009ADA` / Eco `#00DA3A`
- **Canvas size** — 1920×720px per screen, 3840×720px total
- **Typography** — SF Pro (system default), thin weight for speed numerals

---

## Known Limitations

- **CarPlay Ultra** — Not deployable to Ottawa Infotainment hardware without a CarPlay Ultra 
  dev kit (not yet publicly available)
- **Three-finger swipe** — Implemented but not confirmed reliably functional on physical device
- **Weather** — Hardcoded Toronto coordinates; should be replaced with CoreLocation
- **Navigation route** — Hardcoded Union Station → Yonge & Bloor; should support user input
- **Album art** — Static assets in `Assets.xcassets`; should integrate with MusicKit
- **Provisioning** — Free developer account expires after 7 days

---

## Future Development

If the project continues toward a production deployment on Ottawa Infotainment hardware, 
the recommendation is to **return to Unity** as the primary platform. SwiftUI cannot be 
deployed outside the Apple ecosystem without a CarPlay Ultra dev kit. The SwiftUI codebase 
and Figma designs together serve as a complete behavioral and visual specification for the 
Unity build.

Priority features for future development:
1. CarPlay Ultra packaging and submission
2. Real GPS integration via CoreLocation
3. AI personalization via CoreML
4. Multi-gesture control system
5. Dynamic navigation with user destination input
6. Passenger screen expansion (rear display)
7. MusicKit integration for real media playback

---

## License

Developed for the Ottawa Infotainment UI/UX Innovation Challenge, Winter 2026.
University of Windsor — Group 4.
