# anywear: AI photo studio for iOS

anywear is an iOS app that uses Google Gemini image generation to restyle the user's photos: apply a template or a custom prompt, see how a piece of clothing would look on you, or get outfit suggestions for a trip based on the weather at the destination. It is built with SwiftUI.

## Features

- **Templates**: ready-made prompt templates for fashion, social media and business images
- **Prompt builder**: write and save custom prompts, and browse suggested prompts
- **Product visualization**: paste a promotional email or a product URL; the app extracts the product details and generates an image of you wearing it
- **Vacation styling**: pick a city and dates; the app fetches the forecast from Open-Meteo and suggests outfits and a packing list
- **Community hub**: share and browse community prompts (client code only; see status)
- **History**: earlier generated images
- **Settings**: the Gemini API key is entered in the app and stored in the iOS Keychain

## Tech stack

- Swift 5.9, SwiftUI, MVVM (view models, services, repositories)
- Google Gemini API (`gemini-2.5-flash-image-preview`) over REST
- Open-Meteo weather API
- CocoaPods: Kingfisher, SnapKit
- XcodeGen project definition (`project.yml`)
- iOS 16.0 or later

## Project structure

```
anywear/App/           App entry point, delegates, Info.plist
anywear/Views/         Home, Templates, Prompts, Community, Vacation, Product, History, Settings
anywear/ViewModels/    Photo and style view models
anywear/Services/      Gemini, image, prompt, template, weather, vacation, product services
anywear/Repositories/  Prompt and template storage
anywear/Utilities/     Keychain manager, constants, extensions
docs/                  Design and implementation notes
```

## Running locally

Requirements: Xcode 15 or later, CocoaPods, and a Google Gemini API key from [Google AI Studio](https://aistudio.google.com/).

```bash
git clone https://github.com/bluehawana/anywear-swift-ios.git
cd anywear-swift-ios
pod install
open anywear.xcworkspace
```

Build and run, then add your Gemini API key in the app's Settings screen. `.env.example` lists the variable names used during development (`GEMINI_API_KEY`); do not commit a filled-in `.env`.

## Documentation

- [Redesign plan](docs/REDESIGN_PLAN.md)
- [Implementation plan](docs/IMPLEMENTATION_PLAN.md)
- [Product visualization](docs/PRODUCT_VISUALIZATION_FEATURE_SUMMARY.md)
- [User requirements](docs/USER_REQUIREMENTS_IMPLEMENTATION.md)

## Status

Early-stage project. The community hub calls a planned nanobanana prompt-sharing API that is not available yet, so that feature does not work end to end. There are no automated tests yet.

## License

This project is licensed under the MIT License.
