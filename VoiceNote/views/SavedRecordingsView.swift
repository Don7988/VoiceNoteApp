//
//  SavedRecordingsView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI

struct SavedRecordingsView: View {
    let audioItem: AudioLIstViewModel
    @EnvironmentObject var recorderService: AudioRecorderService
    @State private var showDeletePopover = false
    
    private var isPlayingThis: Bool {
        recorderService.isPlaying && recorderService.currentlyPlayingID == audioItem.id
    }
    
    var body: some View{
        
        VStack{
            HStack{
                Text("\(audioItem.formattedDate), \(audioItem.formattedTime)")
                    .font(.system(size: 14, weight:.light))
                Spacer()
            }
            HStack{
                Text(audioItem.title)
                    .font(.system(size: 20,weight: .bold))
                Spacer()
            }
            HStack{
                RoundedRectangle(cornerRadius: 20)
                    .frame(width: 100, height: 40)
                    .foregroundColor(.gray.opacity(0.2))
                    .shadow(radius: 5)
                    .overlay{
                        HStack{
                            Image(systemName: isPlayingThis ? "stop.fill" : "play.fill")
                            Text(audioItem.formattedDuration)
                        }
                    }
                    .onTapGesture {
                        recorderService.playAudio(for: audioItem)
                    }
                Spacer()
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "text.page")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "pencil.and.outline")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "paperplane")
                    }
                Circle()
                    .frame(width: 40, height: 40)
                    .foregroundStyle(.gray.opacity(0.2))
                    .overlay{
                        Image(systemName: "ellipsis")
                    }
                    .onTapGesture {
                        showDeletePopover = true
                    }
                    .popover(isPresented: $showDeletePopover) {
                        Button(role: .destructive) {
                            showDeletePopover = false
                            withAnimation {
                                recorderService.deleteRecording(audioItem)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                                .foregroundStyle(.red)
                        }
                        .padding()
                        .presentationCompactAdaptation(.popover)
                    }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom,20)
    }
}

#Preview {
    SavedRecordingsView(
        audioItem: AudioLIstViewModel(
            title: "Meeting Notes",
            recordedAt: Date(),
            audioDuration: 125
        )
    )
    .environmentObject(AudioRecorderService())
}
