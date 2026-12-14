extends Node
var muted=false
var samples = []
var voices = []
var cursor = 0

func _ready():
 var rng = RandomNumberGenerator.new()
 rng.seed=71
 for j in 7:
  var sample = AudioStreamWAV.new()
  sample.format=AudioStreamWAV.FORMAT_16_BITS
  sample.mix_rate=22050
  var data = PackedByteArray()
  var duration = [.14,.34,.25,.18,.8,.58,1.25][j]
  var n = int(duration*sample.mix_rate)
  data.resize(n*2)
  var noise = 0.
  for i in n:
   var t = float(i)/sample.mix_rate
   var q = t/duration
   noise=lerpf(noise,rng.randf_range(-1,1),.4)
   var wave = 0.
   match j:
    0: wave=sin(TAU*t*(190-110*q))*.45+noise
    1: wave=sin(TAU*t*(95-57*q))*.55+noise*.7
    2: wave=sin(TAU*t*(520+170*q))*.38+sin(TAU*t*786)*.24
    3: wave=sin(TAU*t*660)*.25+sin(TAU*t*990)*.22
    4: wave=sin(TAU*t*330)*.24+sin(TAU*t*495)*.21+sin(TAU*t*660)*.16
    5,6:
     var notes=[392.,587.,784.] if j==5 else [330.,415.,494.,660.,988.]
     for k in notes.size():
      var age=t-k*(.062 if j==5 else .105)
      if age<0: break
      var phase=TAU*notes[k]*age
      wave+=(.44*sin(phase)+.13*sin(phase*2.01))*minf(age*160.,1.)*exp(-6.*age)
     if j==5: wave+=.44*sin(TAU*t*(130.-80.*q))*exp(-18.*t)
   data.encode_s16(i*2,int(clampf(wave,-1,1)*26000*pow(1-q,2)*minf(1,t*800)))
  sample.data=data
  samples.append(sample)
 for i in 10:
  var voice = AudioStreamPlayer.new()
  add_child(voice)
  voices.append(voice)

func cue(index,volume=-9.):
 if muted or DisplayServer.get_name()=="headless": return
 var voice = voices[cursor]
 cursor=(cursor+1)%voices.size()
 voice.stream=samples[index]
 voice.volume_db=volume
 voice.pitch_scale=randf_range(.95,1.05)
 voice.play()
