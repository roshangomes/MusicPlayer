//
//  ContentView.swift
//  Melody
//
//  Created by Steve on 05/08/25.
//

import SwiftUI

// MARK: - Content View
struct ContentView: View {
    @EnvironmentObject var playerViewModel: PlayerViewModel
       @EnvironmentObject var libraryViewModel: MusicLibraryViewModel
       @EnvironmentObject var playlistViewModel: PlaylistViewModel
    var body: some View {
        TabView {
            MusicLibraryView()
                .tabItem {
                    Image(systemName: "music.note.list")
                    Text("Library")
                }
            
            NowPlayingView()
                .tabItem {
                    Image(systemName: "play.circle.fill")
                    Text("Now Playing")
                }
            
            PlaylistView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Queue")
                }
        }
        .overlay(
            VStack {
                Spacer()
                MiniPlayerView()
                    .opacity(playerViewModel.currentSong != nil ? 1 : 0)
                                   .frame(height: playerViewModel.currentSong != nil ? nil : 0)
            }
        )
        .environmentObject(playerViewModel)
    }
}

#Preview {
    ContentView()
}
