import Foundation

struct Song: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var notes: [Int]
    var bpm: Int
    var updatedAt: Date = .now

    static let starter = Song(
        title: "Memories of Sky",
        notes: [1, 3, 5, 6, 5, 3, 1, 0, 1, 3, 5, 3, 1],
        bpm: 92
    )
}

@MainActor
final class SongLibrary: ObservableObject {
    @Published var songs: [Song] = [] {
        didSet { save() }
    }

    private let key = "luma.songs.v1"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Song].self, from: data) {
            songs = decoded
        } else {
            songs = [.starter]
        }
    }

    func save() {
        guard let data = try? JSONEncoder().encode(songs) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func upsert(_ song: Song) {
        if let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs[index] = song
        } else {
            songs.insert(song, at: 0)
        }
    }

    func delete(_ song: Song) {
        songs.removeAll { $0.id == song.id }
    }
}
