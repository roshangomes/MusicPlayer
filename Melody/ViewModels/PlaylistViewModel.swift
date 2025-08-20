//
//  PlaylistViewModel.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//


// File: PlaylistViewModel.swift
import Foundation
import Combine

class PlaylistViewModel: ObservableObject {
    @Published var playlist: [Song] = []
    @Published var currentIndex: Int = 0
    
    private var cancellables = Set<AnyCancellable>()
    private let playerService = MusicPlayerService.shared
    
    init() {
        bindToPlayerService()
    }
    
    func bindToPlayerService() {
        playerService.$playlist
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newPlaylist in
                self?.playlist = newPlaylist
            }
            .store(in: &cancellables)
        
        playerService.$currentIndex
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newIndex in
                self?.currentIndex = newIndex
            }
            .store(in: &cancellables)
    }
    
    func removeSong(at index: Int) {
        playerService.removeFromPlaylist(at: index)
    }
    
    func moveSong(from source: IndexSet, to destination: Int) {
        playerService.movePlaylistItem(from: source, to: destination)
    }
    
    func playSong(at index: Int) {
        guard index < playlist.count else { return }
        playerService.currentIndex = index
        playerService.currentSong = playlist[index]
        playerService.play()
    }
}