//
//  PlayerViewModel.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//


// File: PlayerViewModel.swift
import Foundation
import Combine

class PlayerViewModel: ObservableObject {
    @Published var currentSong: Song?
    @Published var playerState: PlayerState = .stopped
    @Published var progress: PlayerProgress = PlayerProgress(currentTime: 0, duration: 0)
    @Published var isShuffleEnabled: Bool = false
    @Published var repeatMode: MusicPlayerService.RepeatMode = .none
    
    private var cancellables = Set<AnyCancellable>()
    private let playerService = MusicPlayerService.shared
    
    init() {
        bindToPlayerService()
    }
    
    private func bindToPlayerService() {
        playerService.$currentSong
            .assign(to: \.currentSong, on: self)
            .store(in: &cancellables)
        
        playerService.$playerState
            .assign(to: \.playerState, on: self)
            .store(in: &cancellables)
        
        playerService.$progress
            .assign(to: \.progress, on: self)
            .store(in: &cancellables)
        
        playerService.$isShuffleEnabled
            .assign(to: \.isShuffleEnabled, on: self)
            .store(in: &cancellables)
        
        playerService.$repeatMode
            .assign(to: \.repeatMode, on: self)
            .store(in: &cancellables)
    }
    
    var isPlaying: Bool {
        playerState == .playing
    }
    
    var playButtonIcon: String {
        switch playerState {
        case .loading: return "hourglass"
        case .playing: return "pause.fill"
        default: return "play.fill"
        }
    }
    
    func togglePlayPause() {
        isPlaying ? playerService.pause() : playerService.play()
    }
    
    func skipNext() { playerService.skipNext() }
    func skipPrevious() { playerService.skipPrevious() }
    func toggleShuffle() { playerService.toggleShuffle() }
    func toggleRepeat() { playerService.toggleRepeat() }
    func seek(to time: TimeInterval) { playerService.seek(to: time) }
}