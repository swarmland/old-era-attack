extends RefCounted
const Rescue=preload("res://sim/resurrection.gd")
const Roster=preload("res://sim/roster.gd")
const LIGHT=Rescue.LIGHT

static func emblem(h,p,r,c):
 h.draw_circle(p,r,h.BASE)
 h.draw_arc(p,r,0,TAU,28,c,1.6,true)
 h.box(p.x-r*.6,p.y-r*.16,r*1.2,r*.32,c)
 h.box(p.x-r*.16,p.y-r*.6,r*.32,r*1.2,c)

static func map_icons(map,a):
 var h=map.hud
 var home=map.project(Rescue.shrine(a.t))
 var size=13 if map.expanded else 8
 var bodies=[]
 for id in Roster.heroes(a.t):
  var body=h.game.sim.u[id]
  if not Rescue.fallen(body): continue
  var p=map.project(body.p)
  if body.has("carrier"):
   h.draw_dashed_line(p,home,Color(LIGHT,.85),2.,6.)
   p+=Vector2(0,-size*1.6)
  bodies.append([p,body])
 if map.expanded or not bodies.is_empty():
  emblem(h,home,size,LIGHT)
  map.tag(home,"Resurrection shrine   ·   Deliver fallen heroes here")
 for pair in bodies:
  var b=pair[1]
  emblem(h,pair[0],size,LIGHT if b.has("carrier") else h.GOLD)
  map.tag(pair[0],"%s   ·   %ds   ·   "%[h.role_names[b.role],ceili(b.respawn)]+("In transit" if b.has("carrier") else "G to carry"))

static func marker(h,p,c,caption):
 var cam=h.game.world.cam
 var target=h.game.world.pos(p,2.7)
 if cam.is_position_behind(target): return
 var at=cam.unproject_position(target)
 if not Rect2(80,180,h.size.x-160,h.size.y-390).has_point(at): return
 var width=h.bold.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+46
 h.box(at.x-width*.5,at.y-14,width,28,h.BASE)
 emblem(h,at+Vector2(16-width*.5,0),10,c)
 h.label(at.x+11,at.y+5,caption,15,c,h.bold,true)

static func draw(h,sim,a):
 if a.hp<=0 or h.atlas.expanded or h.game.roster: return
 var carried=Rescue.carried(sim,a)
 var nearby=Rescue.nearest(sim,a)
 var home=Rescue.shrine(a.t)
 for id in Roster.heroes(a.t):
  var b=sim.u[id]
  if Rescue.fallen(b) and not b.has("carrier"):
   marker(h,b.p,h.GOLD,"%s  %ds"%[h.role_names[b.role],ceili(b.respawn)])
 if carried or (a.p.distance_to(home)<15 and (not h.focused() or nearby or h.game.comms.inspecting)):
  marker(h,home,LIGHT,"Resurrection shrine")
 if a.recall>0 or (not carried and not nearby): return
 var b=carried if carried else nearby
 var x=h.size.x*.5
 var y=h.size.y-223
 var text="Carry "+h.role_names[b.role]+" to shrine"
 if carried:
  var recall="B  Recall" if a.return_cd<=0 else "B in %ds"%ceili(a.return_cd)
  text="Drop   ·   %s   ·   %dm"%[recall,ceili(a.p.distance_to(home))]
 h.frame(x-169,y,338,38)
 h.keycap(x-156,y+8,"G")
 h.label(x-118,y+25,text,16,h.IVORY,h.bold)
 h.label(x+130,y+25,"%ds"%ceili(b.respawn),16,LIGHT,h.bold,true)
 h.bar(x-165,y+35,330,3,b.respawn/b.respawn_time,LIGHT)

static func status(h,sim,a):
 if not a.has("carrier"): return "Allies can carry you (G) and recall (B)"
 var helper=sim.u[a.carrier]
 if helper.recall>0: return "%s recalling you   ·   %.1fs"%[h.role_names[helper.role],helper.recall]
 return "%s carrying you   ·   %dm to shrine"%[h.role_names[helper.role],ceili(helper.p.distance_to(Rescue.shrine(a.t)))]
