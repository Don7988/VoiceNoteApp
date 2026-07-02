//
//  RecordBtnView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct RecordBtnView: View {
    @State var progress: CGFloat = 0
    @Binding var playPause: Bool
    @Binding var isRecording: Bool
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: geometry.size.height / 2)
                    .fill(Color.gray.opacity(0.2))
                if isRecording {
                    AnimatedWaveView()
                        .frame(width: geometry.size.width,
                               height: geometry.size.height)
                        .opacity(playPause ? 1 : 0.2)
                    HStack {
                        Image(systemName: playPause ? "pause" : "play.fill")
                            .resizable()
                            .bold()
                            .frame(width: 14, height: 14)
                            .scaledToFit()
                        Text("Time")
                    }
                    
                }
            }
            .clipShape(
                RoundedRectangle(cornerRadius: geometry.size.height / 2)
            )
        }
    }
    private func startWaveAnimation() {
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            progress = 1
        }
    }
}
