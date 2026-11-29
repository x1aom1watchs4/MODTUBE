# MODTUBE

A native SwiftUI video-app prototype with a dark Material You-inspired interface.

## Current status

- SwiftUI starter interface: home, search, library, settings
- Deployment target: iOS 15.0
- GitHub Actions builds an **iOS Simulator** app and uploads it as an artifact
- No YouTube account integration or playback backend is connected yet

## Build

Open `MODTUBE.xcodeproj` in Xcode, or run the **MODTUBE iOS Build** workflow from the Actions tab.

The current workflow creates a simulator build only. It is not an installable iPhone IPA and is not signed for a physical device.

## YouTube integration

The app does not bypass YouTube ads, access private streams, or automate unsupported comment uploads. Any future integration must use supported YouTube interfaces and respect account, API, and platform restrictions. Do not commit API keys or other secrets to this repository.

## Compatibility

The project targets iOS 15.0. Physical-device installation and signing will be configured separately.
