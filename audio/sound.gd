extends Node
const Impacts=preload("res://render/impacts.gd")
const Roster=preload("res://sim/roster.gd")
const Vale=preload("res://sim/vale.gd")
const FINAL=["triumph","lament"]
const LOCAL=4
const TOTAL=12
const CUES=["click","page","start","reward","victory","level","critical","hit","draw","reload",
 "road0","road1","road2","wade0","wade1","wade2","triumph","lament",
 "hoof0","hoof1","hoof2","clop0","clop1","clop2",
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
var score=preload("res://audio/score.gd").new()
var samples={}
var voices=[]
var march_slots=PackedByteArray()
var march_cursor=TOTAL-1
var cursor=0
var next={}
var variants={}
var previous_weapon=-1
var left_step=false
var reloading=false

func _ready():
 march_slots.resize(TOTAL)
 add_child(score)
 for key in CUES:
  var path="res://sfx/"+key+".ogg"
  var clip=ResourceLoader.load(path) if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
  if clip: clip.loop=false
  samples[key]=clip
 for i in TOTAL:
  var voice=AudioStreamPlayer.new() if i<LOCAL else AudioStreamPlayer2D.new()
  if i>=LOCAL:
   # Distance gain is already handled in battle(). Use the viewport for
   # stereo placement only, independent of the zoom of the 3D camera.
   voice.max_distance=1000000.
   voice.panning_strength=1.35
  add_child(voice)
  voices.append(voice)

func reset():
 march_slots.fill(0)
 march_cursor=TOTAL-1
 left_step=false
 previous_weapon=-1
 reloading=false
 next.clear()
 for i in range(LOCAL,TOTAL): voices[i].stop()

func variant(key):
 if key not in ["clash","bolt","step","road","wade","hoof","clop"]: return key
 var n=(variants.get(key,0)+randi_range(1,2))%3
 variants[key]=n
 return key+str(n)

func play(voice,key,volume):
 voice.stream=samples[variant(key)]
 voice.volume_db=volume
 voice.pitch_scale=1. if key in FINAL or key in ["level","victory","start"] else randf_range(.95,1.05)
 voice.play()

func cue(key,volume=-12.):
 if muted or not enabled: return
 if key in FINAL or key in ["victory","level","start"]:
  play(voices[LOCAL-1],key,volume)
  return
 play(voices[cursor],key,volume)
 cursor=(cursor+1)%(LOCAL-1)

func movement(hero):
 if not enabled: return
 if hero.hp<=0: return
 if hero.role==Roster.SHOOTER:
  if previous_weapon>=0 and previous_weapon!=hero.weapon: cue("draw",-14)
  if hero.loading>0 and not reloading: cue("reload",-14)
  previous_weapon=hero.weapon
  reloading=hero.loading>0

static func footing(p,mounted):
 var speed=Vale.speed(p)
 if speed<1.: return "wade"
 if mounted: return "clop" if speed>1. else "hoof"
 return "road" if speed>1. else "step"

func footstep(hero):
 if hero.hp<=0 or hero.role==Roster.KING: return
 if hero.role==Roster.SHOOTER and (hero.lift>0 or hero.prone): return
 var surface=footing(hero.p,false)
 if muted or not enabled: return
 var step=voices[cursor]
 var gain=-25. if hero.role!=Roster.SHOOTER or hero.duck>.5 else -19.
 # Subtle alternating accents keep a paired gait across surface changes.
 left_step=not left_step
 cue(surface,gain+(.48 if left_step else -.48))
 step.pitch_scale*=.986 if left_step else 1.014

# Use the same event palette as the renderer, including replicated effects.
static func identify(e):
 var color=e[2]
 var radius=e[3]
 if color==Impacts.Dragon.FIRE: return "roar" if radius>=5. else "flame"
 if color==Color("83e5ff"): return "shield"
 if color==Color.GOLD: return "build" if radius==2. else ""
 if color in [Color("ff754a"),Impacts.Rescue.FALL]: return ""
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

func nearby(events,sight,listener,now,locations=null):
 # Keep only the closest event per family for a frame, even in a mass battle.
 var best={}
 for e in events:
  var distance=minf(listener.distance_to(e[0]),listener.distance_to(e[1]))
  if distance>=32.: continue
  var key=identify(e)
  if key=="" or next.get(key,0.)>now or best.get(key,INF)<=distance: continue
  if sight.contains(e[0]) and sight.contains(e[1]):
   best[key]=distance
   if locations!=null:
    locations[key]=e[0] if listener.distance_squared_to(e[0])<listener.distance_squared_to(e[1]) else e[1]
 return best

func place_voice(voice,offset,right):
 # Stop the previous tail before replacing its bearing and gain.
 if voice.playing: voice.stop()
 var center=get_viewport().get_visible_rect().size*.5
 var pan=offset.dot(right)/maxf(3.,offset.length())
 voice.position=center+Vector2.RIGHT*center.x*.84*pan

# A visible crowd borrows idle spatial voices, never interrupting combat.
# Rotate through the pool so short tails finish with their original pan.
func march(points,mounted,sight,listener,right):
 if muted or not enabled or points.is_empty(): return
 var now=Time.get_ticks_msec()*.001
 var key="trot" if mounted else "march"
 if next.get(key,0.)>now: return
 var reach=18. if mounted else 12.
 var nearest=reach*reach
 var source=Vector2.ZERO
 for point in points:
  var distance=point.distance_squared_to(listener)
  if distance<nearest and sight.contains(point):
   nearest=distance
   source=point
 if nearest>=reach*reach: return
 next[key]=now+(.159 if mounted else .211)
 var index=-1
 for i in range(TOTAL-LOCAL):
  var slot=march_cursor
  march_cursor=TOTAL-1 if slot==LOCAL else slot-1
  if voices[slot].playing: continue
  index=slot
  break
 if index<0: return
 var voice=voices[index]
 march_slots[index]=1
 place_voice(voice,source-listener,right)
 var gain=(-18. if mounted else -25.)-22.*smoothstep(1.,reach,sqrt(nearest))
 play(voice,footing(source,mounted),gain)

func battle(events,sight,listener,right=Vector2.RIGHT):
 if muted or not enabled: return
 var now=Time.get_ticks_msec()*.001
 var locations={}
 var best=nearby(events,sight,listener,now,locations)
 var keys=best.keys()
 keys.sort_custom(func(a,b): return best[a]<best[b])
 for key in keys:
  var index=LOCAL
  while index<TOTAL and voices[index].playing: index+=1
  if index==TOTAL:
   index=march_slots.find(1)
   if index<0: return
  march_slots[index]=0
  next[key]=now+GAPS[key]
  var gain=-9. if key in ["blast","roar","shield"] else -13.
  place_voice(voices[index],locations[key]-listener,right)
  var fade=smoothstep(23.,32.,best[key])
  play(voices[index],key,gain-best[key]*.72-32.*fade)
