import Foundation

struct JadePrefs: Codable {
    var soundOn: Bool
    var hapticOn: Bool
}

struct JadeRecordBook: Codable {
    var bestClassic: Int
    var bestTimed: Int
    var runs: Int
}

final class JadeStore {
    private let prefsKey = "JadePrefs.v1"
    private let prefsDefaults = UserDefaults.standard
    private let recordFile = "JadeRecord.v1.json"

    func loadPrefs() -> JadePrefs {
        if let data = prefsDefaults.data(forKey: prefsKey),
           let prefs = try? JSONDecoder().decode(JadePrefs.self, from: data) {
            return prefs
        }
        return JadePrefs(soundOn: true, hapticOn: true)
    }

    func savePrefs(_ prefs: JadePrefs) {
        guard let data = try? JSONEncoder().encode(prefs) else { return }
        prefsDefaults.set(data, forKey: prefsKey)
    }

    func loadRecord() -> JadeRecordBook {
        guard let url = recordURL(),
              let data = try? Data(contentsOf: url),
              let book = try? JSONDecoder().decode(JadeRecordBook.self, from: data) else {
            return JadeRecordBook(bestClassic: 0, bestTimed: 0, runs: 0)
        }
        return book
    }

    func saveRecord(_ book: JadeRecordBook) {
        guard let url = recordURL(),
              let data = try? JSONEncoder().encode(book) else { return }
        try? data.write(to: url, options: [.atomic])
    }

    private func recordURL() -> URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.appendingPathComponent(recordFile)
    }
}

