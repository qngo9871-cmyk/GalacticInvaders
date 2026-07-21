import Foundation

/// Filenames for the bundled SFX (converted from Kenney's Space Shooter Redux
/// .ogg assets to .wav — iOS's AVFoundation doesn't decode ogg vorbis natively).
enum SoundName {
    static let playerFire = "laserPlayer.wav"
    static let enemyFire = "laserEnemy.wav"
    static let invaderKilled = "invaderKilled.wav"
    static let playerHit = "playerHit.wav"
    static let shipExplosion = "shipExplosion.wav"
    static let waveClear = "waveClear.wav"
}
