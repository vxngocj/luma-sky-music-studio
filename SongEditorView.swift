import SwiftUI
import AVFoundation

struct SongEditorView: View {
    @EnvironmentObject private var library: SongLibrary
    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var bpm: Double
    @State private var notes: [Int]
    @State private var isPlaying = false
    @State private var activeIndex: Int?
    @State private var player = MelodyPlayer()
    private let existingID: UUID?

    private let lavender = Color(red: 0.73, green: 0.72, blue: 0.98)
    private let panel = Color(red: 0.105, green: 0.118, blue: 0.15)

    init(song: Song?) {
        _title = State(initialValue: song?.title ?? "")
        _bpm = State(initialValue: Double(song?.bpm ?? 92))
        _notes = State(initialValue: song?.notes ?? [1, 3, 5, 6, 5, 3, 1])
        existingID = song?.id
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.055, green: 0.063, blue: 0.082).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 23) {
                        titleField
                        tempoPanel
                        notePanel
                        importHelp
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Music studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        stopPlayback()
                        dismiss()
                    }
                    .foregroundStyle(.white.opacity(0.7))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveSong() }
                        .fontWeight(.semibold)
                        .foregroundStyle(lavender)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onDisappear { stopPlayback() }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 9) {
            sectionLabel("SHEET NAME")
            TextField("Untitled melody", text: $title)
                .font(.system(size: 19, weight: .semibold, design: .rounded))
                .padding(15)
                .background(panel, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var tempoPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                sectionLabel("TEMPO")
                Spacer()
                Text("\(Int(bpm)) BPM")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(lavender)
                    .monospacedDigit()
            }
            Slider(value: $bpm, in: 45...180, step: 1)
                .tint(lavender)
            HStack {
                Text("SLOW")
                Spacer()
                Text("FAST")
            }
            .font(.system(size: 9, weight: .bold))
            .tracking(1.2)
            .foregroundStyle(.white.opacity(0.32))
        }
        .padding(17)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var notePanel: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                sectionLabel("MELODY")
                Spacer()
                Text("\(notes.count) NOTES")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.38))
            }
            Text("Tap a note to add it. Long-press a note to remove it.")
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.43))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                ForEach(0..<15, id: \.self) { value in
                    Button {
                        notes.append(value)
                    } label: {
                        Text(value == 0 ? "—" : "\(value)")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(value == 0 ? .white.opacity(0.45) : .white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 48)
                            .background(value == 0 ? Color.white.opacity(0.045) : Color.white.opacity(0.085),
                                        in: RoundedRectangle(cornerRadius: 11))
                            .overlay(RoundedRectangle(cornerRadius: 11).stroke(.white.opacity(0.06), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            if !notes.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        ForEach(Array(notes.enumerated()), id: \.offset) { index, note in
                            Text(note == 0 ? "–" : "\(note)")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(activeIndex == index ? Color.black : .white)
                                .frame(width: 32, height: 36)
                                .background(activeIndex == index ? lavender : Color.white.opacity(0.1),
                                            in: RoundedRectangle(cornerRadius: 9))
                                .onLongPressGesture {
                                    notes.remove(at: index)
                                }
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    notes.removeAll()
                } label: {
                    Label("Clear", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 13))
                }
                Button {
                    togglePlayback()
                } label: {
                    Label(isPlaying ? "Stop" : "Preview", systemImage: isPlaying ? "stop.fill" : "play.fill")
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(lavender, in: RoundedRectangle(cornerRadius: 13))
                        .foregroundStyle(Color.black.opacity(0.85))
                }
            }
            .font(.system(size: 13, weight: .semibold))
            .buttonStyle(.plain)
        }
        .padding(17)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
    }

    private var importHelp: some View {
        VStack(alignment: .leading, spacing: 7) {
            sectionLabel("SHEET FORMAT")
            Text("This first build uses a simple note sequence editor. Image recognition and importing community sheet formats are not included yet.")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.48))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func sectionLabel(_ value: String) -> some View {
        Text(value)
            .font(.system(size: 9, weight: .bold))
            .tracking(1.5)
            .foregroundStyle(.white.opacity(0.43))
    }

    private func saveSong() {
        stopPlayback()
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let song = Song(id: existingID ?? UUID(),
                        title: cleanTitle.isEmpty ? "Untitled melody" : cleanTitle,
                        notes: notes, bpm: Int(bpm))
        library.upsert(song)
        dismiss()
    }

    private func togglePlayback() {
        if isPlaying {
            stopPlayback()
            return
        }
        guard !notes.isEmpty else { return }
        isPlaying = true
        let sequence = notes
        let tempo = Int(bpm)
        Task {
            for (index, note) in sequence.enumerated() {
                if Task.isCancelled { break }
                await MainActor.run { activeIndex = index }
                if note != 0 { player.play(note: note) }
                try? await Task.sleep(for: .seconds(60.0 / Double(tempo)))
            }
            await MainActor.run {
                isPlaying = false
                activeIndex = nil
            }
        }
    }

    private func stopPlayback() {
        player.stop()
        isPlaying = false
        activeIndex = nil
    }
}

@MainActor
final class MelodyPlayer {
    private var audioPlayer: AVAudioPlayer?

    func play(note: Int) {
        guard let data = makeTone(frequency: 440.0 * pow(2.0, Double(note - 8) / 12.0),
                                  duration: 0.22) else { return }
        do {
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            // Audio preview is best-effort; the editor remains usable if audio is unavailable.
        }
    }

    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
    }

    private func makeTone(frequency: Double, duration: Double) -> Data? {
        let sampleRate = 44100.0
        let sampleCount = Int(sampleRate * duration)
        var pcm = [Int16]()
        pcm.reserveCapacity(sampleCount)
        for index in 0..<sampleCount {
            let t = Double(index) / sampleRate
            let fade = min(1.0, Double(index) / 500.0) * min(1.0, Double(sampleCount - index) / 2500.0)
            let sample = sin(2.0 * .pi * frequency * t) * 0.22 * fade
            pcm.append(Int16(max(-1.0, min(1.0, sample)) * Double(Int16.max)))
        }

        var data = Data()
        func append<T>(_ value: T) {
            var v = value
            withUnsafeBytes(of: &v) { data.append(contentsOf: $0) }
        }
        let byteCount = UInt32(pcm.count * MemoryLayout<Int16>.size)
        data.append(contentsOf: Array("RIFF".utf8))
        append(UInt32(36) + byteCount)
        data.append(contentsOf: Array("WAVEfmt ".utf8))
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(UInt32(sampleRate))
        append(UInt32(sampleRate) * 2)
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: Array("data".utf8))
        append(byteCount)
        pcm.withUnsafeBytes { data.append(contentsOf: $0) }
        return data
    }
}
