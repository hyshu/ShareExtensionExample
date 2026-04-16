import SwiftUI

struct ContentView: View {
    let sharedImageData: Data?

    var body: some View {
        VStack(spacing: 20) {
            if let sharedImageData,
               let uiImage = UIImage(data: sharedImageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: "photo.badge.plus")
                    .font(.system(size: 60))
                    .foregroundStyle(.secondary)
                Text("写真アプリから共有してください")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

#Preview {
    ContentView(sharedImageData: nil)
}
