extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_unhandled_input(false)
 g.pick=1
 g.start("solo",false)
 g.set_graphics(3)
 var m=g.sim
 var a=m.u[1]
 g.hud.compact=true
 g.graphics_notice=0.
 Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
 a.p=Vector2(-11,0)
 m.u[4].p=Vector2(14,0)
 m.u[4].goal=m.u[4].p
 m.humans[4]=true
 g.yaw=-PI*.5
 for f in 450:
  g.pitch=-.018-.14*(smoothstep(238.,265.,f)-smoothstep(274.,302.,f))
  match f:
   55:g.issue(g.Cmd.RELOAD)
   94:g.issue(g.Cmd.JUMP)
   126:g.issue(g.Cmd.EQUIP+1)
   164,203:g.issue(g.Cmd.THIRD)
   235:g.issue(g.Cmd.EQUIP+2)
   319:g.issue(g.Cmd.EQUIP)
   388:g.issue(g.Cmd.EQUIP+3)
  var moving=f<44 or (f>=86 and f<121) or (f>307 and f<345)
  var fire=(f>=16 and f<=42) or f in [174,175,211,212,272,273,426,427] or (f>=346 and f<377)
  if f%3!=0:
   g.apply_controls(1,Vector2.RIGHT if moving else Vector2.ZERO,-Basis.from_euler(Vector3(g.pitch,g.yaw,0)).z,fire,g.FPS.CROUCH if f>=43 and f<=78 else 0)
   m.tick(.05)
  g.acc=-1.
  g._process(1./30.)
  g.world.stable_time=0.
  g.world.slow_time=0.
  await RenderingServer.frame_post_draw
  if f in [10,149,180,259,341,417]:root.get_texture().get_image().save_png("res://.tmp/arsenal/game"+str(f)+".png")
 quit()
