extends SceneTree
# Repeatable effects reel. Every shot passes through the live visibility
# checks and the same effect queue used in a match.
const DT=1./30.
const PALETTE=[Color.ORANGE,Color("7cdaff"),Color.AQUAMARINE,Color("d7a0ff"),Color.GOLD]

func _initialize(): capture.call_deferred()

func capture():
 var args=OS.get_cmdline_user_args()
 var tier=0 if "potato" in args else 3
 var folder="res://.tmp/particles/"+("latest" if args.is_empty() else args[0])+"/"
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
 var g=load("res://.tmp/fx/main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=2
 g.start("solo",false)
 g.hud.visible=false
 g.address.visible=false
 g.set_graphics(tier)
 var w=g.world
 var m=g.sim
 var actor=m.u[2]
 var target=Vector2(-21,0)
 var cam=w.cam
 w.showcase(-1,0,0.,2)
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=43.
 for scene in 7:
  var dragon=scene==6
  if dragon:
   m.clock=m.Dragon.WAKE
   m.Dragon.update(m)
   m.Dragon.provoke(m)
   target=m.Dragon.DEN+Vector2(0,9)
  elif scene==5: target=Vector2(1.29,7)
  var focus=w.pos(target,1.07)
  var eye=Vector3(4.8,3.25,6.6)
  if scene==4: eye=Vector3(1.5,6.9,4.4)
  if scene==5:
   focus=w.pos(target,.39)
   eye=Vector3(.74,1.15,3.22)
  if dragon:
   focus=w.pos(target,2.)+Vector3(0,0,-4.)
   eye=Vector3(10.,2.4,4.)
  for f in 45:
   var t=f*DT
   m.clock+=DT
   actor.p=target
   actor.face=.31
   if scene==5:
    actor.p+=Vector2(-1.48+t*2.24,0.)
    actor.face=PI*.5
   if dragon:
    var boss=m.u[m.raid.id]
    boss.wait=.7 if f<21 else 0.
    if f in [4,10,16]:
     m.fx(m.Dragon.DEN,target,m.Dragon.FIRE)
     m.fx(target,target,m.Dragon.FIRE,2.2)
   elif scene<5:
    if f==5:
     actor.cd[0]+=1.
     m.fx(target,target,PALETTE[scene],3.)
    if scene==4 and f in [3,8,13,18]:
     m.fx(target+Vector2(-4.,2.-f*.25),target,Color.CYAN)
   cam.position=focus+eye.rotated(Vector3.UP,t*.08)
   cam.look_at(focus)
   w.render(m,2,DT)
   await process_frame
   RenderingServer.force_draw(false)
   if root.get_texture().get_image().save_jpg(folder+"%04d.jpg"%(scene*45+f),.96)!=OK:
    quit(1)
    return
 quit()
