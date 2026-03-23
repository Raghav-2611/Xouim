import SwiftUI

struct RootView: View {
    
    enum Screen {
        case intro, experience, closing
    }
    
    @StateObject private var motionManager = MotionManager()
    @StateObject private var hapticManager = HapticManager()
    @StateObject private var audioManager  = AudioManager()
    
    @State private var currentScreen: Screen = .intro
    
    var body: some View {
        ZStack {
            switch currentScreen {
            case .intro:
                IntroView {
                    withAnimation { currentScreen = .experience }
                    motionManager.start()
                    hapticManager.prepare()
                    audioManager.startTone()
                }
                
            case .experience:
                ExperienceView(
                    motionManager: motionManager,
                    hapticManager: hapticManager
                ) {
                    withAnimation { currentScreen = .closing }
                    motionManager.stop()
                    audioManager.stopTone()
                }
                
            case .closing:
                ClosingView {
                    withAnimation { currentScreen = .intro }
                }
            }
        }
    }
}

