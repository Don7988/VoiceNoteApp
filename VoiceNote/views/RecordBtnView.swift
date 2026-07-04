//
//  RecordBtnView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct RecordBtnView: View {
    @Binding var isRecording: Bool
    var isPaused: Bool = false
    var elapsedTime: TimeInterval = 0
    var audioLevel: CGFloat = 0.5
    var onPauseTapped: (() -> Void)?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                RoundedRectangle(cornerRadius: geometry.size.height / 2)
                    .fill(Color.gray.opacity(0.2))
                if isRecording {
                    AnimatedWaveView(amplitude: isPaused ? 0.05 : audioLevel)
                        .frame(width: geometry.size.width,
                               height: geometry.size.height)
                        .opacity(isPaused ? 0.2 : 1)
                    HStack(spacing: 12) {
                        // Pause/Resume button
                        Image(systemName: isPaused ? "play.fill" : "pause.fill")
                            .resizable()
                            .frame(width: 12, height: 12)
                            
                        // Timer
                        Text(formattedTime)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white)
                    }
                }
            }
            .onTapGesture {
                onPauseTapped?()
            }
            .clipShape(
                RoundedRectangle(cornerRadius: geometry.size.height / 2)
            )
        }
    }
    
    private var formattedTime: String {
        let minutes = Int(elapsedTime) / 60
        let seconds = Int(elapsedTime) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    private var blinkOpacity: Double {
        // Simple always-on for non-paused state; animation handled by the wave
        1.0
    }
}
