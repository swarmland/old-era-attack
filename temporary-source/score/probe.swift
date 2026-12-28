import AVFoundation
let engine = AVAudioEngine()
let synth = AVAudioUnitSampler()
engine.attach(synth)
let format = AVAudioFormat(standardFormatWithSampleRate:44100, channels:2)!
engine.connect(synth, to:engine.mainMixerNode, format:format)
try engine.enableManualRenderingMode(.offline,format:format,maximumFrameCount:512)
try synth.loadSoundBankInstrument(at: URL(fileURLWithPath:"/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls"),program:48,bankMSB:121,bankLSB:0)
try engine.start()
synth.startNote(64, withVelocity:98,onChannel:0)
let buf=AVAudioPCMBuffer(pcmFormat:format,frameCapacity:512)!
for i in 0..<100 {
 try engine.renderOffline(512,to:buf)
 if i%20==0 { print(buf.floatChannelData![0][200]) }
}
