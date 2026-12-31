//
//  AudioService.swift
//  GhostPoint
//
//  Created by Roberto Ramirez on 12/31/26.
//


import Foundation
import AVFoundation

@MainActor
final class AudioService {

    private var players: [String: AVAudioPlayer] = [:]

    func prepareSound(
        named name: String,
        withExtension fileExtension: String
    ) throws {
        let key = "\(name).\(fileExtension)"

        // Avoid loading the same sound more than once.
        guard players[key] == nil else { return }

        guard let url = Bundle.main.url(
            forResource: name,
            withExtension: fileExtension
        ) else {
            throw AudioServiceError.soundNotFound(key)
        }

        let player = try AVAudioPlayer(contentsOf: url)
        player.prepareToPlay()

        players[key] = player
    }

    func playSound(
        named name: String,
        withExtension fileExtension: String
    ) throws {
        let key = "\(name).\(fileExtension)"

        guard let player = players[key] else {
            throw AudioServiceError.soundNotPrepared(key)
        }

        // Restart from the beginning if the sound is already playing.
        player.currentTime = 0

        guard player.play() else {
            throw AudioServiceError.playbackFailed(key)
        }
    }
}

enum AudioServiceError: LocalizedError {
    case soundNotFound(String)
    case soundNotPrepared(String)
    case playbackFailed(String)

    var errorDescription: String? {
        switch self {
        case .soundNotFound(let name):
            return "Audio file not found: \(name)"
        case .soundNotPrepared(let name):
            return "Audio file was not prepared: \(name)"
        case .playbackFailed(let name):
            return "Could not play audio: \(name)"
        }
    }
}