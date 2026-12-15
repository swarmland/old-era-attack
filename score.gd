extends Node
const Isles=preload("res://archipelago.gd")
const Dragon=preload("res://dragon.gd")
const Roster=preload("res://roster.gd")
enum { CROWN, VALE, SEA, ISLES, DEN, PURSUIT, SIEGE }
const PARTS=["crown","vale","sea","isles","den","pursuit","siege"]
const LEVELS=[0.,.17,.32,.5]
const PERIOD=96.
const SAMPLE=.1
var level=2
var zone=CROWN
var candidate=CROWN
var dwell=0.
var pressure=0.
var quiet=0.
var countdown=0.
var last_clock=-1.
var players=[]
var gains=[]
var bank={}
var anchor=-1

func _ready():
 for part in PARTS:
  var player=AudioStreamPlayer.new()
  add_child(player)
  players.append(player)
  gains.append(0.)

func caption():
 return ["Off","Low","Mid","High"][level]

func cycle():
 level=(level+1)%LEVELS.size()

static func region(p:Vector2):
 if p.distance_squared_to(Dragon.DEN)<pow(Dragon.RADIUS+24.,2): return DEN
 match Isles.region(p):
  -1: return SEA
  1,2: return CROWN
  Isles.MAIN: return VALE
 return ISLES

# Only observed damage counts. Do not use the server's global effects queue.
static func activity(sim,sight,team,p):
 var amount=0.
 for b in sim.u.values():
  if b.get("hit",0.)<=0 or b.p.distance_squared_to(p)>32.*32.: continue
  if b.t!=team and not sight.detects(b): continue
  if b.k=="dragon": return 10.
  amount+=2. if b.id<Roster.SIZE or b.k=="palace" else 1.
  if amount>=10.: break
 return amount

func sample(next,hits,dt):
 if candidate!=next:
  candidate=next
  dwell=0.
 dwell+=dt
 if dwell>=.7: zone=candidate
 if hits>0:
  pressure=minf(12.,pressure+hits)
  quiet=0.
 else:
  quiet+=dt
  pressure=maxf(0.,pressure-dt*(3.5 if quiet>2. else 1.5))

func update(game,dt,muted):
 if muted or level==0:
  if anchor>=0: silence()
  return
 var sim=game.sim
 var idle=game.me<0 or game.lobby.staging or sim.winner>=0
 if idle or sim.clock<last_clock:
  zone=CROWN
  candidate=CROWN
  dwell=0.
  pressure=0.
  quiet=0.
  countdown=0.
 elif sim.clock>last_clock:
  countdown-=sim.clock-last_clock
  if countdown<=0.:
   countdown=SAMPLE
   var hero=sim.u[game.me]
   var p=game.focus if hero.role==Roster.KING or game.eagle else hero.p
   sample(region(p),activity(sim,game.world.sight,hero.t,p),SAMPLE)
 last_clock=sim.clock
 mix_layers(dt,LEVELS[level]*(.45 if game.options else 1.))

func stream(index):
 if not bank.has(index):
  var path="res://music/"+PARTS[index]+".ogg"
  # Direct project launches can precede editor import. Exports use the remap.
  var audio=ResourceLoader.load(path) if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
  if audio:
   audio.loop=true
   audio.loop_offset=0.
  bank[index]=audio
 return bank[index]

func silence():
 for i in players.size():
  players[i].stop()
  gains[i]=0.
 anchor=-1

func mix_layers(dt,volume):
 var chase=smoothstep(1.,5.,pressure)
 var battle=smoothstep(5.,11.,pressure)
 # Start incoming players at the current musical position before retiring
 # the outgoing theme. A quiet journey decodes only one stream.
 var phase=0.
 if anchor>=0: phase=fposmod(players[anchor].get_playback_position(),PERIOD)
 var loudest=0.
 anchor=-1
 for i in players.size():
  var target=0.
  if i==zone: target=1.-.14*chase-.15*battle
  elif i==PURSUIT: target=.72*chase
  elif i==SIEGE: target=.72*battle
  var speed=.42 if i<PURSUIT else (1.25 if target>gains[i] else .32)
  gains[i]=move_toward(gains[i],target,speed*dt)
  var voice=players[i]
  if gains[i]<=0.:
   if voice.playing: voice.stop()
   continue
  voice.volume_linear=volume*gains[i]
  if not voice.playing:
   voice.stream=stream(i)
   if voice.stream: voice.play(phase)
  if voice.playing and gains[i]>loudest:
   anchor=i
   loudest=gains[i]
