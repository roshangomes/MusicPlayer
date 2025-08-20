//
//  NowPlayingView.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import SwiftUI

// MARK: - Now Playing View
struct NowPlayingView: View {
    @EnvironmentObject var playerViewModel: PlayerViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var showingQueue = false
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                    .accessibilityLabel("Dismiss Now Playing")
                    Spacer()
                    Text("Now Playing")
                        .font(.headline)
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                    }
                    .accessibilityLabel("More Options")
                }
                .padding()
                
                Spacer()
                
                if let song = playerViewModel.currentSong {
                    // Album Art
                    Text(song.albumArt)
                        .font(.system(size: min(geometry.size.width * 0.6, 200)))
                        .frame(width: min(geometry.size.width * 0.7, 250), height: min(geometry.size.width * 0.7, 250))
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.gray.opacity(0.2))
                        )
                        .shadow(radius: 10)
                        .accessibilityLabel("Album art for \(song.title)")
                    
                    Spacer().frame(height: 40)
                    
                    // Song Info
                    VStack(spacing: 8) {
                        Text(song.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                        
                        Text(song.artist)
                            .font(.title3)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        HStack {
                            Image(systemName: song.source.iconName)
                            Text(song.source.rawValue)
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(song.title) by \(song.artist) from \(song.source.rawValue)")
                    
                    Spacer().frame(height: 40)
                    
                    // Progress Slider
                    VStack(spacing: 8) {
                        ProgressSlider(
                            value: playerViewModel.progress.currentTime,
                            range: 0...playerViewModel.progress.duration,
                            onEditingChanged: { editing in
                                // Handle slider interaction
                            },
                            onValueChanged: { value in
                                playerViewModel.seek(to: value)
                            }
                        )
                        .accessibilityLabel("Seek bar, \(playerViewModel.progress.currentTimeString) of \(playerViewModel.progress.durationString)")
                        
                        HStack {
                            Text(playerViewModel.progress.currentTimeString)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Text(playerViewModel.progress.durationString)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer().frame(height: 30)
                    
                    // Main Controls
                    HStack(spacing: 40) {
                        Button(action: playerViewModel.skipPrevious) {
                            Image(systemName: "backward.fill")
                                .font(.title)
                        }
                        .accessibilityLabel("Previous Track")
                        
                        Button(action: playerViewModel.togglePlayPause) {
                            Image(systemName: playerViewModel.playButtonIcon)
                                .font(.system(size: 50))
                        }
                        .disabled(playerViewModel.playerState == .loading)
                        .accessibilityLabel(playerViewModel.isPlaying ? "Pause" : "Play")
                        
                        Button(action: playerViewModel.skipNext) {
                            Image(systemName: "forward.fill")
                                .font(.title)
                        }
                        .accessibilityLabel("Next Track")
                    }
                    .foregroundColor(.primary)
                    
                    Spacer().frame(height: 30)
                    
                    // Secondary Controls
                    HStack(spacing: 60) {
                        Button(action: playerViewModel.toggleShuffle) {
                            Image(systemName: "shuffle")
                                .foregroundColor(playerViewModel.isShuffleEnabled ? .blue : .secondary)
                        }
                        .accessibilityLabel(playerViewModel.isShuffleEnabled ? "Disable Shuffle" : "Enable Shuffle")
                        
                        Button(action: playerViewModel.toggleRepeat) {
                            Image(systemName: playerViewModel.repeatMode.iconName)
                                .foregroundColor(playerViewModel.repeatMode != .none ? .blue : .secondary)
                        }
                        .accessibilityLabel("Repeat Mode: \(playerViewModel.repeatMode)")
                        
                        Button(action: {}) {
                            Image(systemName: "airplayaudio")
                                .foregroundColor(.secondary)
                        }
                        .accessibilityLabel("AirPlay")
                        
                        Button(action: { showingQueue = true }) {
                                    Image(systemName: "list.bullet")
                                        .foregroundColor(.secondary)
                                }
                                .accessibilityLabel("Show Queue")
                                .sheet(isPresented: $showingQueue) {
                                    PlaylistView()
                                        .environmentObject(playerViewModel)
                                }
                                
                        .accessibilityLabel("Show Queue")
                    }
                    .font(.title3)
                } else {
                    Spacer()
                    Text("No song selected")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Spacer()
                }
                
                Spacer()
            }
        }
    }
}

// MARK: - Custom Progress Slider
struct ProgressSlider: View {
    let value: Double
    let range: ClosedRange<Double>
    let onEditingChanged: (Bool) -> Void
    let onValueChanged: (Double) -> Void
    
    @State private var localValue: Double = 0
    @State private var isDragging: Bool = false
    @EnvironmentObject var playerViewModel: PlayerViewModel
    
    var body: some View {
        GeometryReader { geometry in
            let sliderWidth = geometry.size.width
            let knobSize: CGFloat = 20
            let progress = (isDragging ? localValue : value) / range.upperBound
            let knobOffset = progress * (sliderWidth - knobSize)
            
            ZStack(alignment: .leading) {
                // Track
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .cornerRadius(2)
                
                // Progress
                Rectangle()
                    .fill(Color.blue)
                    .frame(width: max(0, knobOffset + knobSize/2), height: 4)
                    .cornerRadius(2)
                
                // Knob
                Circle()
                    .fill(Color.blue)
                    .frame(width: knobSize, height: knobSize)
                    .offset(x: knobOffset)
                    .scaleEffect(isDragging ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: isDragging)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { dragValue in
                        if !isDragging {
                            isDragging = true
                            onEditingChanged(true)
                            // Pause progress updates
                            MusicPlayerService.shared.stopProgressTimer()
                        }
                        
                        let newProgress = max(0, min(1, dragValue.location.x / sliderWidth))
                        localValue = newProgress * range.upperBound
                    }
                    .onEnded { _ in
                        isDragging = false
                        onEditingChanged(false)
                        onValueChanged(localValue)
                        // Resume progress updates if playing
                        if playerViewModel.playerState == .playing {
                            MusicPlayerService.shared.startProgressTimer()
                        }
                    }
            )
        }
        .frame(height: 44)
        .onAppear {
            localValue = value
        }
        .onChange(of: value) { newValue in
            if !isDragging {
                localValue = newValue
            }
        }
    }
}
