//
//  Song.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//


import Foundation

// MARK: - Song Model
struct Song: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let artist: String
    let duration: TimeInterval
    let albumArt: String
    let source: MusicSource
    let url: String?
    
    static func == (lhs: Song, rhs: Song) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Music Source Enum
enum MusicSource: String, CaseIterable {
    case local = "Local"
    case spotify = "Spotify"
    
    var iconName: String {
        switch self {
        case .local:
            return "music.note"
        case .spotify:
            return "music.note.list"
        }
    }
}

// MARK: - Player State
enum PlayerState {
    case stopped
    case playing
    case paused
    case loading
}

// MARK: - Player Progress
struct PlayerProgress {
    let currentTime: TimeInterval
    let duration: TimeInterval
    
    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }
    
    var currentTimeString: String {
        formatTime(currentTime)
    }
    
    var durationString: String {
        formatTime(duration)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}