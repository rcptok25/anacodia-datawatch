# **`Anacodia DataWatch`**

Real-time network throughput, broken down by interface and by process — pure native SwiftUI, under 20MB of real memory at idle, measured, not marketed.

![License](https://img.shields.io/badge/License-MIT-black?style=flat-square) ![macOS](https://img.shields.io/badge/macOS-13.0%2B-black?style=flat-square&logo=apple&logoColor=white) ![Swift](https://img.shields.io/badge/Swift-5.0%2B-black?style=flat-square&logo=swift&logoColor=white)

*Memory figure is real-memory footprint (`footprint(1)` / Activity Monitor's "Memory" column on Apple Silicon), not raw RSS — RSS includes shared AppKit/SwiftUI framework pages that are resident regardless of this app.*

---

## ⚡ Key Capabilities

| Capability | Description | Core Module |
| :--- | :--- | :--- |
| **Dynamic Throughput Tracking** | Per-second packet sampling across every active interface, rendered as live ↓/↑ deltas. | `NetworkInterfaceMonitor.swift` |
| **Decoupled Interface Pools** | **Wi-Fi** and **wired Ethernet** are counted into fully independent pools, each with its own down/up total. | `InterfaceByteCounter.swift` |
| **Zero-Dependency Core** | No SPM. No CocoaPods. Built directly on Apple's `Network` framework. | — |
| **Per-Process Granular Usage** | Surfaces the top 3 processes by traffic — from `Cursor` to `Chrome` — with helper processes folded into their parent app. | `ProcessUsageMonitor.swift` |
| **Frosted HUD Panel** | A custom `NSVisualEffectView` (`.hudWindow`) glass panel with a kinetic emerald status indicator — no default menu chrome. | `StatusBarController.swift` |
| **Bilingual & Persistent** | Native EN / TR String Catalog, `SMAppService` launch-at-login, and calendar-aware today / month rollover. | `UsageStatsStore.swift` |

---

## 🧩 Architecture Blueprint

This is the actual, current file tree — not an illustration. No view-model sprawl, no DI containers, no coordinators: a direct, observable path from kernel interface to menu bar pixel.

```
AnacodiaDataWatch/
├── AnacodiaDataWatchApp.swift         → @main entry point · empty Settings scene
├── AppDelegate.swift                  → App lifecycle · owns the status item + monitors
├── Info.plist · AnacodiaDataWatch.entitlements
├── Core/
│   ├── InterfaceByteCounter.swift     → getifaddrs · per-interface cumulative counters
│   ├── NetworkInterfaceMonitor.swift  → NWPathMonitor + DispatchSourceTimer · 1s deltas
│   ├── ProcessUsageMonitor.swift      → nettop · per-process byte attribution
│   ├── UsageStatsStore.swift          → UserDefaults · today / month rollover + reset
│   └── LaunchAtLoginManager.swift     → SMAppService
├── Models/
│   ├── NetworkStatsModel.swift        → ObservableObject orchestrator
│   └── InterfaceKind.swift · ProcessUsage.swift · ByteFlow.swift
├── MenuBar/
│   ├── StatusBarController.swift      → NSStatusItem · NSPopover
│   ├── RootPanelView.swift            → the frosted HUD panel
│   ├── PanelHeaderView / SpeedSectionView / InterfaceSectionView.swift
│   ├── PeriodicUsageSectionView / TopProcessesSectionView.swift
│   └── FooterControlsView.swift       → Launch at Login toggle · Reset Stats
├── Support/
│   ├── Theme.swift · ByteFormatter.swift · VisualEffectView.swift
│   └── PulsingDot.swift · SectionLabel.swift
└── Resources/
    ├── Assets.xcassets                → AccentColor only — zero bitmap assets
    └── Localizable.xcstrings          → EN / TR string catalog
```

---

## 🛠️ Local Compiling Guide

Requires Xcode 15+ and macOS 13.0 (Ventura) or later.

### 1. Clone the repository

```bash
git clone https://github.com/rcptok25/anacodia-datawatch.git
```

### 2. Open the project in Xcode

```bash
cd anacodia-datawatch && open AnacodiaDataWatch.xcodeproj
```

### 3. Compile the production build

```bash
xcodebuild -scheme "Anacodia DataWatch" -configuration Release build
```

---

## 🔒 Telemetry & Privacy Assertion

> Anacodia DataWatch never leaves your Mac. Every packet count and per-process measurement is computed on local memory structures using native `DispatchSourceTimer` sampling loops and the system's own `nettop` binary — read, rendered, and discarded, entirely on-device.

| Data Category | Collected | Transmitted | Stored |
| :--- | :--- | :--- | :--- |
| Network throughput | On-device only | Never | In-memory + `UserDefaults` (local) |
| Process identifiers | On-device only | Never | In-memory, session-only |
| Analytics / usage metrics | Not collected | — | — |
| Crash or diagnostic reports | Not collected | — | — |

No analytics SDKs. No crash reporters. No network calls beyond the interfaces you're already monitoring. The only subprocess DataWatch ever spawns is Apple's own `/usr/bin/nettop`, run locally to attribute traffic per process — see [`ProcessUsageMonitor.swift`](AnacodiaDataWatch/Core/ProcessUsageMonitor.swift) for exactly what it does and why.

---

## ⚖️ Open Source Blueprint

Anacodia DataWatch is released under the **MIT License** — free to use, modify, fork, and distribute.

```
MIT License

Copyright (c) 2026 Anacodia

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

Full license text lives in [`LICENSE`](LICENSE).

---

*Native. Local. Yours.*
