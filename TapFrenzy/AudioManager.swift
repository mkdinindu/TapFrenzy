//
//  AudioManager.swift
//  TapFrenzy
//
//  Created by COBSCCOMP252P-010 on 2026-11-29.
//

import AVFoundation

@MainActor
final class AudioManager{
    static let shared = AudioManager()
    private var players: [String: AVAudioPlayer] = [:]
    
    private init(){}
    
    func preload(_ sounds: [String]) {
        for sound in sounds {
            guard let url = Bundle.main.url(
                forResource: sound,
                withExtension: "wav"
            ) else {
                print("Missing: \(sound)")
                continue
            }
            
            do{
                let player = try AVAudioPlayer(contentsOf: url)
                player.prepareToPlay()
                players[sound] = player
            } catch{
                print("Failed to load \(sound): \(error)")
            }
        }
    }
    func play(_ sound: String) {
            guard let player = players[sound] else {
                return
            }

            player.currentTime = 0
            player.play()
    }

    func stop(_ sound: String) {
        players[sound]?.stop()
    }
}
