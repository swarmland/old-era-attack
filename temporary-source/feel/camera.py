exec(open('.tmp/feel/edit.py').read().split("edit('gait")[0])
edit("game.gd",('var zoom = 33.', '''var zoom = 33.
var pending_zoom=0.
var zoom_anchor=Vector2.ZERO
var scope_fov=75.
var pan_speed=Vector2.ZERO'''),('var marker = 0.', '''var marker = 0.
var marker_label="Move"
var result_time=-1.'''),(' world.damage=preload',''' pending_zoom=0.
 scope_fov=75.
 pan_speed=Vector2.ZERO
 result_time=-1.
 world.damage=preload'''),('     zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,88)','     scroll_map(e.button_index,Vector2.ZERO)'),('''   var next=clampf(zoom+(3 if e.button_index==5 else -3),16,88)
   focus=sim.clamp_map(focus+(world.point(e.position)-focus)*(1.-next/zoom))
   zoom=next''','   scroll_map(e.button_index,(world.point(e.position)-focus)/zoom)'),('func camera(dt):','''func scroll_map(button,anchor):
 pending_zoom=clampf(zoom+pending_zoom+(3 if button==5 else -3),16.,88.)-zoom
 zoom_anchor=anchor

func pan_camera(dt):
 var input=input_dir() if not (tutorial_paused() or build_open or panning or dragging_map) else Vector2.ZERO
 # Ease starts and direction changes, stop immediately for precise placement.
 pan_speed=pan_speed.lerp(input,1.-exp(-19.*dt)) if input!=Vector2.ZERO else Vector2.ZERO
 return pan_speed

func camera(dt):'''),('  cam.fov=(26 if a.weapon==1 else 54) if a.scope else 75','''  var target_fov=(26. if a.weapon==1 else 54.) if a.scope and a.hp>0 else 75.
  scope_fov=lerpf(scope_fov,target_fov,1.-exp(-29.*dt))
  if absf(scope_fov-target_fov)<.02: scope_fov=target_fov
  cam.fov=scope_fov'''),('  var pan=input_dir() if not tutorial_paused() and not build_open and not panning and not dragging_map else Vector2.ZERO','  var pan=pan_camera(dt)'),('  if not tutorial_paused(): focus=sim.clamp_map(focus+input_dir()*dt*zoom*1.08)','''  if pending_zoom!=0.:
   var step=pending_zoom if absf(pending_zoom)<.01 else pending_zoom*(1.-exp(-22.*dt))
   pending_zoom-=step
   zoom+=step
   focus=sim.clamp_map(focus-zoom_anchor*step)
  if not tutorial_paused(): focus=sim.clamp_map(focus+pan_camera(dt)*dt*zoom*1.08)'''),('  last_target=p\n  marker=.7\n return true','''  marker_label=["Move","March","","Attack","Gather","","Build","","Rally","Wall","Garrison"][verb]
  last_target=p
  marker=.7
 return true'''),(' if Cmd.shows_target(i,player_role==Roster.KING):',''' if Cmd.shows_target(i,player_role==Roster.KING):
  marker_label="Move"
  if i in [Cmd.GATHER,Cmd.GATHER_ONE]: marker_label="Gather"
  elif i==Cmd.FARM or i in range(Cmd.BUILD,Cmd.ADVANCE): marker_label="Build"
  elif i in range(Cmd.ADVANCE,Cmd.DEFEND): marker_label="Advance"
  elif i in range(Cmd.DEFEND,Cmd.REINFORCE): marker_label="Defend"'''),(' var receipt=hero.get("receipt",{})',''' if sim.winner>=0:
  if result_time<0.:
   result_time=elapsed
   sound.cue("triumph" if hero.t==sim.winner else "lament",-9)
  return
 var receipt=hero.get("receipt",{})'''))
edit("hud.gd",('''  draw_arc(cam.unproject_position(game.world.pos(game.last_target)),9+game.marker*18,0,TAU,32,GOLD,3)''','''  var site=game.world.pos(game.last_target)
  if not cam.is_position_behind(site):
   var center=cam.unproject_position(site)
   var fade=smoothstep(0.,.2,game.marker)
   var radius=10.+18.*smoothstep(.41,.7,game.marker)
   var tint=Color(GOLD,fade)
   draw_arc(center,radius,0,TAU,32,Color(INK,.8*fade),5,true)
   draw_arc(center,radius,0,TAU,32,tint,2,true)
   for axis in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
    draw_line(center+axis*(radius-4.),center+axis*(radius+4.),tint,2,true)
   var y=center.y-radius-30.
   box(center.x-45,y,90,22,Color(INK,.86*fade))
   label(center.x,y+16,game.marker_label,14,tint,bold,true)'''),('  crown(Vector2(x+56,y+50),c,1.12)','''  var age=maxf(0.,game.elapsed-game.result_time)
  var reveal=1.-pow(1.-minf(1.,age/.64),3.)
  var span=566.*reveal
  box(x+590-span,y+86,span*2.,2.,Color(c,.87))
  crown(Vector2(x+56,y+50),c,1.12+.19*sin(reveal*PI))'''),('  label(x+32,y+600,"Your city    ·    %d food delivered    ·    %d staffed springs"%[town.delivered,town.supplied],15,IVORY)','''  var summary="Your city    ·    %d food delivered    ·    %d staffed springs"%[town.delivered,town.supplied]
  if a.role!=Roster.KING:
   var total=0
   for id in Roster.heroes(a.t): total+=sim.u[id].kills
   summary="Your contribution    ·    %d kills    ·    %d assists"%[a.kills,a.assists]
   if total>0: summary+="    ·    %d%% participation"%roundi(100.*(a.kills+a.assists)/total)
  label(x+32,y+600,summary,15,IVORY)'''))
edit("hud_canvas.gd",(' live=live or game.placement',' live=live or (game.result_time>=0. and game.elapsed-game.result_time<.7)\n live=live or game.placement'))
