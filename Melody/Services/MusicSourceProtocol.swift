
//
//  MusicSourceProtocol.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import Foundation
import Combine
import AVFoundation

// MARK: - Music Player Error
enum MusicPlayerError: Error {
    case invalidSongURL
    case audioPlayerFailure(Error)
}

// MARK: - Music Source Protocol
protocol MusicSourceProtocol {
    var audioPlayer: AVAudioPlayer? { get } // Added for seeking
    func loadSongs() -> AnyPublisher<[Song], Error>
    func playSong(_ song: Song) -> AnyPublisher<Void, Error>
    func pauseSong() -> AnyPublisher<Void, Error>
    func stopSong() -> AnyPublisher<Void, Error>
}

// MARK: - Local Music Source
class LocalMusicSource: MusicSourceProtocol {
    private(set) var audioPlayer: AVAudioPlayer?
    
    func loadSongs() -> AnyPublisher<[Song], Error> {
        // Mock local songs (assumes MP3 files in bundle)
        let songs = [
            Song(title: "Bohemian Rhapsody", artist: "Queen", duration: 355, albumArt: "🎵", source: .local, url: "bohemian_rhapsody.mp3"),
            Song(title: "Hotel California", artist: "Eagles", duration: 391, albumArt: "🎸", source: .local, url: "hotel_california.mp3"),
            Song(title: "Stairway to Heaven", artist: "Led Zeppelin", duration: 482, albumArt: "🎤", source: .local, url: "stairway_to_heaven.mp3"),
            Song(title: "Sweet Child O' Mine", artist: "Guns N' Roses", duration: 356, albumArt: "🤘", source: .local, url: "sweet_child_o_mine.mp3")
        ]
        
        return Just(songs)
            .delay(for: .milliseconds(500), scheduler: RunLoop.main)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func playSong(_ song: Song) -> AnyPublisher<Void, Error> {
        guard let urlString = song.url, let fileURL = Bundle.main.url(forResource: urlString.replacingOccurrences(of: ".mp3", with: ""), withExtension: "mp3") else {
            return Fail(error: MusicPlayerError.invalidSongURL).eraseToAnyPublisher()
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: fileURL)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            print("Playing local song: \(song.title)")
            return Just(())
                .delay(for: .milliseconds(200), scheduler: RunLoop.main)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } catch {
            print("Failed to play local song: \(error)")
            return Fail(error: MusicPlayerError.audioPlayerFailure(error)).eraseToAnyPublisher()
        }
    }
    
    func pauseSong() -> AnyPublisher<Void, Error> {
        guard let player = audioPlayer, player.isPlaying else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        player.pause()
        print("Pausing local song")
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func stopSong() -> AnyPublisher<Void, Error> {
        guard let player = audioPlayer else {
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        player.stop()
        audioPlayer = nil
        print("Stopping local song")
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - Spotify Music Source (Mock)
class SpotifyMusicSource: MusicSourceProtocol {
    var audioPlayer: AVAudioPlayer? { nil } // No player for mock
    
    func loadSongs() -> AnyPublisher<[Song], Error> {
        let songs = [
            Song(title: "Blinding Lights", artist: "The Weeknd", duration: 200, albumArt: "✨", source: .spotify, url: "spotify://song1"),
            Song(title: "Shape of You", artist: "Ed Sheeran", duration: 233, albumArt: "💫", source: .spotify, url: "spotify://song2"),
            Song(title: "Bad Guy", artist: "Billie Eilish", duration: 194, albumArt: "😈", source: .spotify, url: "spotify://song3"),
            Song(title: "Watermelon Sugar", artist: "Harry Styles", duration: 174, albumArt: "🍉", source: .spotify, url: "spotify://song4")
        ]
        
        return Just(songs)
            .delay(for: .milliseconds(800), scheduler: RunLoop.main)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func playSong(_ song: Song) -> AnyPublisher<Void, Error> {
        print("Playing Spotify song: \(song.title)")
        return Just(())
            .delay(for: .milliseconds(300), scheduler: RunLoop.main)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func pauseSong() -> AnyPublisher<Void, Error> {
        print("Pausing Spotify song")
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func stopSong() -> AnyPublisher<Void, Error> {
        print("Stopping Spotify song")
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - Music Source Factory
class MusicSourceFactory {
    static func createSource(for type: MusicSource) -> MusicSourceProtocol {
        switch type {
        case .local:
            return LocalMusicSource()
        case .spotify:
            return SpotifyMusicSource()
        }
    }
}

