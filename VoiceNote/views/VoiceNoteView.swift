//
//  VoiceNoteView.swift
//  VoiceNote
//
//  Created by Don Dominic on 02/07/26.
//

import SwiftUI
import AVFoundation

struct VoiceNoteView: View {
    
    @Binding var appName: String
    @State var searchText: String
    @State var showAlert: Bool = false
    var screenSpacing: CGFloat = 20
    
    @StateObject private var recorderService = AudioRecorderService()
    
    private var filteredRecordings: [AudioLIstViewModel] {
        if searchText.isEmpty {
            return recorderService.recordings
        }
        return recorderService.recordings.filter {
            $0.title.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        GeometryReader { geo in
            
            VStack {
                Spacer()
                    .frame(height: 10)
                HStack {
                    Spacer()
                    Image(systemName: "plus")
                        .padding(.horizontal, 5)
                    Image(systemName: "calendar")
                        .padding(.horizontal, 5)
                    Image(systemName: "square.2.layers.3d.bottom.filled")
                        .padding(.horizontal, 5)
                    Spacer()
                        .frame(width: screenSpacing)
                }
                HStack {
                    Text(appName)
                        .padding(.leading, screenSpacing)
                        .font(.system(size: 30, weight: .bold))
                    Spacer()
                }
                ZStack {
                    RoundedRectangle(cornerRadius: 25)
                        .foregroundStyle(.gray)
                        .opacity(0.3)
                        .frame(height: 50)
                        .padding(.horizontal, screenSpacing)
                    HStack {
                        TextField("", text: $searchText, prompt: Text("Search"))
                            .padding(.leading, 35)
                        RoundedRectangle(cornerRadius: 20)
                            .frame(width: 90, height: 35)
                            .padding(.trailing, 30)
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                            .overlay(content: {
                                HStack {
                                    Spacer()
                                        .frame(width: 5)
                                    Image(.aiLogo)
                                        .resizable()
                                        .frame(width: 20, height: 20)
                                    Text("Ask AI")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(Color.black)
                                    Spacer()
                                }
                                .onTapGesture {
                                    showAlert = true
                                }
                            })
                    }
                }
                .padding(.bottom, screenSpacing)
                
                List {
                    if recorderService.recordings.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "waveform")
                                .font(.system(size: 40))
                                .foregroundStyle(.gray.opacity(0.5))
                            Text("No recordings yet")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 60)
                    } else if filteredRecordings.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundStyle(.gray.opacity(0.5))
                            Text("No results for \"\(searchText)\"")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 60)
                    } else {
                        ForEach(filteredRecordings) { recording in
                            SavedRecordingsView(audioItem: recording)
                        }
                        .onDelete(perform: deleteItems)
                    }
                }
                Spacer()
                
                if recorderService.isRecording {
                    RecordBtnView(
                        isRecording: .constant(true),
                        isPaused: recorderService.isPaused,
                        elapsedTime: recorderService.elapsedTime,
                        audioLevel: recorderService.audioLevel,
                        onPauseTapped: {
                            recorderService.togglePause()
                        }
                    )
                    .frame(width: geo.size.width / 1.5, height: 50)
                }
                
                RoundedRectangle(cornerRadius: 25)
                    .frame(width: geo.size.width / 1.5, height: 50)
                    .foregroundStyle(recorderService.isRecording ? Color.green.opacity(0.6) : Color.black)
                    .overlay {
                        Text(recorderService.isRecording ? "Done" : "Record")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .padding(.bottom, 20)
                    .onTapGesture {
                        withAnimation(.linear(duration: 0.3)) {
                            if recorderService.isRecording {
                                recorderService.stopRecording()
                            } else {
                                Task {
                                    let granted = await recorderService.requestPermission()
                                    if granted {
                                        recorderService.startRecording()
                                    }
                                }
                            }
                        }
                    }
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text("This feature is not available"), dismissButton: .cancel())
            }
            .environmentObject(recorderService)
        }
    }
    private func deleteItems(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { filteredRecordings[$0] }
        for item in itemsToDelete {
            recorderService.deleteRecording(item)
        }
    }
}

#Preview {
    VoiceNoteView(appName: .constant("Voice Note"), searchText: "")
}
