extends SceneTree

var g
var errors=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  errors+=1
  push_error(label)

func mouse(p,button=1,shift=false,ctrl=false,pressed=true):
 var e=InputEventMouseButton.new()
 e.button_index=button
 e.position=p
 e.pressed=pressed
 e.shift_pressed=shift
 e.ctrl_pressed=ctrl
 g._unhandled_input(e)

func key(code,shift=false):
 var e=InputEventKey.new()
 e.keycode=code
 e.pressed=true
 e.shift_pressed=shift
 g._unhandled_input(e)

func _initialize(): run.call_deferred()

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.pick=3
 g.start("solo",false)
 g.set_process(false)
 g.camera(.016)
 await process_frame
 var h=g.hud
 var cmd=h.Field.Command
 var ui=g.squad_ui
 var sim=g.sim
 var king=sim.u[g.me]
 var p=king.p+Vector2(4,2)
 var sword=sim.spawn("soldier",0,p)
 var archer=sim.spawn("archer",0,p+Vector2(2,0))
 var screen=g.world.cam.unproject_position(g.world.pos(p))
 mouse(screen-Vector2(22,35))
 var motion=InputEventMouseMotion.new()
 motion.position=g.world.cam.unproject_position(g.world.pos(archer.p))+Vector2(20,24)
 g._unhandled_input(motion)
 var preview=ui.box_members(g)
 await process_frame
 mouse(motion.position,1,false,false,false)
 check(ui.ids==preview and ui.ids.has(sword.id) and ui.ids.has(archer.id),"Marquee preview matches released selection")
 ui.select(g,PackedInt32Array([sword.id,archer.id]),false)
 var first=cmd.group_box(h,0).get_center()
 mouse(first)
 check(ui.groups.get(KEY_1)==ui.ids and not ui.drag,"Save a selection with the plus chip")
 var chip=cmd.selection_box(h,0).get_center()
 mouse(chip)
 check(ui.ids==PackedInt32Array([sword.id]),"Isolate a troop type")
 mouse(first)
 check(ui.ids.size()==2 and g.focus==sword.p,"Recall and locate a saved group")
 mouse(chip,1,true)
 check(ui.ids==PackedInt32Array([archer.id]),"Shift-click removes only the chosen type")
 mouse(first,2)
 check(not archer.has("directive"),"Right-click on control groups never moves troops")
 sword.hp=0
 ui.prune(g)
 check(ui.groups[KEY_1]==ui.ids,"Saved groups drop fallen members")
 ui.clear()
 mouse(first,1,false,true)
 check(ui.groups.is_empty(),"Ctrl-click empty selection clears group")
 var worker=sim.u[10]
 worker.job=-1
 key(KEY_N,true)
 check(ui.ids.size()==1 and cmd.duty(sim,sim.u[ui.ids[0]])==4,"Jump to an idle villager")
 var gold=sim.u.values().filter(func(b):return b.k==sim.SITES[0] and b.hp>0 and not sim.Vale.guarded(sim,b))[0]
 var pin=Rect2(h.size*.5,Vector2(36,36))
 h.site_pins[gold.id]=pin
 ui.select(g,PackedInt32Array([worker.id]),false)
 mouse(pin.get_center(),2)
 check(worker.job==gold.id,"Raised resource pin dispatches to the deposit instead of the ground behind it")
 h.site_pins.clear()
 var field=sim.u.values().filter(func(b):return b.t==0 and b.k=="farm")[0]
 worker.job=field.id
 mouse(cmd.FARMERS.get_center())
 check(ui.ids.has(worker.id),"Select farmers without recalling the army")
 mouse(cmd.FARMERS.get_center())
 check(g.focus==sim.u[ui.ids[0]].p,"Second click locates farmers")
 var site=sim.Fort.point(0,82,-18)
 g.focus=site
 g.camera(.016)
 var tile=h.size*.5+Vector2(97,0)
 var before=g.world.point(tile)
 mouse(tile,MOUSE_BUTTON_WHEEL_UP)
 g.camera(.016)
 check(before.distance_to(g.world.point(tile))<.02,"Zoom anchors the ground under the pointer")
 mouse(tile,MOUSE_BUTTON_MIDDLE)
 motion.position=tile+Vector2(50,0)
 motion.relative=Vector2(50,0)
 g._unhandled_input(motion)
 mouse(motion.position,MOUSE_BUTTON_MIDDLE,false,false,false)
 check(g.focus.x<site.x and ui.ids.has(worker.id) and not g.panning,"Middle drag pans without disturbing orders")
 g.focus=site
 g.camera(.016)
 sim.banks[0][1]=0
 key(KEY_Y)
 var plan=sim.RTS.build_plan(sim,0,[worker],sim.Production.FARM,site)
 check(plan.error!="" and not worker.has("directive"),"Preview catches missing wood without assigning a builder")
 await process_frame
 mouse(h.size*.5)
 check(g.placement==g.Cmd.FARM and sim.banks[0][1]==0,"Rejected placement stays active at no cost")
 sim.banks[0][1]=100
 mouse(h.size*.5)
 check(g.placement<0 and sim.banks[0][1]==55 and worker.has("directive"),"Retry sends the selected builder and charges once")
 await process_frame
 g.queue_free()
 await process_frame
 quit(int(errors>0))
