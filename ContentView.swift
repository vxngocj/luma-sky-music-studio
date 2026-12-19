import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var library: SongLibrary
    @State private var selectedSong: Song?
    @State private var showingEditor = false

    private let ink = Color(red: 0.055, green: 0.063, blue: 0.082)
    private let panel = Color(red: 0.105, green: 0.118, blue: 0.15)
    private let lavender = Color(red: 0.73, green: 0.72, blue: 0.98)

    var body: some View {
        NavigationStack {
            ZStack {
                ink.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        header
                        welcome
                        featuredCard
                        librarySection
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 12)
                    .padding(.bottom, 36)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingEditor) {
                SongEditorView(song: selectedSong)
            }
        }
        .tint(lavender)
    }

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(lavender)
                Text("luma.")
                    .font(.system(size: 27, weight: .semibold, design: .rounded))
                    .tracking(-1.2)
                    .foregroundStyle(.white)
            }
            Spacer()
            Button {
                selectedSong = nil
                showingEditor = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(panel, in: Circle())
            }
            .accessibilityLabel("Create song")
        }
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("YOUR MUSIC SPACE")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(2.1)
                .foregroundStyle(.white.opacity(0.42))
            Text("Good evening.")
                .font(.system(size: 34, weight: .semibold, design: .rounded))
                .tracking(-1.1)
                .foregroundStyle(.white)
            Text("Keep your favourite melodies close.")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.53))
        }
    }

    private var featuredCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Label("QUICK PLAY", systemImage: "waveform")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(lavender)
                Spacer()
                Text("15-NOTE LAYOUT")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.35))
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(library.songs.first?.title ?? "Your next melody")
                    .font(.system(size: 21, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Open a sheet, adjust the tempo, and listen.")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.5))
            }
            HStack(spacing: 7) {
                ForEach(0..<15, id: \.self) { index in
                    Capsule()
                        .fill(index == 6 ? lavender : .white.opacity(index % 3 == 0 ? 0.24 : 0.10))
                        .frame(height: index == 6 ? 32 : CGFloat(12 + (index * 7) % 13))
                }
            }
            Button {
                if let first = library.songs.first {
                    selectedSong = first
                    showingEditor = true
                } else {
                    selectedSong = nil
                    showingEditor = true
                }
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Open music studio")
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.black.opacity(0.85))
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(lavender, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(19)
        .background(
            LinearGradient(colors: [Color(red: 0.16, green: 0.17, blue: 0.24), panel],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 23)
        )
        .overlay(RoundedRectangle(cornerRadius: 23).stroke(.white.opacity(0.07), lineWidth: 1))
    }

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("My library")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(library.songs.count) SHEETS")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.38))
            }

            if library.songs.isEmpty {
                ContentUnavailableView("No sheets yet", systemImage: "music.note.list",
                                       description: Text("Create a sheet to start your collection."))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.vertical, 18)
            } else {
                ForEach(library.songs) { song in
                    Button {
                        selectedSong = song
                        showingEditor = true
                    } label: {
                        HStack(spacing: 13) {
                            RoundedRectangle(cornerRadius: 13)
                                .fill(Color.white.opacity(0.07))
                                .frame(width: 48, height: 48)
                                .overlay {
                                    Image(systemName: "music.note")
                                        .font(.system(size: 18))
                                        .foregroundStyle(lavender)
                                }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(song.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("\(song.notes.count) notes  ·  \(song.bpm) BPM")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.43))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                        .padding(12)
                        .background(panel.opacity(0.8), in: RoundedRectangle(cornerRadius: 17))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            library.delete(song)
                        } label: {
                            Label("Delete sheet", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}
