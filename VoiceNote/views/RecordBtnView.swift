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
            ZStack {
                RoundedRectangle(cornerRadius: geometry.size.height / 2)
                    .fill(Color.gray.opacity(0.2))

                AnimatedWaveView()
                    .frame(width: geometry.size.width,
                           height: geometry.size.height)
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
