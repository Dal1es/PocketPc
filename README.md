# PocketPC

An experimental iOS Windows-environment shell.

## Current prototype
- SwiftUI desktop-style interface
- Import EXE, MSI, ZIP and 7Z files into the app sandbox
- Create a persistent virtual `C:` directory structure
- Browse imported files
- GitHub Actions workflow to build an unsigned IPA

## Important status
This repository is currently the **app shell**, not a complete Windows emulator.
Importing an EXE does not execute it yet. Windows execution requires integrating
and validating a compatible runtime such as WineGlass plus its CPU translation
and graphics components. The first target is a JIT-disabled, non-jailbroken
prototype; compatibility and performance are not guaranteed.

No Steam, Epic, GOG, store, account login, or cloud gaming integration is included.

## Build
The GitHub Actions workflow builds an unsigned IPA on a macOS runner.
Unsigned IPA files must be signed with your own Apple developer provisioning
setup before installation. This workflow does not bypass Apple's signing rules.

## Local build requirements
- macOS
- Xcode 16 or newer
- XcodeGen

Run:
```bash
brew install xcodegen
xcodegen generate
xcodebuild -project PocketPC.xcodeproj -scheme PocketPC -sdk iphoneos \
  -configuration Release -derivedDataPath build CODE_SIGNING_ALLOWED=NO
```
