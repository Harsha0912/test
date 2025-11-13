import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Tic-Tac-Toe iMessage Game")
                .font(.title)
                .fontWeight(.bold)

            Text("To play, open the Messages app and start a conversation.")
                .multilineTextAlignment(.center)
                .padding()

            Text("Tap the App Store icon in Messages, then select Tic-Tac-Toe to start a game.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
