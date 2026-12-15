extends Node
const Impacts=preload("res://impacts.gd")
const Roster=preload("res://roster.gd")
const LOCAL=4
const TOTAL=12
const CUES=["click","page","start","reward","victory","level","critical","hit","draw","reload",
 "step0","step1","step2","clash0","clash1","clash2","bolt0","bolt1","bolt2",
 "shield","arc","heal","build","blast","roar","flame","storm","rush"]
const GAPS={"bolt":.085,"clash":.13,"rush":.16,"shield":.23,"build":.35,"arc":.28,"heal":.72,
 "blast":.28,"roar":2.4,"flame":.68,"storm":.55}
var enabled=DisplayServer.get_name()!="headless"
var muted=false:
 set(value):
  muted=value
  if muted:
   score.silence()
   for voice in voices: voice.stop()
var score=preload("res://score.gd").new()
var samples={}
var voices=[]
var cursor=0
var next={}
var variants={}
var last_pos=Vector2.INF
var stride=0.
var previous_weapon=-1
var reloading=false

func _ready():
 add_child(score)
 for key in CUES:
  var path="res://sfx/"+key+".ogg"
  var clip=ResourceLoader.load(path) if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
  if clip: clip.loop=false
  samples[key]=clip
 for i in TOTAL:
  var voice=AudioStreamPlayer.new()
  add_child(voice)
  voices.append(voice)

func reset():
 last_pos=Vector2.INF
 stride=0.
 previous_weapon=-1
 reloading=false
 next.clear()
 for i in range(LOCAL,TOTAL): voices[i].stop()

func variant(key):
 if key not in ["clash","bolt","step"]: return key
 var n=(variants.get(key,0)+randi_range(1,2))%3
 variants[key]=n
 return key+str(n)

func play(voice,key,volume):
 voice.stream=samples[variant(key)]
 voice.volume_db=volume
 voice.pitch_scale=1. if key in ["level","victory","start"] else randf_range(.95,1.05)
 voice.play()

func cue(key,volume=-12.):
 if muted or not enabled: return
 if key in ["victory","level","start"]:
  play(voices[LOCAL-1],key,volume)
  return
 play(voices[cursor],key,volume)
 cursor=(cursor+1)%(LOCAL-1)

func movement(hero):
 if not enabled: return
 var distance=hero.p.distance_to(last_pos)
 last_pos=hero.p
 if hero.hp<=0 or hero.role==Roster.KING or distance>4.:
  stride=0.
  return
 if hero.role==Roster.SHOOTER:
  if previous_weapon>=0 and previous_weapon!=hero.weapon: cue("draw",-14)
  if hero.loading>0 and not reloading: cue("reload",-14)
  previous_weapon=hero.weapon
  reloading=hero.loading>0
  if hero.lift>0 or hero.prone: return
 stride+=distance
 if stride>=2.1:
  stride=fmod(stride,2.1)
  cue("step",-25 if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19)

# Use the same event palette as the renderer, including replicated effects.
static func identify(e):
 var color=e[2]
 var radius=e[3]
 if color==Impacts.Dragon.FIRE: return "roar" if radius>=5. else "flame"
 if color==Color("83e5ff"): return "shield"
 if color==Color.GOLD: return "build" if radius==2. else ""
 if color==Color("ff754a"): return ""
 if color in [Color("98ffdb"),Color("bf91ff"),Color("be94ff")]: return "rush"
 if radius<=0:
  if color in [Color.CYAN,Color.YELLOW]: return "bolt"
  if color in [Color("ffc560"),Color("ff7465"),Color("ff9858")]:
   return "clash" if e[0].distance_squared_to(e[1])<=16. else "rush"
 if color in [Color("8df4bb"),Color("89eaff"),Color("9feaff")]: return "heal"
 if color in [Color("e2a058"),Color("ffb76c")]: return "blast"
 match Impacts.COLORS.get(color):
  Impacts.Style.FIRE: return "blast"
  Impacts.Style.RENEWAL: return "heal"
  Impacts.Style.STORM: return "storm"
 return "arc"

func nearby(events,sight,listener,now):
 # Keep only the closest event per family for a frame, even in a mass battle.
 var best={}
 for e in events:
  var distance=minf(listener.distance_to(e[0]),listener.distance_to(e[1]))
  if distance>=32.: continue
  var key=identify(e)
  if key=="" or next.get(key,0.)>now or best.get(key,INF)<=distance: continue
  if sight.contains(e[0]) and sight.contains(e[1]): best[key]=distance
 return best

func battle(events,sight,listener):
 if muted or not enabled: return
 var now=Time.get_ticks_msec()*.001
 var best=nearby(events,sight,listener,now)
 var keys=best.keys()
 keys.sort_custom(func(a,b): return best[a]<best[b])
 for key in keys:
  var index=LOCAL
  while index<TOTAL and voices[index].playing: index+=1
  if index==TOTAL: return
  next[key]=now+GAPS[key]
  var gain=-9. if key in ["blast","roar","shield"] else -13.
  play(voices[index],key,gain-best[key]*.72)
