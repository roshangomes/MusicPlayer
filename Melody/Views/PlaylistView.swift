
//
//  PlaylistView.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import SwiftUI

// MARK: - Playlist/Queue View
struct PlaylistView: View {
    @StateObject private var viewModel = PlaylistViewModel()
    @EnvironmentObject var playerViewModel: PlayerViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                // Gradient Background
                LinearGradient(
                    gradient: Gradient(colors: [.blue.opacity(0.3), .purple.opacity(0.3)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea(.all, edges: .all) // Ensure background covers full screen
                
                VStack {
                    if viewModel.playlist.isEmpty {
                        // Empty State
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(.white.opacity(0.1))
                                    .frame(width: 100, height: 100)
                                    .shadow(radius: 10)
                                
                                Image(systemName: "music.note.list")
                                    .font(.system(size: 50))
                                    .foregroundColor(.white.opacity(0.7))
                                    .scaleEffect(playerViewModel.isPlaying ? 1.1 : 1.0)
                                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: playerViewModel.isPlaying)
                            }
                            
                            Text("No songs in queue")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text("Add songs from your library to start listening")
                                .font(.body)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Empty queue, add songs to start listening")
                    } else {
                        // Queue List
                        List {
                            ForEach(Array(viewModel.playlist.enumerated()), id: \.element.id) { index, song in
                                PlaylistRowView(
                                    song: song,
                                    isCurrentSong: index == viewModel.currentIndex && playerViewModel.currentSong == song,
                                    isPlaying: playerViewModel.isPlaying && index == viewModel.currentIndex && playerViewModel.currentSong == song
                                ) {
                                    viewModel.playSong(at: index)
                                }
                                .listRowBackground(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(.white.opacity(0.1))
                                        .padding(.vertical, 4)
                                )
                                .listRowSeparator(.hidden)
                                .animation(.easeInOut(duration: 0.2), value: viewModel.currentIndex)
                            }
                            .onDelete { indexSet in
                                indexSet.forEach { index in
                                    viewModel.removeSong(at: index)
                                }
                            }
                            .onMove { source, destination in
                                viewModel.moveSong(from: source, to: destination)
                            }
                        }
                        .listStyle(PlainListStyle())
                        .scrollContentBackground(.hidden)
                        .padding(.bottom) // Ensure list doesn't overlap toolbar
                    }
                }
            }
            .navigationTitle("Queue (\(viewModel.playlist.count))")
            .foregroundColor(.white)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { // Explicitly place in top bar
                    EditButton()
                        .disabled(viewModel.playlist.isEmpty)
                        .foregroundColor(.white)
                        .accessibilityLabel("Edit Queue")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.bindToPlayerService() // Ensure bindings are active
            }
        }
        .environment(\.colorScheme, .dark) // Force dark mode for consistent gradient
    }
}

// MARK: - Playlist Row View
struct PlaylistRowView: View {
    let song: Song
    let isCurrentSong: Bool
    let isPlaying: Bool
    let onTap: () -> Void
    
    @State private var isTapped: Bool = false
    
    var body: some View {
        HStack {
            // Album Art with Play Indicator
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(.white.opacity(0.1))
                    .frame(width: 50, height: 50)
                    .shadow(radius: 5)
                
                Text(song.albumArt)
                    .font(.title3)
                
                if isCurrentSong {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 50, height: 50)
                        .cornerRadius(8)
                    
                    if isPlaying {
                        WaveformView()
                            .frame(width: 24, height: 24)
                    } else {
                        Image(systemName: "pause.fill")
                            .foregroundColor(.white)
                            .font(.caption)
                    }
                }
            }
            
            // Song Info
            VStack(alignment: .leading, spacing: 4) {
                Text(song.title)
                    .font(.headline)
                    .foregroundColor(isCurrentSong ? .blue : .white)
                    .lineLimit(1)
                
                HStack {
                    Text(song.artist)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Image(systemName: song.source.iconName)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))
                    
                    Text(formatDuration(song.duration))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            Spacer()
            
            // Drag Handle
            Image(systemName: "line.3.horizontal")
                .foregroundColor(.white.opacity(0.5))
                .font(.caption)
        }
        .padding(.vertical, 8)
        .padding(.horizontal)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.white.opacity(isTapped ? 0.2 : 0.1))
                .shadow(radius: 5)
        )
        .scaleEffect(isTapped ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTapped)
        .contentShape(Rectangle())
        .onTapGesture {
            isTapped = true
            withAnimation(.spring()) {
                isTapped = false
                onTap()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(song.title) by \(song.artist), \(isCurrentSong ? "currently playing" : "in queue")")
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Animated Waveform View
struct WaveformView: View {
    @State private var animationPhase: Double = 0
    
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<4, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .bottom,
                        endPoint: .top
                    ))
                    .frame(width: 3, height: waveHeight(for: index))
                    .animation(
                        Animation.easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.1),
                        value: animationPhase
                    )
            }
        }
        .onAppear {
            animationPhase = 1
        }
    }
    
    private func waveHeight(for index: Int) -> CGFloat {
        let baseHeights: [CGFloat] = [6, 12, 9, 15]
        let animatedHeights: [CGFloat] = [12, 6, 15, 9]
        
        let base = baseHeights[index]
        let animated = animatedHeights[index]
        
        return base + (animated - base) * CGFloat(sin(animationPhase * .pi + Double(index) * 0.5))
    }
}

// MARK: - Preview
struct PlaylistView_Previews: PreviewProvider {
    static var previews: some View {
        PlaylistView()
            .environmentObject(PlayerViewModel())
    }
}

