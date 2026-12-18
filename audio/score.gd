extends Node
const Isles=preload("res://sim/archipelago.gd")
const Dragon=preload("res://sim/dragon.gd")
const Roster=preload("res://sim/roster.gd")
enum { CROWN, VALE, SEA, ISLES, DEN, STILLWATER, PURSUIT, SIEGE }
const PARTS=["crown","vale","sea","isles","den","stillwater","pursuit","siege"]
const LEVELS=[0.,.17,.32,.5]
const PERIOD=192.
# A 160-second cycle shifts the interlude by 16 bars each time.
const REST_AFTER=112.
const REST_LENGTH=48.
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
var fade_in=0.
var settled_zone=CROWN
var settled=0.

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
 fade_in=0.
 settled=0.

func mix_layers(dt,volume):
 var chase=smoothstep(1.,5.,pressure)
 var battle=smoothstep(5.,11.,pressure)
 # Interpolate the regional mix separately from the combat arrangement.
 # Equal-power crossfades keep the melody audible halfway across a border.
 if zone!=settled_zone or zone==DEN or pressure>0.:
  settled_zone=zone
  settled=0.
 else:
  settled=fposmod(settled+dt,REST_AFTER+REST_LENGTH)
 var theme=STILLWATER if settled>=REST_AFTER else zone
 # Take six seconds to settle into the interlude. A border crossing or
 # combat brings the local music back at the usual speed.
 var speed=1./6. if theme==STILLWATER else .42
 var power=0.
 fade_in=move_toward(fade_in,1.,.42*dt)
 for i in PURSUIT:
  gains[i]=move_toward(gains[i],1. if i==theme else 0.,speed*dt)
  power+=gains[i]*gains[i]
 var bed=(1.-.14*chase-.15*battle)*fade_in/maxf(sqrt(power),.0001)
 for i in range(PURSUIT,players.size()):
  var target=.72*(chase if i==PURSUIT else battle)
  gains[i]=move_toward(gains[i],target,(1.25 if target>gains[i] else .32)*dt)

 # Load first. Disk I/O can take longer than a mix buffer on a cold start.
 # Keep the previous anchor playing until all incoming parts have joined.
 var loudest=0.
 var next=-1
 for i in players.size():
  if gains[i]<=0.: continue
  var voice=players[i]
  var gain=gains[i]*(bed if i<PURSUIT else 1.)
  voice.volume_linear=volume*gain
  if not voice.playing:
   if not voice.stream: voice.stream=stream(i)
   if not voice.stream: continue
   # The driver can advance a whole buffer between reading and starting.
   AudioServer.lock()
   var phase=players[anchor].get_playback_position() if anchor>=0 else 0.
   voice.play(fposmod(phase,PERIOD))
   AudioServer.unlock()
   if anchor<0: anchor=i
  if voice.playing and gain>loudest:
   next=i
   loudest=gain
 anchor=next
 for i in players.size():
  if gains[i]<=0. and players[i].playing: players[i].stop()
