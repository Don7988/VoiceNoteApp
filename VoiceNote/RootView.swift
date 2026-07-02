//
//  RootView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//


import SwiftUI

struct RootView: View {
    @State private var appName: String = "Voice Note"
    @State private var search: String = ""
    
    @State private var showSplash = true
    var body: some View {
        NavigationStack{
            Group{
                if showSplash{
                    SplashView(showSplash: $showSplash)
                }else{
                    VoiceNoteView(appName: $appName, searchText: $search)
                }
            }
            .navigationBarBackButtonHidden(true)
        }
    }
}
