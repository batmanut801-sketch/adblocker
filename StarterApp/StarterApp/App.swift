import SwiftUI

@main
struct StarterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var count = 0

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: 56))
                .foregroundColor(.accentColor)
            Text("StarterApp")
                .font(.largeTitle.bold())
            Text("Built on GitHub Actions as an unsigned IPA.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Tap me: \(count)") {
                count += 1
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
    }
}