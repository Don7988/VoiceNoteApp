//
//  AudioLIstViewModel.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import Foundation

struct AudioLIstViewModel: Identifiable {
    let id = UUID()
    let title: String
    let recordedAt: Date
    let audioDuration: TimeInterval
    
    var formattedDate: String {
        recordedAt.formatted(
            .dateTime
                .day()
                .month(.abbreviated)
                .year()
        )
    }
    var formattedTime: String {
        recordedAt.formatted(
            .dateTime
                .hour()
                .minute()
        )
    }

    var formattedDuration: String {
        let minutes = Int(audioDuration) / 60
        let seconds = Int(audioDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
