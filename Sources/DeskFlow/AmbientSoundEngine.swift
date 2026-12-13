import AVFoundation
import Foundation

/// 零素材、纯原生实时合成的氛围白噪音引擎
final class AmbientSoundEngine {
    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var currentKind: AmbientSoundKind = .off
    private var volume: Float = 0.28

    // 滤波器状态（音频线程专用）
    private var b0: Float = 0
    private var b1: Float = 0
    private var b2: Float = 0
    private var b3: Float = 0
    private var b4: Float = 0
    private var b5: Float = 0
    private var b6: Float = 0
    private var lastOut: Float = 0

    func update(kind: AmbientSoundKind, volume: Double) {
        self.volume = Float(max(0.0, min(1.0, volume)))
        if let eng = engine {
            eng.mainMixerNode.outputVolume = self.volume
        }

        if kind == currentKind {
            return
        }
        currentKind = kind

        if kind == .off {
            stop()
        } else {
            start(kind: kind)
        }
    }

    func stop() {
        engine?.stop()
        engine = nil
        sourceNode = nil
        currentKind = .off
    }

    private func start(kind: AmbientSoundKind) {
        stop()
        currentKind = kind

        let eng = AVAudioEngine()
        let mixer = eng.mainMixerNode
        let format = mixer.outputFormat(forBus: 0)
        guard format.sampleRate > 0 else { return }

        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let isRain = (self.currentKind == .rain)

            for frame in 0..<Int(frameCount) {
                let white = Float.random(in: -1.0...1.0)
                let sample: Float

                if isRain {
                    // Paul Kellet 粉红噪音滤波器（柔和雨声质感）
                    self.b0 = 0.99886 * self.b0 + white * 0.0555179
                    self.b1 = 0.99332 * self.b1 + white * 0.0750759
                    self.b2 = 0.96900 * self.b2 + white * 0.1538520
                    self.b3 = 0.86650 * self.b3 + white * 0.3104856
                    self.b4 = 0.55000 * self.b4 + white * 0.5329522
                    self.b5 = -0.7616 * self.b5 - white * 0.0168980
                    let pink = (self.b0 + self.b1 + self.b2 + self.b3 + self.b4 + self.b5 + self.b6 + white * 0.5362) * 0.045
                    self.b6 = white * 0.115926
                    sample = max(-0.8, min(0.8, pink))
                } else {
                    // 低通棕噪音（深沉暖风/海浪质感）
                    self.lastOut = (self.lastOut + (0.02 * white)) / 1.02
                    sample = max(-0.8, min(0.8, self.lastOut * 1.65))
                }

                for buffer in ablPointer {
                    if let mData = buffer.mData {
                        let ptr = mData.assumingMemoryBound(to: Float.self)
                        ptr[frame] = sample
                    }
                }
            }
            return noErr
        }

        eng.attach(node)
        eng.connect(node, to: mixer, format: format)
        mixer.outputVolume = self.volume

        do {
            try eng.start()
            self.engine = eng
            self.sourceNode = node
        } catch {
            self.engine = nil
            self.sourceNode = nil
        }
    }
}
