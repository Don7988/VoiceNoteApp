//
//  AnimatedWaveView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct AnimatedWaveView: View {
    var amplitude: CGFloat = 0.5

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let phase = phase(for: timeline.date)
                let width = size.width
                let height = size.height
                guard width > 0, height > 0 else { return }

                let midHeight = height * 0.6
                let waveHeight = height * 0.25 * amplitude

                let backPath = wavePath(width: width, height: height,midHeight: midHeight,waveHeight: waveHeight * 0.8,frequency: 5.0,phase: phase * 1.5)
                context.fill(backPath, with: .color(Color.cyan.opacity(0.9)))

            }
        }
    }
    private func phase(for date: Date) -> CGFloat {
        CGFloat(date.timeIntervalSinceReferenceDate)
            .truncatingRemainder(dividingBy: 1000) * 2.0
    }

    private func wavePath(width: CGFloat,height: CGFloat,midHeight: CGFloat,waveHeight: CGFloat,frequency: CGFloat,phase: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: height))
        path.addLine(to: CGPoint(x: 0, y: midHeight))

        let step: CGFloat = 2
        var x: CGFloat = 0
        while x <= width {
            let relativeX = x / width
            let sin = sin((relativeX * .pi * frequency) + phase)
            let y = midHeight + (sin * waveHeight)
            path.addLine(to: CGPoint(x: x, y: y))
            x += step
        }
        path.addLine(to: CGPoint(x: width, y: height))
        path.closeSubpath()
        return path
    }
}

#Preview {
    AnimatedWaveView(amplitude: 0.6)
        .frame(height: 200)
        .padding()
}
