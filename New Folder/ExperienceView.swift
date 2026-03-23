import SwiftUI
import Combine

struct ExperienceView: View {
    
    @ObservedObject var motionManager: MotionManager
    @ObservedObject var hapticManager: HapticManager
    var onExit: () -> Void
    
    @State private var beamPosition: CGPoint = .zero
    @State private var isReady = false
    
    @State private var longPressProgress: Double = 0
    @State private var longPressTimer: Timer? = nil
    @State private var isPressing = false
    
    @State private var fogBlobs: [FogBlob] = []
    @State private var fogAnimTimer: Timer? = nil
    
    @State private var steadyTimer: Timer? = nil
    @State private var lastBeamPos: CGPoint = .zero
    @State private var steadyDuration: Double = 0
    private let steadyThreshold: CGFloat = 30
    private let hapticTriggerSeconds: Double = 1.0
    
    @State private var glowScale: Double = 1.0
    @State private var glowOpacity: Double = 1.0
    
    @State private var showExitHint = false
    
    @State private var showHoldHint: Bool = false
    @State private var hintTimer: Timer? = nil
    
    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            
            ZStack {
                Color(red: 0.012, green: 0.020, blue: 0.040)
                    .ignoresSafeArea()
                
                FogLayer(blobs: fogBlobs, beamPosition: beamPosition)
                
                if isReady {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.55, green: 0.70, blue: 1.0).opacity(0.06),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 140
                            )
                        )
                        .frame(width: 280, height: 280)
                        .scaleEffect(glowScale)
                        .position(beamPosition)
                        .allowsHitTesting(false)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.72, green: 0.84, blue: 1.0).opacity(0.18 * glowOpacity),
                                    Color.clear
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 70
                            )
                        )
                        .frame(width: 140, height: 140)
                        .scaleEffect(glowScale)
                        .position(beamPosition)
                        .allowsHitTesting(false)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(0.92),
                                    Color(red: 0.82, green: 0.90, blue: 1.0).opacity(0.60),
                                    Color(red: 0.60, green: 0.75, blue: 1.0).opacity(0.0)
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: 28
                            )
                        )
                        .frame(width: 56, height: 56)
                        .scaleEffect(glowScale)
                        .position(beamPosition)
                        .allowsHitTesting(false)
                    
                    Circle()
                        .fill(Color.white.opacity(0.95))
                        .frame(width: 7, height: 7)
                        .blur(radius: 0.5)
                        .position(beamPosition)
                        .allowsHitTesting(false)
                }
                
                if isPressing {
                    Circle()
                        .trim(from: 0, to: longPressProgress)
                        .stroke(
                            Color(red: 0.6, green: 0.72, blue: 1.0).opacity(0.35),
                            style: StrokeStyle(lineWidth: 1.5, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                        .position(beamPosition)
                        .allowsHitTesting(false)
                        .animation(.linear(duration: 0.05), value: longPressProgress)
                    
                    Text("hold to exit")
                        .font(.system(size: 10, weight: .light))
                        .tracking(2.5)
                        .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.30))
                        .position(x: beamPosition.x, y: beamPosition.y + 56)
                        .allowsHitTesting(false)
                }
                
                if showHoldHint && !isPressing {
                    Text("long press on ball to exit")
                        .font(.system(size: 11, weight: .light))
                        .tracking(2.0)
                        .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.45))
                        .position(x: beamPosition.x, y: beamPosition.y + 68)
                        .allowsHitTesting(false)
                        .animation(.easeInOut(duration: 1.0), value: showHoldHint)
                }
            }
            .onAppear {
                beamPosition = center
                lastBeamPos = center
                fogBlobs = FogBlob.generate(in: geo.size)
                animateFog()
                startHintTimer()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    isReady = true
                    startSteadyTracking()
                }
            }
            .onDisappear {
                fogAnimTimer?.invalidate()
                steadyTimer?.invalidate()
                longPressTimer?.invalidate()
                hintTimer?.invalidate()
            }
            .onChange(of: motionManager.tiltX) { _, _ in
                updateBeam(in: geo.size)
            }
            .onChange(of: motionManager.tiltY) { _, _ in
                updateBeam(in: geo.size)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressing { beginLongPress() }
                    }
                    .onEnded { _ in
                        cancelLongPress()
                    }
            )
        }
        .ignoresSafeArea()
    }
    
    
    private func updateBeam(in size: CGSize) {
        let padding: CGFloat = 40
        let rawX = (size.width / 2) + motionManager.tiltX * 320
        let rawY = (size.height / 2) + motionManager.tiltY * 480
        
        let clampedX = rawX.clamped(to: padding...(size.width - padding))
        let clampedY = rawY.clamped(to: padding...(size.height - padding))
        
        withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.75)) {
            beamPosition = CGPoint(x: clampedX, y: clampedY)
        }
    }
    
    
    private func startSteadyTracking() {
        steadyTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            let dx = beamPosition.x - lastBeamPos.x
            let dy = beamPosition.y - lastBeamPos.y
            let dist = sqrt(dx*dx + dy*dy)
            
            if dist < steadyThreshold {
                steadyDuration += 0.1
                if steadyDuration >= hapticTriggerSeconds {
                    triggerSteadyHaptic()
                    steadyDuration = 0
                }
            } else {
                steadyDuration = 0
            }
            lastBeamPos = beamPosition
        }
    }
    
    private func triggerSteadyHaptic() {
        hapticManager.gentlePulse()
        withAnimation(.easeOut(duration: 0.4)) {
            glowScale = 1.22
            glowOpacity = 1.3
        }
        withAnimation(.easeInOut(duration: 0.9).delay(0.4)) {
            glowScale = 1.0
            glowOpacity = 1.0
        }
    }
    
    
    private func animateFog() {
        fogAnimTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 4.0)) {
                fogBlobs = fogBlobs.map { blob in
                    FogBlob(
                        id: blob.id,
                        position: CGPoint(
                            x: blob.position.x + CGFloat.random(in: -30...30),
                            y: blob.position.y + CGFloat.random(in: -20...20)
                        ),
                        size: blob.size,
                        opacity: Double.random(in: 0.08...0.18),
                        blur: blob.blur
                    )
                }
            }
        }
    }
    
    
    private func startHintTimer() {
        hintTimer = Timer.scheduledTimer(withTimeInterval: 15.0, repeats: true) { _ in
            withAnimation(.easeIn(duration: 0.8)) { showHoldHint = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.easeOut(duration: 0.8)) { showHoldHint = false }
            }
        }
    }
    
    
    private func beginLongPress() {
        isPressing = true
        longPressProgress = 0
        let totalDuration: Double = 2.2
        let steps = 44
        let interval = totalDuration / Double(steps)
        
        var count = 0
        longPressTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { t in
            count += 1
            longPressProgress = Double(count) / Double(steps)
            if count >= steps {
                t.invalidate()
                longPressTimer = nil
                isPressing = false
                onExit()
            }
        }
    }
    
    private func cancelLongPress() {
        longPressTimer?.invalidate()
        longPressTimer = nil
        withAnimation(.easeOut(duration: 0.4)) {
            isPressing = false
            longPressProgress = 0
        }
    }
}


struct FogLayer: View {
    let blobs: [FogBlob]
    let beamPosition: CGPoint
    
    var body: some View {
        ZStack {
            ForEach(blobs) { blob in
                let dx = blob.position.x - beamPosition.x
                let dy = blob.position.y - beamPosition.y
                let dist = sqrt(dx*dx + dy*dy)
                let proximityFade = min(1.0, max(0.0, (dist - 60) / 160))
                let adjustedOpacity = blob.opacity * proximityFade
                
                Circle()
                    .fill(Color(red: 0.85, green: 0.90, blue: 1.0).opacity(adjustedOpacity))
                    .frame(width: blob.size, height: blob.size)
                    .blur(radius: blob.blur)
                    .position(blob.position)
            }
        }
        .ignoresSafeArea()
    }
}

struct FogBlob: Identifiable {
    let id: UUID
    let position: CGPoint
    let size: CGFloat
    let opacity: Double
    let blur: CGFloat
    
    static func generate(in size: CGSize) -> [FogBlob] {
        (0..<22).map { _ in
            FogBlob(
                id: UUID(),
                position: CGPoint(
                    x: CGFloat.random(in: -60...(size.width + 60)),
                    y: CGFloat.random(in: -60...(size.height + 60))
                ),
                size: CGFloat.random(in: 120...340),
                opacity: Double.random(in: 0.15...0.30),
                blur: CGFloat.random(in: 18...45)
            )
        }
    }
}


extension Comparable {
    func clamped(to limits: ClosedRange<Self>) -> Self {
        return min(max(self, limits.lowerBound), limits.upperBound)
    }
}
