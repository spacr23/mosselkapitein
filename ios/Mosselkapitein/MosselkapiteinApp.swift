import SwiftUI
import AVFoundation

@main
struct MosselkapiteinApp: App {
    init() {
        // Ambient: the game's music mixes with whatever else is playing and
        // respects the silent switch, like a casual game should.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)   // home indicator fades out while playing
                .background(Color(red: 4/255, green: 17/255, blue: 29/255))
        }
    }
}
