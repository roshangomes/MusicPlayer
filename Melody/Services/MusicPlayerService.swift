//
//  MusicPlayerService.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import Foundation
import Combine
import AVFoundation

// MARK: - Music Player Service (Singleton)
class MusicPlayerService: ObservableObject {
    /// Shared singleton instance
    static let shared = MusicPlayerService()
    
    // MARK: - Published Properties
    @Published var currentSong: Song?
    @Published var playerState: PlayerState = .stopped
    @Published var progress: PlayerProgress = PlayerProgress(currentTime: 0, duration: 0)
    @Published var playlist: [Song] = []
    @Published var currentIndex: Int = 0
    @Published var isShuffleEnabled: Bool = false
    @Published var repeatMode: RepeatMode = .none
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private var progressTimer: AnyCancellable?
    private var currentSource: MusicSourceProtocol?
    private let audioSession = AVAudioSession.sharedInstance()
    
    enum RepeatMode: CaseIterable {
        case none, one, all
        
        var iconName: String {
            switch self {
            case .none: return "repeat"
            case .one: return "repeat.1"
            case .all: return "repeat"
            }
        }
    }
    
    private init() {
        setupAudioSession()
    }
    
    // MARK: - Audio Session Setup
    /// Configures the audio session for playback
    private func setupAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
            objectWillChange.send()
        }
    }
    
    // MARK: - Playlist Management
    /// Sets the playlist and selects a starting song
    func setPlaylist(_ songs: [Song], startIndex: Int = 0) {
        guard !songs.isEmpty else { return }
        playlist = songs
        currentIndex = max(0, min(startIndex, songs.count - 1))
        currentSong = songs[currentIndex]
    }
    
    /// Adds a song to the playlist
    func addToPlaylist(_ song: Song) {
        playlist.append(song)
    }
    
    /// Removes a song from the playlist at the specified index
    func removeFromPlaylist(at index: Int) {
        guard index < playlist.count else { return }
        playlist.remove(at: index)
        if index == currentIndex && !playlist.isEmpty {
            currentSong = playlist[min(currentIndex, playlist.count - 1)]
        } else if index < currentIndex {
            currentIndex -= 1
        } else if playlist.isEmpty {
            currentSong = nil
            playerState = .stopped
            stopProgressTimer()
        }
    }
    
    /// Moves a song within the playlist
    func movePlaylistItem(from source: IndexSet, to destination: Int) {
        playlist.move(fromOffsets: source, toOffset: destination)
        if let sourceIndex = source.first {
            if sourceIndex == currentIndex {
                currentIndex = destination > sourceIndex ? destination - 1 : destination
            }
        }
    }
    
    // MARK: - Playback Control
    /// Plays the current song
    func play() {
        guard let song = currentSong else {
            playerState = .stopped
            objectWillChange.send()
            return
        }
        
        playerState = .loading
        currentSource = MusicSourceFactory.createSource(for: song.source)
        
        currentSource?.playSong(song)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        print("Play error: \(error)")
                        self?.playerState = .stopped
                        self?.objectWillChange.send()
                    }
                },
                receiveValue: { [weak self] in
                    self?.playerState = .playing
                    self?.startProgressTimer()
                }
            )
            .store(in: &cancellables)
    }
    
    /// Pauses the current song
    func pause() {
        guard playerState == .playing else { return }
        
        currentSource?.pauseSong()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Pause error: \(error)")
                    }
                },
                receiveValue: { [weak self] in
                    self?.playerState = .paused
                    self?.stopProgressTimer()
                }
            )
            .store(in: &cancellables)
    }
    
    /// Stops playback
    func stop() {
        currentSource?.stopSong()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("Stop error: \(error)")
                    }
                },
                receiveValue: { [weak self] in
                    self?.playerState = .stopped
                    self?.stopProgressTimer()
                    self?.progress = PlayerProgress(currentTime: 0, duration: self?.currentSong?.duration ?? 0)
                }
            )
            .store(in: &cancellables)
    }
    
    /// Skips to the next song in the playlist
    func skipNext() {
        guard !playlist.isEmpty else { return }
        
        if isShuffleEnabled {
            currentIndex = Int.random(in: 0..<playlist.count)
        } else {
            currentIndex = (currentIndex + 1) % playlist.count
        }
        
        currentSong = playlist[currentIndex]
        if playerState == .playing {
            play()
        }
    }
    
    /// Skips to the previous song or restarts the current one
    func skipPrevious() {
        guard !playlist.isEmpty else { return }
        
        if progress.currentTime > 3.0 {
            progress = PlayerProgress(currentTime: 0, duration: currentSong?.duration ?? 0)
            if playerState == .playing {
                play()
            }
        } else {
            currentIndex = currentIndex > 0 ? currentIndex - 1 : playlist.count - 1
            currentSong = playlist[currentIndex]
            if playerState == .playing {
                play()
            }
        }
    }
    
    /// Toggles shuffle mode
    func toggleShuffle() {
        isShuffleEnabled.toggle()
    }
    
    /// Cycles through repeat modes
    func toggleRepeat() {
        switch repeatMode {
        case .none:
            repeatMode = .one
        case .one:
            repeatMode = .all
        case .all:
            repeatMode = .none
        }
    }
    
    // MARK: - Progress Timer
    /// Starts the progress update timer
    func startProgressTimer() {
        stopProgressTimer()
        
        progressTimer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateProgress()
            }
    }
    
    /// Stops the progress update timer
    func stopProgressTimer() {
        progressTimer?.cancel()
        progressTimer = nil
    }
    
    /// Updates playback progress
    private func updateProgress() {
        guard let song = currentSong, playerState == .playing else { return }
        
        // Use AVAudioPlayer's currentTime for local songs, otherwise use timer-based progress
        let newTime: TimeInterval
        if song.source == .local, let player = (currentSource as? LocalMusicSource)?.audioPlayer, player.isPlaying {
            newTime = min(player.currentTime, song.duration)
        } else {
            newTime = min(progress.currentTime + 0.1, song.duration)
        }
        
        progress = PlayerProgress(currentTime: newTime, duration: song.duration)
        
        if newTime >= song.duration {
            handleSongCompletion()
        }
    }
    
    /// Handles song completion based on repeat mode
    private func handleSongCompletion() {
        switch repeatMode {
        case .one:
            progress = PlayerProgress(currentTime: 0, duration: currentSong?.duration ?? 0)
            play()
        case .all, .none:
            if currentIndex < playlist.count - 1 || repeatMode == .all {
                skipNext()
            } else {
                stop()
            }
        }
    }
    
    /// Seeks to a specific time in the current song
    func seek(to time: TimeInterval) {
        guard let song = currentSong else { return }
        let clampedTime = max(0, min(time, song.duration))
        progress = PlayerProgress(currentTime: clampedTime, duration: song.duration)
        
        if song.source == .local, let player = (currentSource as? LocalMusicSource)?.audioPlayer {
            player.currentTime = clampedTime
            if playerState == .playing && !player.isPlaying {
                player.play()
            }
        } else if song.source == .spotify {
            // For Spotify, you might need to call an API to seek (mocked here)
            print("Seeking Spotify song to \(clampedTime) seconds")
        }
    }
}
