import UIKit
import UniformTypeIdentifiers

class ShareViewController: UIViewController {

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task {
            await handleSharedItems()
        }
    }

    private func handleSharedItems() async {
        // Extract the first image attachment from the shared items
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = item.attachments?.first(where: {
                  $0.hasItemConformingToTypeIdentifier(UTType.image.identifier)
              })
        else {
            extensionContext?.completeRequest(returningItems: nil)
            return
        }

        // Load image data from the provider
        guard let imageData = await loadImageData(from: provider) else {
            extensionContext?.completeRequest(returningItems: nil)
            return
        }

        // Save to App Groups shared container, then launch the main app
        saveToSharedContainer(imageData)
        openContainingApp()
        extensionContext?.completeRequest(returningItems: nil)
    }

    nonisolated private func loadImageData(from provider: NSItemProvider) async -> Data? {
        // Bridge callback-based API to async/await
        await withCheckedContinuation { continuation in
            provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { item, _ in
                let data: Data?
                switch item {
                case let url as URL:
                    data = try? Data(contentsOf: url)
                case let d as Data:
                    data = d
                case let image as UIImage:
                    data = image.jpegData(compressionQuality: 0.8)
                default:
                    data = nil
                }
                continuation.resume(returning: data)
            }
        }
    }

    private func saveToSharedContainer(_ data: Data) {
        // Write image data to the App Groups shared directory
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.example.ShareExtension.a9k2x"
        ) else { return }
        let fileURL = containerURL.appendingPathComponent("sharedImage.dat")
        try? data.write(to: fileURL)
    }

    private func openContainingApp() {
        // Walk up the responder chain to find UIApplication and open the main app via URL scheme.
        // NOTE: On iOS 18+, the deprecated openURL(_:) forcibly returns false,
        // so we must use open(_:options:completionHandler:) instead.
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
}
