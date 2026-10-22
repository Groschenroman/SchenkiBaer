import SwiftData
import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gift")
                .font(.largeTitle)
                .foregroundStyle(.tint)
            Text("Denk-Geschenk")
                .font(.title)
        }
        .padding()
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewData.container)
}
