import SwiftUI

@main
struct ShareExtensionExampleApp: App {
    @State private var sharedImageData: Data?

    var body: some Scene {
        WindowGroup {
            ContentView(sharedImageData: sharedImageData)
                .onOpenURL { url in
                    // Handle URL scheme callback from the Share Extension
                    if url.scheme == "shareextensionexample" {
                        loadSharedImage()
                    }
                }
        }
    }

    /// Read the shared image from the App Groups container
    private func loadSharedImage() {
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.example.ShareExtension.a9k2x"
        ) else { return }
        let fileURL = containerURL.appendingPathComponent("sharedImage.dat")
        sharedImageData = try? Data(contentsOf: fileURL)
    }
}
