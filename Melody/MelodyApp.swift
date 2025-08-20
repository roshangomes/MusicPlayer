//
//  MelodyApp.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import SwiftUI

@main
struct MelodyApp: App {
    @StateObject private var playerViewModel = PlayerViewModel()
    @StateObject private var libraryViewModel = MusicLibraryViewModel()
    @StateObject private var playlistViewModel = PlaylistViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(playerViewModel)
                .environmentObject(libraryViewModel)
                .environmentObject(playlistViewModel)
        }
    }
}



// MARK: - Music Library View
struct MusicLibraryView: View {
    @StateObject private var viewModel = MusicLibraryViewModel()
    @EnvironmentObject var playerViewModel: PlayerViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Source Picker
                Picker("Music Source", selection: $viewModel.selectedSource) {
                    ForEach(MusicSource.allCases, id: \.self) { source in
                        HStack {
                            Image(systemName: source.iconName)
                            Text(source.rawValue)
                        }
                        .tag(source)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                
                // Songs List
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading songs...")
                    Spacer()
                } else {
                    List(viewModel.currentSongs) { song in
                        SongRowView(song: song) {
                            viewModel.playSong(song, in: viewModel.currentSongs)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Music Library")
            .refreshable {
                viewModel.loadSongs()
            }
        }
    }
}

// MARK: - Song Row View
struct SongRowView: View {
    let song: Song
    let onTap: () -> Void
    @EnvironmentObject var playerViewModel: PlayerViewModel
    
    private var isCurrentSong: Bool {
        playerViewModel.currentSong?.id == song.id
    }
    
    var body: some View {
        HStack {
            // Album Art
            Text(song.albumArt)
                .font(.title2)
                .frame(width: 50, height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                )
            
            // Song Info
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.headline)
                    .foregroundColor(isCurrentSong ? .blue : .primary)
                
                Text(song.artist)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: song.source.iconName)
                        .font(.caption)
                    Text(song.source.rawValue)
                        .font(.caption)
                    Spacer()
                    Text(formatDuration(song.duration))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Playing indicator
            if isCurrentSong && playerViewModel.isPlaying {
                Image(systemName: "speaker.wave.2.fill")
                    .foregroundColor(.blue)
                    .font(.caption)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Mini Player View
// In MelodyApp.swift - Update the MiniPlayerView struct
struct MiniPlayerView: View {
    @EnvironmentObject var playerViewModel: PlayerViewModel
    @State private var showingNowPlaying = false
    
    var body: some View {
        Group {
            if let song = playerViewModel.currentSong {
                HStack {
                    // Song Info
                    HStack {
                        Text(song.albumArt)
                            .font(.title3)
                            .frame(width: 40, height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.gray.opacity(0.2))
                            )
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(song.title)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .lineLimit(1)
                            
                            Text(song.artist)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        
                        Spacer()
                    }
                    
                    // Play/Pause Button
                    Button(action: playerViewModel.togglePlayPause) {
                        Image(systemName: playerViewModel.playButtonIcon)
                            .font(.title3)
                            .foregroundColor(.primary)
                    }
                    .frame(width: 40, height: 40)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .edgesIgnoringSafeArea(.horizontal)
                )
                .onTapGesture {
                    showingNowPlaying = true
                }
                .sheet(isPresented: $showingNowPlaying) {
                    NowPlayingView()
                        .environmentObject(playerViewModel)
                }
            }
        }
        .transition(.move(edge: .bottom))
        .animation(.easeInOut, value: playerViewModel.currentSong != nil)
    }
}
