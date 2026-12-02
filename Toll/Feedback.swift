import AVFoundation
import UIKit

/// Short sounds and haptics. Paper, wood, and a rubber stamp. Nothing rings.
/// The WAV files live in `Toll/Sounds` and are bundled with the app.
enum Cue: String, CaseIterable {
    /// Notification: a toll is waiting. Played by the system from `knock.wav`.
    case knock
    /// A toll was paid and the gate opened.
    case punch
    /// The gate went up, or the seal was broken.
    case stamp
    /// The reader moved to the next page.
    case page
    /// The reader picked a line to keep.
    case kept
    /// Two minutes left on a pass. Bundled for the notification, not played in the app yet.
    case twoLeft = "two_left"
    /// The reader turned back at the gate.
    case turnedBack = "turned_back"

    var fileName: String { rawValue + ".wav" }
}

@MainActor
enum Feedback {
    static let soundsKey = "toll.sounds.enabled"

    /// True while the spoken toll is recording. Sounds stay quiet so the audio session is not changed mid-recording.
    static var micBusy = false

    private static var players: [Cue: AVAudioPlayer] = [:]

    static var soundsEnabled: Bool {
        UserDefaults.standard.object(forKey: soundsKey) as? Bool ?? true
    }

    static func play(_ cue: Cue) {
        haptic(cue)
        guard soundsEnabled, !micBusy else { return }
        guard let player = player(for: cue) else { return }
        // Ambient follows the silent switch and does not stop music or a podcast.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        player.currentTime = 0
        player.play()
    }

    private static func player(for cue: Cue) -> AVAudioPlayer? {
        if let cached = players[cue] { return cached }
        guard let url = Bundle.main.url(forResource: cue.rawValue, withExtension: "wav"),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return nil
        }
        player.prepareToPlay()
        players[cue] = player
        return player
    }

    private static func haptic(_ cue: Cue) {
        switch cue {
        case .knock:
            break
        case .punch:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .stamp:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .page:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .kept:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .twoLeft:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .turnedBack:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
