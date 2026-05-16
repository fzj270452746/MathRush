import AVFoundation

enum JadeSound: String, CaseIterable {
    case tap
    case clear
    case fail
    case over
}

final class JadeAudio {
    private var pool: [JadeSound: [AVAudioPlayer]] = [:]

    init() {
        for token in JadeSound.allCases {
            pool[token] = loadPlayers(token: token, copies: 3)
        }
    }

    func play(_ token: JadeSound, enabled: Bool) {
        guard enabled, var list = pool[token] else { return }
        guard !list.isEmpty else { return }
        if let index = list.firstIndex(where: { !$0.isPlaying }) {
            list[index].currentTime = 0
            list[index].play()
        } else {
            list[0].currentTime = 0
            list[0].play()
        }
        pool[token] = list
    }

    private func loadPlayers(token: JadeSound, copies: Int) -> [AVAudioPlayer] {
        var players: [AVAudioPlayer] = []
        for _ in 0..<copies {
            if let url = Bundle.main.url(forResource: token.rawValue, withExtension: "wav"),
               let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                players.append(player)
            }
        }
        return players
    }
}
