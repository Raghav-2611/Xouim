import AVFoundation

final class AudioManager: ObservableObject {
    
    private let frequency: Double = 110.0  
    private let sampleRate: Double = 44100.0
    private let fadeDuration: Double = 2.5 
    
    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var mixerNode: AVAudioMixerNode?
    
    private var phase: Double = 0
    private var phaseIncrement: Double = 0
    private var currentVolume: Float = 0
    private var targetVolume: Float = 0
    private let maxVolume: Float = 0.12  
    
    private var isSetup = false
    
    func startTone() {
        if !isSetup { setupEngine() }
        rampVolume(to: maxVolume)
        try? engine?.start()
    }
    
    func stopTone() {
        rampVolume(to: 0) {
            self.engine?.stop()
        }
    }
    
    private func setupEngine() {
        configureAudioSession()
        
        let engine = AVAudioEngine()
        let mixer = AVAudioMixerNode()
        self.engine = engine
        self.mixerNode = mixer
        
        phaseIncrement = 2.0 * .pi * frequency / sampleRate
        
        let format = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: sampleRate,
            channels: 1,
            interleaved: false
        )!
        
        let sourceNode = AVAudioSourceNode(format: format) { [weak self] _, _, frameCount, audioBufferList in
            guard let self else { return noErr }
            
            let bufferList = audioBufferList.pointee
            guard bufferList.mNumberBuffers > 0 else { return noErr }
            
            let firstBuffer: AudioBuffer = withUnsafePointer(to: bufferList.mBuffers) { $0.pointee }
            guard let rawPtr = firstBuffer.mData else { return noErr }
            let ptr = rawPtr.assumingMemoryBound(to: Float.self)
            
            let volumeStep = (self.targetVolume - self.currentVolume) / Float(max(frameCount, 1))
            
            for frame in 0..<Int(frameCount) {
                self.currentVolume += volumeStep
                let sample = Float(sin(self.phase)) * self.currentVolume
                ptr[frame] = sample
                self.phase += self.phaseIncrement
                if self.phase > 2.0 * .pi { self.phase -= 2.0 * .pi }
            }
            return noErr
        }
        self.sourceNode = sourceNode
        
        engine.attach(mixer)
        engine.attach(sourceNode)
        
        engine.connect(sourceNode, to: mixer, format: format)
        engine.connect(mixer, to: engine.mainMixerNode, format: format)
        
        engine.prepare()
        isSetup = true
    }
    
    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
    }
    
    
    private func rampVolume(to target: Float, completion: (() -> Void)? = nil) {
        targetVolume = target
        if let completion {
            DispatchQueue.main.asyncAfter(deadline: .now() + fadeDuration + 0.1) {
                completion()
            }
        }
    }
}
