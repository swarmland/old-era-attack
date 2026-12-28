extends SceneTree
var host
var friend
var third
var active
var screen
var overlay
var cursor=Vector2(574,508)
var pulse=0.
var chapter=""
var subtitle=""
var n=0
const FPS=24
func _initialize(): run.call_deferred()
func seat():
 var view=SubViewport.new()
 view.size=Vector2i(1440,900)
 view.own_world_3d=true
 view.render_target_update_mode=SubViewport.UPDATE_DISABLED
 root.add_child(view,true)
 set_multiplayer(SceneMultiplayer.new(),view.get_path())
 var game=load("res://.tmp/lobbyfilm/game.gd").new()
 game.name="Crownfall"
 view.add_child(game)
 game.sound.muted=true
 return game
func paint():
 if not active:return
 var h=active.hud
 var ink=Color("ffe3a2")
 overlay.draw_rect(Rect2(0,900,1440,100),Color("170f0b"))
 overlay.draw_rect(Rect2(0,900,1440,2),Color("ba904c"))
 overlay.draw_string(h.display,Vector2(42,960),chapter,HORIZONTAL_ALIGNMENT_LEFT,-1,24,ink)
 overlay.draw_rect(Rect2(265,926,1,48),Color("805334"))
 overlay.draw_string(h.body,Vector2(297,960),subtitle,HORIZONTAL_ALIGNMENT_LEFT,-1,29,Color("fff4e4"))
 if cursor.x<0:return
 if pulse>0:overlay.draw_arc(cursor,12+(1.-pulse)*32,0,TAU,48,Color(ink,pulse),4,true)
 var shape=PackedVector2Array([cursor,cursor+Vector2(3,29),cursor+Vector2(10,21),cursor+Vector2(17,34),cursor+Vector2(23,31),cursor+Vector2(16,18),cursor+Vector2(27,17),cursor])
 overlay.draw_polyline(shape,Color("190c05"),5,true)
 overlay.draw_colored_polygon(shape,Color("fff3cf"))
func show_game(g):
 if active:active.get_parent().render_target_update_mode=SubViewport.UPDATE_DISABLED
 active=g
 var view=g.get_parent()
 view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 screen.texture=view.get_texture()
func caption(who,t):
 chapter=who
 subtitle=t
 print("MARK ",n," ",who,"|",t)
func frame():
 pulse=maxf(0.,pulse-.09)
 overlay.queue_redraw()
 n+=1
 await process_frame
func hold(seconds):
 for j in roundi(seconds*FPS):await frame()
func point(p,secs):
 var start=cursor
 var count=roundi(FPS*secs)
 for j in count:
  cursor=start.lerp(p,smoothstep(0.,1.,float(j+1)/count))
  var e=InputEventMouseMotion.new()
  e.position=cursor
  active.get_parent().push_input(e,true)
  await frame()
func click(id,secs=.72):
 for b in active.hud.buttons:
  if b[1]!=id:continue
  await point(b[0].get_center(),secs)
  await hold(.18)
  print("CLICK ",n)
  pulse=1.
  var e=InputEventMouseButton.new()
  e.button_index=1
  e.pressed=true
  e.position=cursor
  active._unhandled_input(e)
  await hold(.45)
  return
 fail("missing button %d"%id)
func fail(s):
 push_error(s)
 quit(1)
func wait_until(ok):
 for j in 150:
  if ok.call():return
  await frame()
 fail("timeout "+subtitle)
func run():
 host=seat()
 friend=seat()
 third=seat()
 screen=TextureRect.new()
 screen.size=Vector2(1440,900)
 root.add_child(screen)
 overlay=Node2D.new()
 root.add_child(overlay)
 overlay.draw.connect(paint)
 show_game(host)
 caption("Host","Choose your role first. We’ll take King on Tide.")
 await hold(.85)
 await click(3)
 await hold(.68)
 caption("Host","Create an invite-only lobby for both teams.")
 await click(21)
 await click(6,.52)
 if not host.lobby.staging or host.me!=3:fail("host seat")
 await hold(.55)
 caption("Host","Copy the private invite and share it with friends.")
 await click(38)
 await hold(1.45)
 if not Engine.has_meta("demo_clip"):fail("clipboard")
 show_game(friend)
 cursor=Vector2(514,412)
 caption("Guest 1","Pick a preferred role, then open Join game.")
 await hold(.42)
 await click(2)
 await click(22)
 caption("Guest 1","Paste the invite to see the live team roster.")
 await click(42,.45)
 await click(6,.52)
 await wait_until(func():return friend.matcher.visible())
 await hold(.4)
 if friend.matcher.recommended!=6:fail("unexpected best fit")
 caption("Guest 1","Best fit suggests Ember Wizard to even out the teams.")
 await point(Vector2(1084,464),.64)
 await hold(2.24)
 caption("Guest 1","Want to play with the host? Pick the open Wizard seat on Tide.")
 await click(52,.89)
 await hold(.75)
 await click(62)
 await wait_until(func():return friend.me==2 and friend.lobby.staging)
 await point(Vector2(836,643),.52)
 await hold(1.27)
 show_game(third)
 third.address.text=Engine.get_meta("demo_clip")
 third.address.secret=true
 third.start("join",true,true)
 await wait_until(func():return third.matcher.visible())
 await hold(.2)
 caption("Guest 2","Tide’s Wizard and King are taken. Ember still has all four roles.")
 await point(Vector2(617,517),.63)
 await hold(1.7)
 caption("Guest 2","Confirm Warrior on Ember.")
 await click(54,.72)
 await click(64,.65)
 await wait_until(func():return third.me==4 and third.lobby.staging and host.peers.size()==2)
 await hold(.82)
 show_game(host)
 caption("Host","The host checks both teams. Bots will fill the five open seats.")
 await hold(.35)
 await point(Vector2(821,613),.71)
 await hold(1.55)
 await click(6)
 await wait_until(func():return host.sim.clock>0. and third.sim.clock>0. and friend.sim.clock>0.)
 caption("Live match","All three players are in. The King commands Tide from above.")
 cursor=Vector2(-1,-1)
 await hold(2.4)
 show_game(friend)
 caption("Live match","Same match, now from the Tide Wizard’s view.")
 await hold(2.45)
 print("COMPLETE ",n," ",host.sim.humans," ",host.sim.clock)
 quit()
