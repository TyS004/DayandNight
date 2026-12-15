# Day & Night

**An iOS app for exploring and comparing how much daylight different places on Earth get throughout the year.**

Day & Night (shown in the app as *Daylight Visualizer*) lets you track a handful of locations, plot their annual daylight on a single chart, scrub through the calendar to see sunrise and sunset times, and compare summary statistics such as the shortest day, longest day, and seasonal variability.

Built with SwiftUI as the final project for **CPSC 357: iOS App Development** (December 2025) by JB and Tyler Stier.

---

## Screenshot

<p align="center">
  <img src="screenshots/Screenshot%202026-12-14%20185755.png" alt="The Graph tab comparing Auckland and Edinburgh, with November 26 selected and sunrise and sunset times shown below the chart" width="300">
</p>

<p align="center"><em>The Graph tab comparing Auckland and Edinburgh. Dragging across the chart selects a day and shows each location's daylight hours, sunrise, and sunset.</em></p>

---

## Features

| Tab | What it does |
| --- | --- |
| **Home** | Your list of tracked locations. Add a city by name, remove one with the ✕ button, or tap a card to open a detail sheet with its coordinates plus a zoomed-in local map and a wide regional map (MapKit). |
| **Graph** | An annual daylight chart (Swift Charts) with one line per location, a search field for adding locations, and removable location chips. Drag a finger across the chart to pick a day of the year (with haptic feedback) and see the date, total daylight hours, sunrise, and sunset for every location. |
| **Analyze** | One card per location showing average daylight, seasonal variability (standard deviation), shortest day, and longest day. |
| **Student** | Course and project information card. |
| **About** | Short description of the app and its key features. |

The app launches with three example locations so the charts are populated right away: **Orange, CA**, **Auckland, NZ**, and **Edinburgh, Scotland**. Comparing a northern-hemisphere city, a southern-hemisphere city, and a high-latitude city makes the seasonal differences easy to see.

The interface is dark-mode only.

## Requirements

- A Mac with **Xcode** that includes the **iOS 26.1** SDK (the project's deployment target is iOS 26.1)
- An iPhone or iPad simulator or device running iOS 26.1 or later
- No third-party dependencies. The app uses only Apple frameworks: SwiftUI, Charts, MapKit, and Combine.
- An internet connection is needed for map tiles on the location detail sheet.

## Getting started

```bash
git clone https://github.com/TyS004/DayandNight.git
cd DayandNight
open dayAndNight.xcodeproj
```

Then choose an iPhone or iPad simulator in Xcode and press **Run** (⌘R). To run on a physical device, select your own development team under *Signing & Capabilities* and change the bundle identifier (currently `jb.dayAndNight`) to one you own.

## How the daylight data works

The app does **not** call an astronomy API. Daylight for each location is generated on-device from a simplified model in `DaylightViewModel.swift`:

- Day length follows a sine curve over the year, centered on roughly 12 hours.
- The size of the seasonal swing scales with the absolute latitude (`|latitude| / 12`), so places farther from the equator vary more.
- The curve is phase-shifted for the southern hemisphere so its seasons are opposite to the north.
- A small offset (about 0.15 h, with a little random variation) is added to the base length.
- Sunrise and sunset are placed symmetrically around a fixed solar noon, and the calendar dates use the year 2024.

This makes the chart good for comparing the *shape* of seasonal change between places, but the individual hour and minute values are approximations rather than precise astronomical data.

The Analyze tab computes its statistics directly from the generated data points: mean, minimum, maximum, and population standard deviation.

## Project structure

```
dayAndNight.xcodeproj/        Xcode project
dayAndNight/
├── dayAndNightApp.swift      App entry point
├── ContentView.swift         Tab bar and shared view model
├── DaylightViewModel.swift   State, search handling, and daylight data generation
├── DaylightModels.swift      DaylightLocation and DaylightDataPoint models
├── HomeView.swift            Location list, location cards, add/remove
├── LocationDetailView.swift  Coordinates and MapKit maps for a location
├── VisualizerView.swift      Annual chart, day scrubber, and sunrise/sunset panel
├── AnalyzeView.swift         Per-location statistics cards
├── StudentCardView.swift     Student/course card
├── AboutView.swift           About screen
├── Models.swift              Extra models, color palette, and a solar-position helper
├── StatsView.swift           Alternate statistics screen (not currently in the tab bar)
└── Extensions.swift          Color(hex:) helper (excluded from the build target)
```

## Known limitations

This is a course project, and a few parts are placeholders:

- **City search is mocked.** There is no geocoding yet. Searching in the Graph tab returns three placeholder suggestions with fixed coordinates, and adding a city on the Home tab assigns it random coordinates. Only the three default locations have real coordinates.
- **Home-tab additions have no daylight data.** Daylight data is only generated for the default locations and for locations added through the Graph tab's search. A city added on the Home tab shows up in the list (and as a chip on the Graph tab), but it has no line on the chart and no card on the Analyze tab.
- **Approximate daylight values.** See [How the daylight data works](#how-the-daylight-data-works).
- **Some code is not wired up yet.** `Models.swift` contains a `SunCalc` solar-position calculation and a `GeocodeResult` type for an OpenStreetMap-style geocoding response, and `StatsView.swift` is a standalone statistics screen. None of these are used by the running app.

## Ideas for future work

- Hook up a real geocoding service for city search
- Use the `SunCalc` helper (or a solar API) for accurate sunrise and sunset times in each location's local time zone
- Share one location list between the Home, Graph, and Analyze tabs
- Persist the tracked locations between launches

## Authors

CPSC 357 final project by **JB** and **Tyler Stier** ([@TyS004](https://github.com/TyS004)).
