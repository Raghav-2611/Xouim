import SwiftUI

struct IntroView: View {
    
    var onBegin: () -> Void
    
    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var promptOpacity: Double = 0
    @State private var promptScale: Double = 1.0
    @State private var taglineOpacity: Double = 0
    @State private var pulseTimer: Timer? = nil
    
    @State private var particles: [AmbientParticle] = AmbientParticle.generate(count: 18)
    
    var body: some View {
        ZStack {
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.08, blue: 0.18),
                    Color(red: 0.012, green: 0.020, blue: 0.040)
                ]),
                center: .center,
                startRadius: 80,
                endRadius: 420
            )
            .ignoresSafeArea()
            
            ForEach(particles) { p in
                Circle()
                    .fill(Color(red: 0.55, green: 0.68, blue: 0.95).opacity(p.opacity))
                    .frame(width: p.size, height: p.size)
                    .blur(radius: p.blur)
                    .position(p.position)
            }
            
            Text("XOUIM")
                .font(.system(size: 48, weight: .thin))
                .tracking(16)
                .foregroundColor(Color(red: 0.78, green: 0.88, blue: 1.0).opacity(0.35))
                .shadow(color: Color(red: 0.5, green: 0.72, blue: 1.0).opacity(0.4), radius: 12, x: 0, y: 0)
                .padding(.top, 72)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .opacity(titleOpacity)
            
            VStack(spacing: 0) {
                
                Text("A GROUNDING EXPERIENCE")
                    .font(.system(size: 11, weight: .light))
                    .tracking(5)
                    .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.45))
                    .opacity(subtitleOpacity)
                    .padding(.bottom, 28)
                
                Text("When things feel unclear,\nguide the light.")
                    .font(.system(size: 32, weight: .thin, design: .serif))
                    .italic()
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.88, green: 0.92, blue: 1.0).opacity(0.82))
                    .lineSpacing(8)
                    .opacity(titleOpacity)
                
                Rectangle()
                    .fill(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.18))
                    .frame(width: 32, height: 0.5)
                    .padding(.vertical, 36)
                    .opacity(subtitleOpacity)
                
                Text("Tilt to move the beam.\nFind your stillness.")
                    .font(.system(size: 14, weight: .light))
                    .tracking(1.5)
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.4))
                    .lineSpacing(6)
                    .opacity(subtitleOpacity)
            }
            .padding(.horizontal, 48)
            
            VStack(spacing: 14) {
                Spacer()
                
                Text("clarity is guided · you are in control")
                    .font(.system(size: 10, weight: .light))
                    .tracking(2.5)
                    .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.35))
                    .opacity(taglineOpacity)
                
                Text("TAP ANYWHERE TO BEGIN")
                    .font(.system(size: 10, weight: .light))
                    .tracking(4)
                    .foregroundColor(Color(red: 0.6, green: 0.72, blue: 0.9).opacity(0.28))
                    .scaleEffect(promptScale)
                    .opacity(promptOpacity)
                    .padding(.bottom, 52)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            stopPulse()
            onBegin()
        }
        .onAppear(perform: animateIn)
        .onDisappear(perform: stopPulse)
    }
    
    
    private func animateIn() {
        withAnimation(.easeOut(duration: 2.2).delay(0.4)) {
            titleOpacity = 1
        }
        withAnimation(.easeOut(duration: 2.0).delay(1.2)) {
            subtitleOpacity = 1
        }
        withAnimation(.easeOut(duration: 1.6).delay(2.2)) {
            promptOpacity = 1
        }
        withAnimation(.easeOut(duration: 1.6).delay(2.8)) {
            taglineOpacity = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            startPulse()
        }
    }
    
    private func startPulse() {
        pulseTimer = Timer.scheduledTimer(withTimeInterval: 2.8, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 1.4)) {
                promptScale = 1.07
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                withAnimation(.easeInOut(duration: 1.4)) {
                    promptScale = 1.0
                }
            }
        }
    }
    
    private func stopPulse() {
        pulseTimer?.invalidate()
        pulseTimer = nil
    }
}


struct AmbientParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let opacity: Double
    let blur: CGFloat
    
    static func generate(count: Int) -> [AmbientParticle] {
        let screenW = UIScreen.main.bounds.width
        let screenH = UIScreen.main.bounds.height
        return (0..<count).map { _ in
            AmbientParticle(
                position: CGPoint(
                    x: CGFloat.random(in: 0...screenW),
                    y: CGFloat.random(in: 0...screenH)
                ),
                size: CGFloat.random(in: 1.5...5),
                opacity: Double.random(in: 0.04...0.14),
                blur: CGFloat.random(in: 0.5...2.5)
            )
        }
    }
}
