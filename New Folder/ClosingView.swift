import SwiftUI

struct ClosingView: View {
    
    var onReturn: () -> Void
    
    @State private var line1Opacity: Double = 0
    @State private var line2Opacity: Double = 0
    @State private var dotOpacity: Double = 0
    
    var body: some View {
        ZStack {
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.08, blue: 0.18),
                    Color(red: 0.012, green: 0.020, blue: 0.040)
                ]),
                center: .center,
                startRadius: 60,
                endRadius: 380
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.85),
                                Color(red: 0.65, green: 0.78, blue: 1.0).opacity(0.0)
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 22
                        )
                    )
                    .frame(width: 44, height: 44)
                    .opacity(dotOpacity)
                    .padding(.bottom, 48)
                
                Text("Clarity is guided.")
                    .font(.system(size: 30, weight: .thin, design: .serif))
                    .italic()
                    .foregroundColor(Color(red: 0.88, green: 0.92, blue: 1.0).opacity(0.80))
                    .opacity(line1Opacity)
                    .multilineTextAlignment(.center)
                
                Spacer().frame(height: 20)
                
                Text("You are in control.")
                    .font(.system(size: 30, weight: .thin, design: .serif))
                    .italic()
                    .foregroundColor(Color(red: 0.72, green: 0.82, blue: 1.0).opacity(0.60))
                    .opacity(line2Opacity)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 48)
        }
        .onAppear(perform: animateIn)
        .contentShape(Rectangle())
        .onTapGesture { onReturn() }
    }
    
    private func animateIn() {
        withAnimation(.easeOut(duration: 1.8).delay(0.3)) {
            dotOpacity = 1
        }
        withAnimation(.easeOut(duration: 2.2).delay(0.8)) {
            line1Opacity = 1
        }
        withAnimation(.easeOut(duration: 2.2).delay(1.6)) {
            line2Opacity = 1
        }
    }
}
