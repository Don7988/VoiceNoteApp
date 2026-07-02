//
//  RecordBtnView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct RecordBtnView: View {
    @State private var progress: CGFloat = 0
    var body: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: geometry.size.height/2)
                .overlay{
                    WaveShape(progress: progress)
                        .fill(Color.blue.opacity(0.6))
                        .onAppear {
                            startWaveAnimation()
                        }
                }
            
        }
        
    }
    private func startWaveAnimation() {
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
            progress = 1
        }
    }
}


struct WaveShape: Shape {
    var progress: CGFloat

    // Enables smooth animation when `progress` changes
    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let waveHeight = rect.height * 0.35
        let waveWidth = rect.width * 1.5
        let midY = rect.height * 0.6
        var path = Path()

        path.move(to: CGPoint(x: -waveWidth * (1 - progress), y: midY))

        path.addQuadCurve(
            to: CGPoint(x: waveWidth * (0.25 - progress), y: midY - waveHeight),
            control: CGPoint(x: -waveWidth * (0.75 - progress), y: midY - waveHeight * 1.6)
        )

        path.addQuadCurve(
            to: CGPoint(x: waveWidth * (0.75 - progress), y: midY + waveHeight * 0.6),
            control: CGPoint(x: -waveWidth * (0.25 - progress), y: midY + waveHeight * 1.6)
        )

        path.addQuadCurve(
            to: CGPoint(x: waveWidth * (1.25 - progress), y: midY),
            control: CGPoint(x: waveWidth * (0.75 - progress), y: midY + waveHeight * 1.6)
        )

        path.addLine(to: CGPoint(x: rect.maxX + waveWidth, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX - waveWidth, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}
