//
//  AudioRecorderService.swift
//  VoiceNote
//
//  Created by Don Dominic on 03/07/26.
//

import SwiftUI
import AVFoundation
import Combine

@MainActor
final class AudioRecorderService: NSObject, ObservableObject {
    
    // MARK: - Published State
    @Published var isRecording = false
    @Published var isPaused = false
    @Published var isPlaying = false
    @Published var currentlyPlayingID: UUID?
    @Published var audioLevel: CGFloat = 0.0
    @Published var elapsedTime: TimeInterval = 0
    @Published var recordings: [AudioLIstViewModel] = []
    
    // MARK: - Private
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meterTimer: Timer?
    private var startTime: Date?
    private var pause: TimeInterval = 0
    
    // MARK: - Directory
    
    private var recordingsDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("VoiceNotes")
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    private var metadataFileURL: URL {
        recordingsDirectory.appendingPathComponent("metadata.json")
    }
    
    // MARK: - Metadata Persistence
    
    private struct RecordingMetadata: Codable {
        let fileName: String
        let title: String
        let recordedAt: Date
    }
    
    private func loadMetadata() -> [RecordingMetadata] {
        guard let data = try? Data(contentsOf: metadataFileURL),
              let metadata = try? JSONDecoder().decode([RecordingMetadata].self, from: data)
        else { return [] }
        return metadata
    }
    
    private func saveMetadata() {
        let metadata = recordings.compactMap { recording -> RecordingMetadata? in
            guard let url = recording.fileURL else { return nil }
            return RecordingMetadata(
                fileName: url.lastPathComponent,
                title: recording.title,
                recordedAt: recording.recordedAt
            )
        }
        if let data = try? JSONEncoder().encode(metadata) {
            try? data.write(to: metadataFileURL)
        }
    }
    
    // MARK: - Lifecycle
    
    override init() {
        super.init()
        loadSavedRecordings()
    }
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        await AVAudioApplication.requestRecordPermission()
    }
    
    // MARK: - Recording
    
    func startRecording() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            
            let fileName = "recording_\(Date().timeIntervalSince1970).m4a"
            let url = recordingsDirectory.appendingPathComponent(fileName)
            
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.isMeteringEnabled = true
            recorder?.prepareToRecord()
            recorder?.record()
            
            isRecording = true
            isPaused = false
            startTime = Date()
            elapsedTime = 0
            pause = 0
            startMetering()
        } catch {
            print("Failed to start recording")
        }
    }
    
    func stopRecording() {
        guard let recorder else { return }
        
        let url = recorder.url
        let duration = recorder.currentTime
        
        recorder.stop()
        self.recorder = nil
        isRecording = false
        isPaused = false
        stopMetering()
        audioLevel = 0.0
        elapsedTime = 0
        pause = 0
        
        // Create a new recording entry
        let title = "Voice Note \(recordings.count + 1)"
        let newRecording = AudioLIstViewModel(title: title,recordedAt: Date(),audioDuration: duration,fileURL: url)
        recordings.insert(newRecording, at: 0)
        saveMetadata()
    }
    
    func pauseRecording() {
        guard let recorder, recorder.isRecording else { return }
        recorder.pause()
        isPaused = true
        if let startTime {
            pause += Date().timeIntervalSince(startTime)
        }
        startTime = nil
        stopMetering()
        audioLevel = 0.0
    }
    
    func resumeRecording() {
        guard let recorder, !recorder.isRecording else { return }
        recorder.record()
        isPaused = false
        startTime = Date()
        startMetering()
    }
    
    func togglePause() {
        if isPaused {
            resumeRecording()
        } else {
            pauseRecording()
        }
    }
    
    // MARK: - Playback
    
    func playAudio(for recording: AudioLIstViewModel) {
        guard let url = recording.fileURL else { return }
        
        // If already playing this recording, stop it
        if isPlaying && currentlyPlayingID == recording.id {
            stopPlayback()
            return
        }
        
        // Stop any current playback
        stopPlayback()
        
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            
            player = try AVAudioPlayer(contentsOf: url)
            player?.delegate = self
            player?.play()
            isPlaying = true
            currentlyPlayingID = recording.id
        } catch {
            print("Playback failed:", error.localizedDescription)
        }
    }
    
    func stopPlayback() {
        player?.stop()
        player = nil
        isPlaying = false
        currentlyPlayingID = nil
    }
    
    // MARK: - Delete
    
    func deleteRecording(_ recording: AudioLIstViewModel) {
        if let url = recording.fileURL {
            try? FileManager.default.removeItem(at: url)
        }
        recordings.removeAll { $0.id == recording.id }
        saveMetadata()
    }
    
    // MARK: - Load Saved
    
    func loadSavedRecordings() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: recordingsDirectory,
            includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles]
        ) else { return }
        
        let m4aFiles = files.filter { $0.pathExtension == "m4a" }
            .sorted { ($0.lastPathComponent) > ($1.lastPathComponent) }
        
        let metadata = loadMetadata()
        
        var loaded: [AudioLIstViewModel] = []
        for (index, file) in m4aFiles.enumerated() {
            let fileName = file.lastPathComponent
            
            let savedMeta = metadata.first { $0.fileName == fileName }
            let title = savedMeta?.title ?? "Voice Note \(m4aFiles.count - index)"
            let recordedAt = savedMeta?.recordedAt ?? (
                (try? fm.attributesOfItem(atPath: file.path))?[.creationDate] as? Date ?? Date()
            )
            
            let duration: TimeInterval
            if let player = try? AVAudioPlayer(contentsOf: file) {
                duration = player.duration
            } else {
                duration = 0
            }
            
            loaded.append(AudioLIstViewModel(
                title: title,
                recordedAt: recordedAt,
                audioDuration: duration,
                fileURL: file
            ))
        }
        
        recordings = loaded
    }
    
    // MARK: - Metering
    
    private func startMetering() {
        meterTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task {
                if let self = self{
                    await self.updateLevel()
                }
            }
        }
    }
    
    private func stopMetering() {
        meterTimer?.invalidate()
        meterTimer = nil
    }
    
    private func updateLevel() {
        guard let recorder, recorder.isRecording else { return }
        recorder.updateMeters()
        
        // Update elapsed time (paused time + current segment)
        if let startTime {
            elapsedTime = pause + Date().timeIntervalSince(startTime)
        }
        
        // Update audio level
        let db = recorder.averagePower(forChannel: 0)
        let minDb: Float = -50
        let normalized: Float
        if db < minDb {
            normalized = 0
        } else {
            normalized = (db - minDb) / (0 - minDb)
        }
        audioLevel = audioLevel * 0.6 + CGFloat(normalized) * 0.4
    }
}

// MARK: - AVAudioPlayerDelegate

extension AudioRecorderService: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            self.isPlaying = false
            self.currentlyPlayingID = nil
            self.player = nil
        }
    }
}
