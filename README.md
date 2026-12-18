# Widgetworks

Widgetworks is a native iPad-first workspace for designing, coding, previewing, and exporting custom widgets.

## Included foundation
- SwiftUI app shell with an Affinity-inspired dark workspace
- Vector canvas with selectable rectangle, ellipse, and text elements
- Layers list and contextual inspector
- XcodeGen project configuration

## Planned modules
Image/SVG import, vector paths and gradients, HTML/CSS/JavaScript editing, live preview, API integration, project save/load, export, and an optional WidgetKit extension.

## Generate the Xcode project
On a Mac with Xcode and XcodeGen installed:
```sh
xcodegen generate
open Widgetworks.xcodeproj
```
Select an iPad simulator or connected iPad and build the `Widgetworks` scheme.

**An installable iPadOS app must be built and signed with Apple's toolchain on macOS. This source archive is not an IPA.**

Project status: early foundation; features will be added incrementally.
