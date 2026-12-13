extends SceneTree
const DEFAULT_SESSION="squad"
var bookmarks=[]
var seek_to=-1
var rate=1.
const Reader=preload("res://playtest/reader.gd")
var g
var role=-1
var camera_mode=-1
var frozen=false
var frame=0
var cut=0
var film=false
var anchor=3

func _initialize():
 root.window_input.connect(replay_input)
 run.call_deferred()

func replay_input(event):
 if film or not event is InputEventKey or not event.pressed or event.echo: return
 if event.keycode==KEY_SPACE: frozen=not frozen
 if event.keycode>=KEY_0 and event.keycode<=KEY_4: camera_mode=event.keycode-KEY_1
 if event.keycode==KEY_ESCAPE: quit()
 if event.keycode==KEY_TAB: rate=1. if rate>=4. else rate*2.
 if event.keycode in [KEY_LEFT,KEY_RIGHT] and bookmarks:
  seek_to=clampi(int(frame/20)+(15 if event.keycode==KEY_RIGHT else -15),0,bookmarks.size()-1)
  frozen=false

func choose(m):
 if camera_mode>=0: return camera_mode
 if m.winner>=0: return maxi(0,role)
 if role>=0 and frame<cut and (m.u[role].hp>0 or frame<cut-115): return role
 var next=[3,0,1,2,0,1,3,2][int(frame/150)%8]
 if frame>=11000 and frame<21600 and next==2: next=1
 if frame>=21900 and frame<22200: next=1 if frame<22050 else 2
 if m.u[next].hp<=0: next=3
 cut=(int(frame/150)+1)*150
 return next

func ruler(m):
 var current=m.u.get(anchor)
 if frame%150==0 or not current or current.hp<=0:
  anchor=3
  var best=0.
  for b in m.u.values():
   if b.t!=0 or b.hp<=0 or b.k not in ["villager","cavalry","archer","siege","soldier"]: continue
   var score=b.p.distance_to(m.u[3].p)
   if b.k=="siege": score+=900
   if b.k=="villager" and frame%900<450: score+=800
   if score>best and frame>=150:
    best=score
    anchor=b.id
 var p=m.u[anchor].p
 if anchor==3: p+=Vector2(9,0)
 g.focus=p if g.focus.distance_to(p)>25. else g.focus.lerp(p,.32)
 g.zoom=52. if anchor==3 else 44.
 g.hud.atlas.expanded=frame%150>=110 and m.winner<0
 g.hud.atlas.layout()

func run():
 var args=OS.get_cmdline_user_args()
 if args.size(): camera_mode=int(args[0])
 var first=int(args[1]) if args.size()>1 else 0
 var limit=int(args[2]) if args.size()>2 else 100000
 film=OS.has_feature("movie") or args.size()>2
 var session=args[3] if args.size()>3 else DEFAULT_SESSION
 if not session.is_valid_identifier() or camera_mode not in [-1,0,1,2,3]:
  quit(1)
  return
 var file=FileAccess.open("res://recordings/"+session+"/game.bin",FileAccess.READ)
 if not file or first%20!=0:
  push_error("Expected a recording and a start frame divisible by 20")
  quit(1)
  return
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.side=0
 g.mode="solo"
 g.address.visible=false
 g.set_graphics(1)
 g.graphics_notice=0.
 g.world.showcase(-1,0,0,0)
 g.hud.atlas.game=g
 g.hud.atlas.layout()
 if not film:
  var index=0
  while file.get_position()+4<=file.get_length():
   if index%20==0: bookmarks.append(file.get_position())
   var n=file.get_32()
   file.seek(file.get_position()+n)
   index+=1
  file.seek(0)
 for skip in first:
  var length=file.get_32()
  file.seek(file.get_position()+length)
 frame=first
 if film: RenderingServer.render_loop_enabled=false
 var m=g.sim
 var end_frames=0
 while frame<limit:
  if seek_to>=0:
   frame=seek_to*20
   file.seek(bookmarks[seek_to])
   seek_to=-1
   m.winner=-1
   m.clock=0.
   m.effects.clear()
   end_frames=0
   role=-1
   cut=0
  if frozen:
   await process_frame
   continue
  if m.winner==-1:
   if file.get_position()>=file.get_length() or not Reader.install(m,0,frame,file.get_var()):
    push_error("Bad recording frame "+str(frame))
    quit(1)
    return
  else:
   end_frames+=1
   m.effects.clear()
  var next=choose(m)
  if role!=next:
   role=next
   g.me=role
   g.pick=role
   g.hud.atlas.expanded=false
   g.focus=m.u[role].p
   anchor=3
   g.yaw=m.u[role].face-PI
   g.last_hit=m.u[1].hit_seq
   print("CUT ",frame," ",role)
  g.elapsed=m.clock
  if role==3: ruler(m)
  if role==1:
   var hero=m.u[role]
   g.yaw=lerp_angle(g.yaw,hero.face-PI,.68)
   g.pitch=asin(clampf(hero.aim.y,-1.,1.))
  g.camera(.1)
  g.play_effects()
  if role==2 and m.u[2].spell: g.preview_spell()
  else: g.world.spell_preview={}
  g.world.render(m,role,.1)
  g.hud.queue_redraw()
  if film:
   RenderingServer.force_draw(false,.1)
   await process_frame
  else: await create_timer(.1/rate).timeout
  frame+=1
  if end_frames>=40: break
 print("DONE ",frame," winner ",m.winner)
 quit()
