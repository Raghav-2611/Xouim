import CoreHaptics
import UIKit

final class HapticManager: ObservableObject {
    
    private var engine: CHHapticEngine?
    private var isEngineRunning = false
    
    
    func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in
                self?.restartEngine()
            }
            engine?.stoppedHandler = { [weak self] _ in
                self?.isEngineRunning = false
            }
            try engine?.start()
            isEngineRunning = true
        } catch {
            print("Haptics unavailable: \(error.localizedDescription)")
        }
    }
    
    
    func gentlePulse() {
        guard let engine, isEngineRunning else {
            // Fallback for Simulator or unsupported devices
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
            return
        }
        
        let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8)
        let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        
        let firstTap = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [intensity, sharpness],
            relativeTime: 0
        )
        
        let intensityFade = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6)
        let secondTap = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [intensityFade, sharpness],
            relativeTime: 0.18
        )
        
        do {
            let pattern = try CHHapticPattern(events: [firstTap, secondTap], parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            print("Haptic play error: \(error.localizedDescription)")
        }
    }
    
    
    private func restartEngine() {
        guard let engine else { return }
        do {
            try engine.start()
            isEngineRunning = true
        } catch {
            print("Haptic engine restart failed: \(error.localizedDescription)")
        }
    }
}
