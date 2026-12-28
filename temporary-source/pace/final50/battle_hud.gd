extends RefCounted
const Roster=preload("res://roster.gd")
const Loadouts=preload("res://loadouts.gd")
const Rescue=preload("res://rescue_hud.gd")
const DARK=Color("081522f5")
const READY=Color("7aeac0")
const WARN=Color("ff9877")
const GOALS=[0,86,162,286,380]

static func score(h,sim,a):
 var mid=h.size.x*.5
 for team in 2:
  var dir=team*2-1
  var x=mid-304 if team==0 else mid+56
  var health=h.palace_health(sim,team)
  var tint=h.TEAMS[team]
  var alive=sim.king_alive(team)
  var race=sim.crowns[team].race
  var edge=PackedVector2Array([Vector2(mid+dir*331,0),Vector2(mid+dir*304,48),Vector2(mid,48),Vector2(mid,0)])
  h.draw_colored_polygon(edge,DARK)
  h.draw_polyline(edge,h.BRASS,1.3,true)
  h.gradient(Rect2(x,0,248,42),Color(tint,.22),Color(tint,0.))
  var badge=mid+dir*282
  if alive: h.crest(Vector2(badge,20),race,.68)
  else: h.glyph("heart",badge,20,h.FAINT,.84)
  h.label(mid+dir*219,27,Roster.TEAMS[team].to_upper() if alive else "FALLEN",18,tint if alive else h.FAINT,h.bold,true)
  if team==a.t: h.diamond(mid+dir*168,21,4,h.GOLD)
  h.atlas.castle(Vector2(mid+dir*141,21),tint,.95)
  var percent="%d%%"%ceili(health*100.)
  h.label(mid+dir*99,27,percent,17,h.IVORY,h.bold,true)
  h.box(x,41,248,5,h.LINE)
  h.box(x+(248*(1.-health) if team==0 else 0.),41,248*health,5,tint)
  h.explain(Rect2(x,0,248,48),Roster.TEAMS[team]+"   ·   "+Roster.RACES[race],("Your keep" if team==a.t else "Enemy keep")+"   ·   "+percent+" health")
 var face=PackedVector2Array([Vector2(mid-65,0),Vector2(mid-54,48),Vector2(mid+54,48),Vector2(mid+65,0)])
 h.draw_colored_polygon(face,Color("101823"))
 h.draw_polyline(face,h.GOLD,1.5,true)
 h.label(mid,32,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],24,h.IVORY,h.bold,true)

static func shrine(h,sim,joined):
 var s=sim.shrine
 var open=sim.shrine_open()
 var owned=s.owner>=0
 var x=h.size.x*.5-(304 if joined else 114)
 var rect=Rect2(x,50,226,36)
 var tint=h.GOLD
 var side="North" if s.p.y<0 else "South"
 var seconds=ceili((s.closes if open else s.opens)-sim.clock)
 var detail="Opens in %ds"%seconds
 var status="%ds"%seconds
 var symbol="clock"
 if owned:
  tint=h.TEAMS[s.owner]
  status=Roster.TEAMS[s.owner]
  detail=status+" secured"
  symbol="check"
 elif open:
  if absf(s.progress)>.01: tint=h.TEAMS[0 if s.progress>0 else 1]
  if s.contested: tint=WARN
  symbol="power" if s.contested else "flag"
  detail=("Contested" if s.contested else "Open")+"   ·   %ds remaining"%seconds
 h.draw_rect(rect,DARK)
 h.gradient(rect,Color(tint,.17),Color(tint,0.),true)
 h.diamond(x+19,67,9,tint)
 h.diamond(x+19,67,4,h.INK)
 h.label(x+36,73,side+" shrine",16,h.IVORY,h.bold)
 h.glyph(symbol,x+158,67,tint,.78)
 h.label(x+192,73,status,15,tint,h.bold,true)
 if open:
  h.box(x,83,226,3,h.LINE)
  h.box(x,83,226*clampf(absf(s.progress)/sim.HOLD_SECONDS,0.,1.),3,tint)
 h.explain(rect,side+" shrine   ·   "+detail,"Hold for four seconds to summon two treants. Both teams in the circle pause capture.")

static func requirements(h,sim,a,y,title_text,progress):
 var f=sim.crowns[a.t].fort
 var values=[progress,mini(2,f.sites.size()),mini(sim.Fort.LOADS,f.supply),mini(sim.Fort.LEVELS,sim.Fort.levels(sim,a.t))]
 var limits=[1.,2,sim.Fort.LOADS,sim.Fort.LEVELS]
 var titles=[title_text,"Rich sites","Supplies","Hero levels"]
 var hints=["Research begins after the first delivery. Holding rich sites speeds it up.","Clear gold-ringed camps and send villagers to gather there.",
  "Gather resources from rich sites to prepare the assault.","Earn levels with the Warrior and Wizard."]
 var remaining=sim.Fort.research_eta(f)
 if remaining>0:
  hints[0]="About %d:%02d of research left at current control. Hold up to three rich sites to speed it up."%[int(remaining/60),remaining%60]
 elif remaining==0:
  hints[0]="Research complete. Meet the site, supply and hero level requirements to attack the castle."
 var x=h.size.x*.5-76
 if y>50: x=h.size.x*.5-190
 h.box(x,y,380,36,DARK)
 for i in 4:
  var left=x+GOALS[i]
  var width=GOALS[i+1]-GOALS[i]
  var fill=float(values[i])/limits[i]
  var complete=fill>=1.
  var tint=READY if complete else (h.GOLD if i<2 else h.FAINT)
  var text="%d%%"%floori(100.*progress) if i==0 else "%d/%d"%[values[i],limits[i]]
  h.glyph(["academy","flag","cart","prism"][i],left+17,y+17,tint,.78)
  h.label(left+width*.5+12,y+23,text,15,READY if complete else h.IVORY,h.bold,true)
  h.box(left+4,y+33,width-8,2,h.LINE)
  if fill>0: h.box(left+4,y+33,(width-8)*minf(fill,1.),2,tint)
  h.explain(Rect2(left,y,width,36),titles[i]+"   ·   "+("Complete" if complete else text),hints[i])

# Project on the camera's horizontal axes without foreshortening steep views.
static func bearing(delta:Vector2,axis:Basis) -> Vector2:
 var right=Vector2(axis.x.x,axis.x.z).normalized()
 return Vector2(delta.dot(right),delta.dot(Vector2(-right.y,right.x))).normalized()

static func squad(h,sim,a,y):
 var x=h.size.x-358
 h.box(x,y,338,56,DARK)
 for slot in Roster.members(a.t):
  if slot==a.id: continue
  var b=sim.u[slot]
  var down=b.hp<=0
  var tint=WARN if b.hp<=b.cap*.4 else h.TEAMS[a.t]
  var delta=b.p-a.p
  var distance="%dm"%roundi(delta.length())
  var status="Player" if sim.humans.has(slot) else "AI"
  var center=Vector2(x+26,y+25)
  var fraction=b.hp/b.cap
  if down:
   distance="%ds"%ceili(b.respawn) if b.respawn>0 else "×"
   status="Down" if b.respawn>0 else "Fallen"
   fraction=b.respawn/b.respawn_time if b.respawn>0 else 0.
   tint=h.GOLD if b.respawn>0 else h.FAINT
  h.gradient(Rect2(x,y,110,56),Color(tint,.13),Color(tint,0.),true)
  h.art.portrait(h,center,19,b.role,Loadouts.lineage(sim,b),tint,down)
  h.atlas.champion(Vector2(x+41,y+38),tint,b.role,1.18)
  var p=Vector2(x+78,y+14)
  if b.has("carrier"):
   Rescue.emblem(h,p,8,Rescue.LIGHT)
   status="Being carried"
  elif down: h.glyph("clock",p.x,p.y,tint,.67)
  elif b.recall>0 or sim.Bots.rally_order(sim,b):
   h.glyph("home" if b.recall>0 else "flag",p.x,p.y,h.GOLD,.72)
   status="Recalling" if b.recall>0 else "Rallying"
  elif delta.length_squared()>1.:
   var dir=bearing(delta,h.game.world.cam.global_basis)
   var side=dir.orthogonal()*6
   h.draw_colored_polygon(PackedVector2Array([p+dir*8,p-dir*6+side,p-dir*3,p-dir*6-side]),tint)
  else: h.diamond(p.x,p.y,4,tint)
  h.label(x+78,y+41,distance,15,tint if down else h.IVORY,h.bold,true)
  h.bar(x+7,y+49,96,4,fraction,tint)
  h.explain(Rect2(x,y,110,56),h.role_names[b.role]+"   ·   "+status+"   ·   "+distance,"%d / %d HP"%[ceili(b.hp),b.cap])
  x+=114
