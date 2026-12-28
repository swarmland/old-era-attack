extends Node3D
const Match = preload("res://match.gd")
var sim = Match.new()
var world = preload("res://world.gd").new()
var sound = preload("res://sound.gd").new()
var hud = preload("res://hud.gd").new()
var comms=preload("res://comms.gd").new()
var me = -1
var pick = 0
var wizard_race=0
var race=0
var shooter_race=0
var warrior_race=0
var last_hit=0
var army=0
var side = 0
const Tutorial = preload("res://tutorial.gd")
var tutorial
var mode = "menu"
var status = ""
var peers = {}
var yaw = 0.
var pitch = -.24
var focus = Vector2.ZERO
var zoom = 33.
const GRAPHICS=["Potato","Balanced","High","Ultra"]
var graphics=3
var fast=false
var graphics_notice=0.
var original_msaa
var elapsed = 0.
var acc = 0.
var seq = 0
var pending = []
var address = LineEdit.new()
var connecting = 0.
var last_target = Vector2.ZERO
var marker = 0.
var options=false
var confirm_leave=false
var roster=false
var placement=-1
var dragging_map=false
var suppress_fire=false
const PORT = 28470

func _ready():
 multiplayer.server_relay=false
 original_msaa=get_viewport().msaa_3d
 add_child(world)
 var args=OS.get_cmdline_user_args()
 for i in GRAPHICS.size():
  if GRAPHICS[i].to_lower() in args or (i==0 and "fast" in args): graphics=i
 set_graphics(graphics)
 graphics_notice=0.
 add_child(sound)
 var layer = CanvasLayer.new()
 add_child(layer)
 hud.game=self
 layer.add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 comms.name="Comms"
 add_child(comms)
 hud.add_child(address)
 var entry=StyleBoxFlat.new()
 entry.bg_color=Color("11293a")
 entry.border_color=Color("486275")
 entry.set_border_width_all(1)
 entry.content_margin_left=14
 address.add_theme_stylebox_override("normal",entry)
 address.add_theme_color_override("font_color",Color("fff3d9"))
 address.placeholder_text="Host IP address"
 address.add_theme_font_size_override("font_size",18)
 address.text_submitted.connect(func(_value):
  if mode=="menu" and hud.lobby_mode==2: start("join"))
 address.text="127.0.0.1"
 address.size=Vector2(440,40)
 multiplayer.connected_to_server.connect(func(): request_slot.rpc_id(1,pick+side*4,[warrior_race,shooter_race,wizard_race,race][pick]))
 multiplayer.connection_failed.connect(func(): reset("Could not reach host"))
 multiplayer.server_disconnected.connect(func(): reset("Host disconnected"))
 multiplayer.peer_disconnected.connect(drop)
 if args.size()>=2 and args[0] in ["solo","host","join"] and args[1].is_valid_int():
  pick=int(args[1])%4
  side=int(args[1])/4
  start(args[0])

func drop(peer):
 if peers.has(peer):
  sim.Bots.handoff(sim,peers[peer],false)
  peers.erase(peer)

func set_map(open):
 if studying_map() and hud.atlas.expanded and not open: tutorial.step=Tutorial.MOVE
 placement=-1
 hud.atlas.expanded=open
 if not open: hud.atlas.water_view=false
 hud.atlas.layout()
 dragging_map=false
 if me>=0 and me%4 in [1,2]:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func toggle_water():
 var active=hud.atlas.expanded and hud.atlas.water_view
 set_map(true)
 hud.atlas.water_view=not active

func set_roster(open):
 if open and hud.atlas.expanded: set_map(false)
 roster=open
 dragging_map=false
 hud.buttons.clear()
 if me>=0 and me%4 in [1,2]:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func set_options(open):
 options=open
 confirm_leave=false
 hud.buttons.clear()
 dragging_map=false
 if open:
  roster=false
  placement=-1
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 elif me>=0 and me%4 in [1,2]:
  Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func reset(msg=""):
 comms.reset()
 tutorial=null
 set_options(false)
 roster=false
 set_map(false)
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 multiplayer.multiplayer_peer.close()
 multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
 peers.clear()
 sim=Match.new()
 me=-1
 mode="menu"
 status=msg
 pending.clear()
 seq=0
 acc=0
 for n in world.models.values(): n.queue_free()
 world.models.clear()

func selection():
 return [warrior_race,shooter_race,wizard_race,race][pick]

func start(kind,randomize_bots=true):
 if kind=="join" and address.text.strip_edges().is_empty():
  status="Enter the host address"
  return
 address.release_focus()
 status=""
 if kind!="solo":
  var net = ENetMultiplayerPeer.new()
  var err = net.create_server(PORT,7) if kind=="host" else net.create_client(address.text.strip_edges(),PORT)
  if err!=OK:
   status="Unable to open network connection"
   return
  multiplayer.multiplayer_peer=net
  if kind=="join":
   mode="connecting"
   connecting=elapsed
   status="Connecting  ·  Esc to cancel"
   return
 mode=kind
 if randomize_bots: sim.Bots.draft(sim,randi_range(0,sim.Bots.LINEUPS.size()-1))
 if pick==2: sim.Wizard.claim(sim.u[side*4+2],wizard_race)
 if pick==0: sim.Warrior.claim(sim.u[side*4],warrior_race)
 if pick==1: sim.Shooter.claim(sim.u[side*4+1],shooter_race)
 if pick==3:
  sim.claim_crown(side,race)
  sim.crowns[1-side].race=(race+1)%3
 begin(pick+side*4)
 sim.Bots.handoff(sim,me,true)

func start_tutorial():
 start("solo")
 tutorial=Tutorial.new(sim.u[me].p)

func studying_map():
 return tutorial!=null and tutorial.step==Tutorial.MAP

func begin(slot):
 sound.cue(4)
 army=0
 me=slot
 last_hit=0
 focus=sim.u[slot].p
 yaw=-PI/2 if slot<4 else PI/2
 pitch=-.06 if slot%4==1 else -.26
 if slot%4 in [1,2]: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 print("Crownfall ",mode," slot ",slot)

@rpc("any_peer","reliable")
func request_slot(slot:int,choice:int):
 if mode!="host": return
 var peer = multiplayer.get_remote_sender_id()
 if peers.has(peer): return
 if slot<0 or slot>=8 or sim.humans.has(slot) or choice<0 or choice> (3 if slot%4 in [0,2] else 2):
  accept_slot.rpc_id(peer,-1)
  return
 if slot%4==0:
  var warrior=sim.u[slot]
  if not sim.Warrior.claim(warrior,choice) and warrior.lineage!=choice:
   sim.note(warrior,"Inherited "+sim.Warrior.TITLES[warrior.lineage]+" Warrior")
 if slot%4==1:
  var a=sim.u[slot]
  if not sim.Shooter.claim(a,choice) and a.lineage!=choice:
   sim.note(a,"Inherited "+sim.Shooter.TITLES[a.lineage]+" Shooter")
 if slot%4==2:
  var mage=sim.u[slot]
  if not sim.Wizard.claim(mage,choice) and mage.lineage!=choice:
   sim.note(mage,"Inherited "+sim.Wizard.TITLES[mage.lineage]+" Wizard")
 if slot%4==3: sim.claim_crown(slot/4,choice)
 peers[peer]=slot
 print("Active peers including host ",peers.size()+1)
 sim.Bots.handoff(sim,slot,true)
 if slot%4==3 and sim.crowns[slot/4].race!=choice:
  sim.note(sim.u[slot],"Inherited city   ·   "+sim.Kingdoms.NAMES[sim.crowns[slot/4].race])
 accept_slot.rpc_id(peer,slot)

@rpc("authority","reliable")
func accept_slot(slot:int):
 if slot<0:
  reset("Role occupied. Pick another team or role.")
  return
 mode="join"
 begin(slot)

@rpc("any_peer","call_remote","unreliable_ordered",1)
func controls(move:Vector2,aim:Vector3,fire:bool):
 var peer = multiplayer.get_remote_sender_id()
 if mode=="host" and peers.has(peer): apply_controls(peers[peer],move,aim,fire)

func apply_controls(slot,move,aim,fire):
 if not move.is_finite() or not aim.is_finite(): return
 var a = sim.u[slot]
 a.move=move.limit_length()
 a.aim=aim.normalized()
 a.fire=fire
 a.stamp=sim.clock

@rpc("any_peer","reliable")
func act(i:int,p:Vector2):
 var peer = multiplayer.get_remote_sender_id()
 if mode=="host" and peers.has(peer): local_command(peers[peer],i,p)

func local_command(id,i,p):
 var first=sim.effects.size()
 sim.command(id,i,p)
 if mode=="host": pending.append_array(sim.effects.slice(first))

@rpc("authority","call_remote","reliable",2)
func snapshot(data:PackedByteArray,length:int,orders:Dictionary):
 if mode!="join" or me<0 or length>2000000 or length<=0: return
 var state = bytes_to_var(data.decompress(length))
 if not state is Array: return
 sim.u=state[0]
 sim.banks=state[1]
 sim.clock=state[2]
 sim.winner=state[3]
 sim.effects.append_array(state[4])
 sim.notices=state[5]
 sim.humans=state[6]
 sim.shrine=state[7]
 sim.strikes=state[8]
 sim.feed=state[9]
 sim.crowns=state[10]
 sim.raid=state[11]
 sim.rallies[sim.u[me].t]=orders
 for t in 2: sim.march[t]=sim.crowns[t].orders[0]
 if seq==0: print("Received host state at ",sim.clock)
 seq+=1

func send_state():
 if peers.size()>0:
  var data = var_to_bytes([sim.u,sim.banks,sim.clock,sim.winner,pending,sim.notices,sim.humans,sim.shrine,sim.strikes,sim.feed,sim.crowns,sim.raid])
  var packed=data.compress()
  for peer in peers:
   snapshot.rpc_id(peer,packed,data.size(),sim.rallies[sim.u[peers[peer]].t])
 pending.clear()

func input_dir():
 if comms.busy() or options or roster or hud.atlas.expanded: return Vector2.ZERO
 return Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).limit_length()

func wizard_offset():
 return clampf(1.88/maxf(.01,-tan(pitch)),1,6)

func aim_point():
 var a = sim.u[me]
 if a.role in [1,2]:
  var forward = Vector2(-sin(yaw),-cos(yaw))
  var distance = 1.62 if a.role==1 else 4.6
  var reach = distance/maxf(.01,-tan(pitch))-(0. if a.role==1 else wizard_offset())
  return a.p+forward*clampf(reach,0,18)+(forward.orthogonal()*-1.1 if a.role==2 else Vector2.ZERO)
 var cursor=get_viewport().get_mouse_position()
 var spring=hud.atlas.spring_at(cursor)
 if spring: return spring.p
 if hud.atlas.bounds.has_point(cursor): return sim.clamp_map(hud.atlas.unproject(cursor))
 return world.point(cursor)

func issue(i,p=aim_point()):
 if studying_map(): return
 if tutorial:
  var a=sim.u[me]
  var cd=a.cd.duplicate()
  var call_ready=a.call_ready
  local_command(me,i,p)
  tutorial.command(a,i,p,cd,call_ready)
 elif mode=="join": act.rpc_id(1,i,p)
 else: local_command(me,i,p)
 if i==10 or (me%4==3 and i not in [11,2,13,sim.Fort.REINFORCE,sim.Bots.RALLY,sim.Bots.CALL] and (i<20 or i>=26)):
  last_target=p
  marker=.7

func rally_at(cursor):
 var spring=hud.atlas.spring_at(cursor)
 if spring: issue(sim.Bots.RALLY,spring.p)
 elif hud.atlas.bounds.has_point(cursor):
  issue(sim.Bots.RALLY,hud.atlas.unproject(cursor))

func set_graphics(level):
 graphics=clampi(level,0,3)
 fast=graphics==0
 get_viewport().msaa_3d=original_msaa if graphics>=2 else Viewport.MSAA_DISABLED
 get_viewport().scaling_3d_scale=[.60,.82,1.,1.][graphics]
 world.quality(graphics)
 graphics_notice=elapsed+2.

func toggle_graphics():
 set_graphics((graphics+1)%GRAPHICS.size())

func _unhandled_input(e):
 if comms.handle(e): return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F8:
  toggle_graphics()
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ESCAPE:
  if confirm_leave: confirm_leave=false
  elif options: set_options(false)
  elif roster: set_roster(false)
  elif hud.atlas.expanded: set_map(false)
  elif placement>=0: placement=-1
  elif me>=0 and sim.winner<0: set_options(true)
  elif mode!="menu": reset()
  return
 if me<0 or options:
  if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: hud.click(e.position)
  elif e is InputEventKey and e.pressed and not e.echo and mode=="menu" and not address.has_focus():
   match e.keycode:
    KEY_UP,KEY_DOWN: pick=posmod(pick+(1 if e.keycode==KEY_DOWN else -1),4)
    KEY_LEFT,KEY_RIGHT:
     var choice=posmod(selection()+(1 if e.keycode==KEY_RIGHT else -1),4 if pick in [0,2] else 3)
     set(["warrior_race","shooter_race","wizard_race","race"][pick],choice)
    KEY_ENTER,KEY_KP_ENTER: start(["solo","host","join"][hud.lobby_mode])
  return
 if sim.winner>=0:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo:
  if tutorial and not roster and not hud.atlas.expanded:
   if e.keycode==KEY_H or (tutorial.step==Tutorial.DONE and e.keycode in [KEY_ENTER,KEY_KP_ENTER]):
    tutorial=null
    return
  if e.keycode==KEY_T:
   set_roster(not roster)
   return
  if e.keycode==KEY_Z and not roster and not studying_map():
   if hud.atlas.expanded: rally_at(hud.get_local_mouse_position())
   elif placement<0: issue(sim.Bots.RALLY,aim_point())
   return
  if e.keycode==KEY_V:
   if hud.atlas.expanded:
    rally_at(hud.get_local_mouse_position())
   else: issue(sim.Bots.CALL,Vector2.ZERO)
   return
  if e.keycode==KEY_M: roster=false
 if roster:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.click(e.position)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M:
  set_map(not hud.atlas.expanded)
  return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_L and not studying_map():
  toggle_water()
  return
 if studying_map():
  if e is InputEventMouseButton and e.pressed and e.button_index==1 and hud.atlas.panel.has_point(e.position) and not hud.atlas.bounds.has_point(e.position):
   set_map(not hud.atlas.expanded)
  return
 if not hud.atlas.expanded and me%4 in [0,3] and e is InputEventMouseButton and e.button_index==1 and e.pressed and Rect2(18,18,259,48).has_point(e.position):
  if e.position.x>=207: set_options(true)
  else: set_roster(true)
  return
 if e is InputEventMouseButton and not e.pressed and e.button_index==1:
  dragging_map=false
  suppress_fire=false
 var atlas=hud.atlas
 if atlas.expanded or me%4 in [0,3]:
  if e is InputEventMouseMotion and dragging_map:
   focus=sim.clamp_map(atlas.unproject(e.position))
   return
  if e is InputEventMouseButton and e.pressed:
   if atlas.expanded:
    if e.button_index==1 and atlas.switch_rect().has_point(e.position):
     toggle_water()
     return
    var spring=atlas.spring_at(e.position)
    if spring and (not atlas.bounds.has_point(e.position) or atlas.spring_label(atlas.project(spring.p)).has_point(e.position)):
     if e.button_index==1 and me%4==3:
      focus=spring.p
      set_map(false)
     elif e.button_index==MOUSE_BUTTON_MIDDLE: rally_at(e.position)
     return
   if atlas.bounds.has_point(e.position):
    var p=sim.clamp_map(atlas.unproject(e.position))
    if atlas.expanded and e.button_index==MOUSE_BUTTON_MIDDLE:
     rally_at(e.position)
    elif me%4==3 and e.button_index==1:
     focus=p
     dragging_map=true
    elif me%4 in [0,3] and e.button_index in [1,2]:
     issue(10,p)
    elif me%4==3 and e.button_index in [4,5]:
     zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,61)
    return
   if atlas.panel.has_point(e.position) or atlas.expanded:
    if e.button_index==1: set_map(not atlas.expanded)
    return
 if me%4==3 and e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_Y and not atlas.expanded:
   placement=20+sim.Pop.FIELD
   return
  if e.keycode==KEY_U:
   issue(sim.Fort.REINFORCE,Vector2.ZERO)
   return
  if e.keycode==KEY_G:
   issue(13,Vector2.ZERO)
   return
  if e.keycode==KEY_Q and atlas.expanded:
   var cursor=get_viewport().get_mouse_position()
   var spring=atlas.spring_at(cursor)
   if spring: issue(12 if e.shift_pressed else 0,spring.p)
   elif atlas.bounds.has_point(cursor): issue(12 if e.shift_pressed else 0,atlas.unproject(cursor))
   return
  if e.keycode==KEY_TAB:
   army=(army+1)%4
   return
  if e.keycode==KEY_E:
   if not atlas.expanded or atlas.bounds.has_point(get_viewport().get_mouse_position()):
    issue((34 if e.shift_pressed else 30)+army)
   return
 if atlas.expanded: return
 if me%4 in [0,3] and e is InputEventMouseButton and e.pressed:
  if e.button_index==1 and hud.sidebar_click(e.position,me%4): return
  if placement>=0 and e.button_index in [1,2]:
   if e.button_index==1: issue(sim.Pop.BUILD if placement==20+sim.Pop.FIELD else placement,world.point(e.position))
   placement=-1
   return
 if e is InputEventMouseMotion and me%4 in [1,2]:
  var rate = .00082 if sim.u[me].scope else .0026
  yaw-=e.relative.x*rate
  pitch=clampf(pitch-e.relative.y*rate,-1.25,1.18 if me%4==1 else -.05)
 if e is InputEventMouseButton and e.pressed:
  if me%4 in [0,3] and e.button_index in [1,2]: issue(10)
  if me%4==1 and e.button_index==2: issue(2)
  if me%4==3 and e.button_index in [4,5]: zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,61)
 if e is InputEventKey and e.pressed and not e.echo:
  var i = [KEY_Q,KEY_E,KEY_F,KEY_R].find(e.keycode)
  if i==0 and e.shift_pressed and me%4==2: issue(0,sim.u[me].p)
  elif i>=0: issue(12 if i==0 and e.shift_pressed and me%4==3 else i)
  var j = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0].find(e.keycode)
  if j>=0 and (me%4==3 or j<5):
   placement=-1
   issue(20+j if me%4==3 else 5+j)
  if e.keycode==KEY_B: issue(11)
  if e.keycode==KEY_SPACE: focus=sim.u[me].p

func camera(dt):
 var cam = world.cam
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=52
 if me<0:
  cam.position=Vector3(-69.4+sin(elapsed*.12)*1.1,11.2,10)
  cam.look_at(Vector3(-85,3.3,-5))
  return
 var a = sim.u[me]
 var base = world.pos(a.p)
 if a.role in [1,2]:
  cam.fov=26 if a.scope else 75
  cam.rotation=Vector3(pitch,yaw,0)
  cam.position=base+Vector3.UP*1.62 if a.role==1 else base+Vector3.UP*4.6+Vector3(sin(yaw),0,cos(yaw))*wizard_offset()+cam.global_basis.x*1.1
 else:
  if a.role==3 and not studying_map(): focus=sim.clamp_map(focus+input_dir()*dt*zoom*.67)
  else: focus=focus.lerp(a.p,minf(1,dt*12))
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  cam.size=zoom if a.role==3 else 22
  cam.position=world.pos(focus)+Vector3(0,39,29)
  cam.look_at(world.pos(focus))

func wants_fire():
 return not comms.busy() and not options and not roster and not hud.atlas.expanded and not suppress_fire and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _process(dt):
 elapsed+=dt
 marker-=dt
 address.visible=mode=="menu" and hud.lobby_mode==2
 if mode=="connecting" and elapsed-connecting>9: reset("Connection timed out")
 if me>=0 and not studying_map() and not (options and mode=="solo"):
  acc+=minf(dt,.2)
  while acc>=.05:
   acc-=.05
   var movement = input_dir().rotated(-yaw)
   var aim = -Basis.from_euler(Vector3(pitch,yaw,0)).z
   var fire = wants_fire()
   if mode=="join": controls.rpc_id(1,movement,aim,fire)
   else:
    apply_controls(me,movement,aim,fire)
    var prev = sim.effects.size()
    var previous_wait=sim.u[me].wait
    sim.tick(.05)
    if tutorial:
     var hero=sim.u[me]
     tutorial.movement(hero,focus)
     if tutorial.step==Tutorial.SECOND and hero.role==1 and fire and hero.wait>previous_wait:
      tutorial.step=Tutorial.BACKUP
    pending.append_array(sim.effects.slice(prev))
    seq+=1
    if seq%2==0: send_state()
 if sim.winner>=0:
  roster=false
  if options: set_options(false)
  if hud.atlas.expanded: set_map(false)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 if me>=0 and sim.u[me].hp<=0: placement=-1
 camera(dt)
 if me>=0:
  if me%4==1 and sim.u[me].hit_seq!=last_hit:
   var a=sim.u[me]
   last_hit=a.hit_seq
   if a.hit_until>sim.clock: sound.cue(3 if a.critical or a.finish else 2,-16)
  for effect in sim.effects:
   var distance = sim.u[me].p.distance_to(effect[0])
   if distance<23:
    var tone = 0 if effect[3]==0 else (2 if effect[2] in [Color.CYAN,Color.AQUAMARINE] else 1)
    sound.cue(tone,-8-distance*.7)
 world.preview_race=race if me<0 and pick==3 else -1
 world.showcase(selection() if me<0 else -1,side,elapsed,pick)
 world.spell_preview={}
 if me>=0 and me%4==2 and not comms.busy() and not options and not hud.atlas.expanded and sim.u[me].hp>0 and sim.winner<0:
  var caster=sim.u[me]
  var q=sim.Wizard.aim(sim,caster,aim_point())
  var walls=sim.Wizard.layout(sim,caster,q,true) if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) else []
  world.spell_preview={q=q,walls=walls,site=sim.Wizard.summon_site(sim,caster,q)}
 if me>=0: world.adapt(dt)
 world.render(sim,me,dt)
 hud.queue_redraw()
