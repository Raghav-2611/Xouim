import CoreMotion
import Combine

final class MotionManager: ObservableObject {
    
    @Published var tiltX: Double = 0   
    @Published var tiltY: Double = 0  
    
    private let manager = CMMotionManager()
    private let queue = OperationQueue()
    
    private let alpha: Double = 0.10
    
    private var rawX: Double = 0
    private var rawY: Double = 0
    
    private var gyroX: Double = 0
    private var gyroY: Double = 0
    
    private var isRunning = false
    
    
    func start() {
        guard !isRunning else { return }
        isRunning = true
        
        if manager.isDeviceMotionAvailable {
            manager.deviceMotionUpdateInterval = 1.0 / 60.0
            manager.startDeviceMotionUpdates(
                using: .xArbitraryZVertical,
                to: queue
            ) { [weak self] motion, error in
                guard let self, let motion, error == nil else { return }
                self.processDeviceMotion(motion)
            }
        } else if manager.isGyroAvailable {
            manager.gyroUpdateInterval = 1.0 / 60.0
            manager.startGyroUpdates(to: queue) { [weak self] data, error in
                guard let self, let data, error == nil else { return }
                self.processGyro(data)
            }
        }
    }
    
    func stop() {
        manager.stopDeviceMotionUpdates()
        manager.stopGyroUpdates()
        isRunning = false
    }
    
    
    private func processDeviceMotion(_ motion: CMDeviceMotion) {
        let newX = motion.attitude.roll.clamped(to: -1.0...1.0)
        let newY = motion.attitude.pitch.clamped(to: -1.0...1.0)
        applyFilter(x: newX, y: newY)
    }
    
    private func processGyro(_ data: CMGyroData) {
        let dt = manager.gyroUpdateInterval
        gyroX += data.rotationRate.x * dt
        gyroY += data.rotationRate.y * dt
        let clampedX = gyroX.clamped(to: -1.0...1.0)
        let clampedY = gyroY.clamped(to: -1.0...1.0)
        applyFilter(x: clampedX, y: clampedY)
    }
    
    private func applyFilter(x: Double, y: Double) {
        rawX = alpha * x + (1 - alpha) * rawX
        rawY = alpha * y + (1 - alpha) * rawY
        let smoothX = rawX
        let smoothY = rawY
        DispatchQueue.main.async { [weak self] in
            self?.tiltX = smoothX
            self?.tiltY = smoothY
        }
    }
}

extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
