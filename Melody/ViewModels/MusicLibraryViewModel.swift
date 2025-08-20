// File: MusicLibraryViewModel.swift
import Foundation
import Combine

class MusicLibraryViewModel: ObservableObject {
    @Published var localSongs: [Song] = []
    @Published var spotifySongs: [Song] = []
    @Published var isLoadingLocal: Bool = false
    @Published var isLoadingSpotify: Bool = false
    @Published var selectedSource: MusicSource = .local
    
    private var cancellables = Set<AnyCancellable>()
    private let localSource = LocalMusicSource()
    private let spotifySource = SpotifyMusicSource()
    
    init() {
        loadSongs()
    }
    
    var currentSongs: [Song] {
        switch selectedSource {
        case .local: return localSongs
        case .spotify: return spotifySongs
        }
    }
    
    var isLoading: Bool {
        switch selectedSource {
        case .local: return isLoadingLocal
        case .spotify: return isLoadingSpotify
        }
    }
    
    func loadSongs() {
        loadLocalSongs()
        loadSpotifySongs()
    }
    
    private func loadLocalSongs() {
        isLoadingLocal = true
        localSource.loadSongs()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoadingLocal = false
                    if case .failure(let error) = completion {
                        print("Failed to load local songs: \(error)")
                    }
                },
                receiveValue: { [weak self] songs in
                    self?.localSongs = songs
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadSpotifySongs() {
        isLoadingSpotify = true
        spotifySource.loadSongs()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoadingSpotify = false
                    if case .failure(let error) = completion {
                        print("Failed to load Spotify songs: \(error)")
                    }
                },
                receiveValue: { [weak self] songs in
                    self?.spotifySongs = songs
                }
            )
            .store(in: &cancellables)
    }
    
    func selectSource(_ source: MusicSource) {
        selectedSource = source
    }
    
    func playSong(_ song: Song, in playlist: [Song]) {
        let player = MusicPlayerService.shared
        if let index = playlist.firstIndex(of: song) {
            player.setPlaylist(playlist, startIndex: index)
            player.play()
        }
    }
    
    func addToQueue(_ song: Song) {
        DispatchQueue.main.async {
            let player = MusicPlayerService.shared
            if player.playlist.isEmpty {
                player.setPlaylist([song], startIndex: 0)
                player.play()
            } else {
                player.addToPlaylist(song)
            }
            player.objectWillChange.send()
        }
    }
}
