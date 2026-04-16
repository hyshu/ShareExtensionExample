# ShareExtensionExample

A minimal iOS example demonstrating how to **launch your main app from a Share Extension** — specifically from the Photos app's share sheet.

Based on the approach discussed in [this r/iOSProgramming thread](https://www.reddit.com/r/iOSProgramming/comments/1iscr9h/can_i_launch_my_main_app_from_a_share_extension/).

## How It Works

1. User selects a photo in the Photos app and taps **Share**
2. User picks this app's Share Extension from the share sheet
3. The extension saves the image to an **App Groups** shared container
4. The extension walks the **UIResponder chain** to find `UIApplication` and opens the main app via a **custom URL scheme**
5. The main app reads the shared image and displays it

```
Photos → Share Sheet → ShareExtension (save image + open URL)
                                ↓
                        Main App (read image + display)
```

## Key Implementation Details

### Opening the Main App from a Share Extension

The critical piece is `ShareViewController.openContainingApp()`. Extensions cannot access `UIApplication.shared` directly, but you can walk the responder chain and cast to `UIApplication`:

```swift
private func openContainingApp() {
    guard let url = URL(string: "shareextensionexample://shared") else { return }
    var responder: UIResponder? = self
    while let r = responder {
        if let application = r as? UIApplication {
            application.open(url, options: [:], completionHandler: nil)
            return
        }
        responder = r.next
    }
}
```

> **iOS 18+ Note:** The deprecated `openURL(_:)` has a UIKit bug that forcibly returns `false`. You **must** use `open(_:options:completionHandler:)` instead.

### Data Flow Between Extension and App

Both targets share data through an **App Groups** container:

- **Extension** writes the image: `FileManager.containerURL(forSecurityApplicationGroupIdentifier:)` → `sharedImage.dat`
- **Main app** reads it on `onOpenURL` callback

### URL Scheme

The main app registers a custom URL scheme (`shareextensionexample://`) in its `Info.plist` and handles it via SwiftUI's `.onOpenURL` modifier.

## Project Structure

```
ShareExtensionExample/
├── ShareExtensionExample/          # Main App target
│   ├── ShareExtensionExampleApp.swift  # @main, handles onOpenURL
│   ├── ContentView.swift               # Displays shared image
│   ├── Info.plist                      # URL scheme registration
│   └── ShareExtensionExample.entitlements  # App Groups
├── ShareExtension/                 # Share Extension target
│   ├── ShareViewController.swift       # Handles shared items + opens main app
│   ├── Info.plist                      # Extension config (image only)
│   └── ShareExtension.entitlements     # App Groups
└── ShareExtensionExample.xcodeproj/
```

## Setup

1. Open `ShareExtensionExample.xcodeproj` in Xcode
2. Select your development team in **Signing & Capabilities** for both targets
3. Verify the **App Groups** capability is enabled on both targets with the same group identifier
4. Build and run on a device (or simulator)
5. Open the Photos app → select a photo → tap Share → choose **ShareExtensionExample**

## Requirements

- iOS 18.0+
- Xcode 16+
- Swift 5

## License

MIT
