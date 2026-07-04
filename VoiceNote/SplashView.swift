//
//  SplashView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct SplashView: View {
    @Binding var showSplash: Bool
    
    var body: some View {
        ZStack{
            Color.black.ignoresSafeArea()
            VStack{
                Image(systemName: "waveform")
                    .font(.system(size: 80))
                    .foregroundStyle(Color.white)
                Text("Voice Note")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(Color.white)
            }
        }
        .onAppear(){
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation{
                    showSplash = false
                }
            }
        }
    }
}
