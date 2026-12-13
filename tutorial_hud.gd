extends RefCounted
const Tutorial=preload("res://tutorial.gd")
const Roster=preload("res://roster.gd")

static func highlight(h,rect):
 var glow=.5+.5*sin(h.game.elapsed*5.)
 h.draw_rect(rect.grow(3),Color(h.GOLD,.16+.13*glow),false,6.)
 h.draw_rect(rect.grow(1),h.GOLD,false,2.)

static func ring(h,p,radius):
 var r=radius+3.*sin(h.game.elapsed*4.)
 h.draw_arc(p,r,0,TAU,56,h.INK,6,true)
 h.draw_arc(p,r,0,TAU,56,h.GOLD,3,true)
 h.diamond(p.x,p.y-r-7,6,h.GOLD)

static func map_guide(h,sim,a):
 var atlas=h.atlas
 var lesson=h.game.tutorial
 var x=atlas.panel.position.x
 var y=atlas.panel.end.y-52
 var w=atlas.panel.size.x
 var key="L"
 var text="Open the water layer to find guarded springs."
 if atlas.water_view:
  var closest=null
  for spring in atlas.springs():
   if not closest or a.p.distance_squared_to(spring.p)<a.p.distance_squared_to(closest.p): closest=spring
  if closest: ring(h,atlas.project(closest.p),23.)
  text="Water limits population and irrigates farms. Close the map to inspect your controls."
 else:
  for unit in sim.u.values():
   if unit.k=="palace" and unit.t!=a.t:
    ring(h,atlas.project(unit.p),32.)
    break
  if lesson.water_seen or lesson.step==Tutorial.INSPECT: text="Siege the keep or defeat the King inside. Close the map to continue."
 if lesson.water_seen or lesson.step==Tutorial.INSPECT:
  key="M"
  highlight(h,Rect2(atlas.panel.end.x-127,atlas.panel.position.y+14,111,39))
 else: highlight(h,atlas.switch_rect())
 h.box(x+3,y,w-6,49,h.BASE)
 h.keycap(x+23,y+12,key)
 h.label(x+64,y+30,text,16,h.IVORY,h.bold)
 h.label(x+w-287,y+30,"%d / %d     Paused     N  Next     H  End guide"%[lesson.step+1,Tutorial.DONE],14,h.GOLD,h.bold)

static func draw(h,sim,a):
 var game=h.game
 var lesson=game.tutorial
 if h.atlas.expanded:
  if lesson.paused(): map_guide(h,sim,a)
  return
 var slot=lesson.slot(a.role)
 if lesson.step==Tutorial.MAP:
  highlight(h,Rect2(h.atlas.panel.position,Vector2(338,42)))
 elif lesson.step==Tutorial.INSPECT:
  for i in 4: highlight(h,h.inspect_box(i))
 elif lesson.step==Tutorial.BACKUP and a.role!=Roster.KING:
  highlight(h,Rect2(225,h.size.y-48,93,29) if a.role==Roster.SHOOTER else Rect2(h.size.x*.5+202,h.size.y-48,178,29))
 elif slot>=0 and a.role==Roster.SHOOTER:
  highlight(h,h.skill_box(a.weapon))
 elif slot>=0:
  highlight(h,h.skill_box(slot))
 if lesson.step==Tutorial.MOVE and Roster.click_hero(a.role):
  var goal=lesson.origin+Vector2(6 if a.t==0 else -6,0)
  var point=game.world.cam.unproject_position(game.world.pos(goal))
  ring(h,point,19.)
 if a.role==Roster.KING and lesson.step==Tutorial.SPECIAL:
  var farm=lesson.farm(sim,a.t)
  if farm:
   var p=game.world.cam.unproject_position(game.world.pos(farm.p))
   if Rect2(280,214,h.size.x-640,h.size.y-380).has_point(p):
    ring(h,p,clampf(2.5*h.size.y/game.zoom,25.,80.))
 var card=lesson.prompt(a,sim)
 var done=lesson.step==Tutorial.DONE
 var x=h.size.x*.5-292
 var y=94
 var color=h.TEAMS[a.t] if done else h.GOLD
 h.frame(x,y,584,112)
 h.gradient(Rect2(x+1,y+1,582,110),Color(color,.11),Color(color,0.),true)
 for j in Tutorial.DONE:
  var value=1. if j<lesson.step else 0.
  if lesson.step==Tutorial.MOVE and j==lesson.step: value=lesson.distance/2.
  var start=x+16+j*33
  h.box(start,y+15,28,5,color if j==lesson.step else h.LINE)
  if value>0: h.box(start,y+15,28*minf(1.,value),5,h.TEAMS[a.t])
 h.label(x+286,y+24,"%d / %d"%[mini(lesson.step+1,Tutorial.DONE),Tutorial.DONE],14,h.FAINT,h.bold)
 if lesson.paused(): h.label(x+343,y+24,"Paused",14,color,h.bold)
 if not done: h.label(x+414,y+24,"N  Next    H  End guide",14,h.FAINT,h.bold)
 h.box(x+16,y+38,88,57,h.BASE)
 h.draw_rect(Rect2(x+16,y+38,88,57),color,false,1.5)
 h.label(x+60,y+74,card[0],19,color,h.bold,true)
 for i in [1,2]:
  var font=h.bold if i==1 else h.body
  var n=20 if i==1 else 16
  while n>12 and font.get_string_size(card[i],HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>443: n-=1
  h.label(x+123,y+(60 if i==1 else 87),card[i],n,h.IVORY if i==1 else h.FAINT,font)
