extends RefCounted

# The field layout shares its hit tests with the commands in the full HUD.
const SHOP=Rect2(16,16,98,30)
const LAYOUT=Rect2(118,16,32,30)
const MENU=Rect2(152,16,32,30)
const VILLAGE=Rect2(16,50,180,30)
const Command=preload("res://hud/rts_hud.gd")
const INK=Color("20110aed")
const LIFE=Color("59e1ae")
const MANA=Color("7ac7ff")
const ORDER_ICONS={"Gather":"pick","Auto":"cycle","March":"march","Hold":"hold","Guard":"guard","Home":"home","Settle":"settle","Clear":"clear","Worker":"villager"}

static func plate(h,r):
 h.finish.frame(h,r)

static func fleet_at(h,p,fort):
 return (not h.focused() or fort.age>=2) and h.FleetHUD.bounds(fort,h.focused()).has_point(p)

static func panel_at(h,p,fort):
 if h.objective_rect.has_point(p) or ally_at(h,p)>=0: return true
 return h.tools.tray(h).has_point(p) or Command.panel_at(h,p) or VILLAGE.has_point(p) or h.action_bounds().has_point(p) or fleet_at(h,p,fort)

static func click(h,p,role):
 if role==h.Roster.KING: return false
 if SHOP.has_point(p): h.game.set_build(true)
 elif role==h.Roster.SHOOTER: return false
 elif LAYOUT.has_point(p): h.compact=false
 elif MENU.has_point(p): h.game.set_options(true)
 else: return false
 return true

static func scoreboard(h,sim,a):
 var mid=h.size.x*.5
 var score=Rect2(mid-180,10,360,36)
 h.objective_rect=score
 var fps=a.role==h.Roster.SHOOTER
 if fps: h.draw_rect(score,Color("0c1017de"))
 else: h.finish.deck(h,score)
 for team in 2:
  var x=mid-180 if team==0 else mid+42
  var tint=h.TEAMS[team]
  var alive=sim.king_alive(team)
  var hp=clampf(h.palace_health(sim,team),0.,1.)
  var rect=Rect2(x,10,138,36)
  h.gradient(rect,Color(tint,.24),Color(tint,.03))
  var badge=Vector2(x+(18 if team==0 else 120),26)
  if alive: h.atlas.castle(badge,tint,.83)
  else: h.glyph("clear",badge.x,badge.y,tint,.76)
  var name=h.Roster.TEAMS[team].to_upper() if alive else "FALLEN"
  h.label(x+(60 if team==0 else 78),32,name,16,tint,h.bold,true)
  var health_x=x+(111 if team==0 else 27)
  h.label(health_x,22,"KEEP",12,h.FAINT,h.bold,true)
  h.label(health_x,36,"%d%%"%ceili(hp*100),15,h.IVORY,h.bold,true)
  h.bar(x+5,39,128,4,hp,tint)
  if team==a.t:
   h.diamond(badge.x,10,5,h.GOLD)
   h.diamond(badge.x,10,2,h.BASE)
  var status="Your palace" if team==a.t else "Enemy palace"
  var hint="King alive" if alive else "King defeated"
  h.explain(rect,status+"   ·   %d%%"%ceili(hp*100),hint+"   ·   M   Tactical map")
 var clock=Rect2(mid-41,10,82,36)
 if not fps: h.finish.surface(h,clock,h.finish.DAMASK)
 for side in [-1,1]: h.box(mid+side*41,11,1,34,h.BRASS)
 h.label(mid,35,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],21,h.IVORY,h.bold,true)
 h.explain(clock,"Match time","M   Open the tactical map and assault checklist.")

static func header(h,sim,a):
 scoreboard(h,sim,a)
 party(h,sim,a)
 if a.role==h.Roster.KING: return kingdom(h,sim,a)
 if a.role==h.Roster.SHOOTER: h.draw_rect(SHOP,Color("0c1017de"))
 else: plate(h,SHOP)
 h.art.painting(h,Rect2(22,20,20,20),h.art.COIN)
 h.label(45,36,str(a.gold),h.fit(str(a.gold),h.bold,16,39),h.GOLD,h.bold)
 var points=a.get("points",0)
 h.keycap(86,20,"K")
 if points:
  h.draw_rect(SHOP,h.GOLD,false)
  h.draw_circle(Vector2(111,17),10,h.GOLD,true,-1,true)
  h.label(111,22,str(points),14,h.INK,h.bold,true)
 var tip="Spend gold on equipment."
 if points:
  tip="Choose Q, E or F to start."
  if h.Build.P.can_train_stat(a): tip="%d point%s available. Choose a skill or stat."%[points,"" if points==1 else "s"]
 h.explain(SHOP,"Shop   ·   K",tip)
 if a.role==h.Roster.SHOOTER: return
 plate(h,LAYOUT)
 plate(h,MENU)
 h.glyph("hud",134,31,h.IVORY,.76)
 for i in 3: h.box(161,25+i*5,14,2,h.IVORY)
 h.explain(LAYOUT,"Full HUD   ·   F7","Show team, shop and objective panels.")
 h.explain(MENU,"Menu   ·   Esc","Tab   Scoreboard     Enter   Chat     F1   Inspect")

static func belt(h,sim,a):
 if a.role==h.Roster.SHOOTER: shooter(h,a)
 elif a.role==h.Roster.WIZARD: wizard(h,sim,a)
 else: warrior(h,sim,a)
 if a.role==h.Roster.WIZARD and a.spell: h.art.cast_bar(h,a,sim.clock)
 elif a.role==h.Roster.WARRIOR and a.hp>0 and warrior_effect(h,a,sim.clock): return
 elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  var p=h.size*Vector2(.5,1.)
  h.box(p.x-195,p.y-154,390,36,h.INK)
  h.label(p.x,p.y-130,sim.notices[a.id][0],16,h.GOLD,h.bold,true)

static func warrior_effect(h,a,clock):
 var shadow=a.get("shadow_until",0.)>clock
 var dance=a.get("dance_until",0.)>clock
 var guard=a.get("guard_until",0.)>clock
 if not shadow and not dance and not guard and a.get("swift_until",0.)<=clock: return false
 var index=3 if shadow or dance else (2 if guard else 0)
 var ends=a.shadow_until if shadow else (a.dance_until if dance else (a.guard_until if guard else a.swift_until))
 var duration=h.W.SHADOW if shadow else (h.W.DANCE if dance else (h.W.GUARD_TIME if guard else 4.))
 var x=h.size.x*.5-151
 var y=h.size.y-158
 var tint=h.Roster.COLORS[a.lineage]
 var seconds=ends-clock
 var label=h.W.SKILLS[a.lineage][index]
 if shadow: label+="    +%d"%a.echo
 h.frame(x,y,302,46)
 h.art.icon(h,Rect2(x+8,y+7,32,32),h.art.skill_id(a.role,a.lineage,index))
 h.label(x+53,y+23,label,17,h.IVORY,h.bold)
 h.label(x+262,y+23,"%.1fs"%seconds,16,tint,h.bold,true)
 h.bar(x+53,y+31,234,5,seconds/duration,tint)
 return true

static func warrior(h,sim,a):
 var r=h.action_bounds()
 var race=h.Loadouts.lineage(sim,a)
 var c=r.position+Vector2(43,43)
 var x=r.position.x+87
 var y=r.position.y+4
 h.finish.deck(h,r)
 h.finish.surface(h,Rect2(r.position+Vector2(5,5),Vector2(226,76)),h.finish.DAMASK,.82)
 h.art.portrait(h,c,32,a.role,race,h.BRASS,a.hp<=0)
 var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.
 h.draw_arc(c,36,0,TAU,64,h.BASE,5,true)
 if xp>0: h.draw_arc(c,36,-PI*.5,TAU*xp-PI*.5,64,h.GOLD,3,true)
 var badge=c+Vector2(24,21)
 h.draw_circle(badge,14,h.BRASS,true,-1,true)
 h.draw_circle(badge,12,h.BASE,true,-1,true)
 h.label(badge.x,badge.y+5,str(a.level),16,h.GOLD,h.bold,true)
 var title=h.Loadouts.TITLES[a.role][race]
 h.label(x,y+24,title,h.fit(title,h.title,18,98),h.IVORY,h.title)
 h.glyph("home",x+110,y+18,h.FAINT,.62)
 h.label(x+131,y+23,"B" if a.return_cd<=0 else str(ceili(a.return_cd)),13,h.GOLD,h.bold,true)
 h.bar(x,y+30,136,17,a.hp/a.cap,LIFE if a.hp>a.cap*.25 else h.TEAMS[1])
 var health="%d / %d"%[ceili(a.hp),a.cap]
 h.box(x+19,y+30,98,17,Color("081613aa"))
 h.label(x+68,y+43,health,h.fit(health,h.bold,15,96),h.IVORY,h.bold,true)
 h.glyph("guard" if h.W.front(a) else "march",x+8,y+60,h.GOLD,.65)
 if h.W.front(a):
  var rank=h.W.rank(a)
  for i in 4: h.box(x+22+i*10,y+58,7,5,h.GOLD if i<=rank else h.LINE)
  h.label(x+69,y+65,"%d%% +8"%roundi(h.W.PROTECTION[rank]*100),14,h.GOLD,h.bold)
 else: h.label(x+22,y+65,"+8%   ·   8 m",14,h.GOLD,h.bold)
 h.explain(Rect2(r.position,Vector2(232,86)),health+" HP",h.W.AURA_TEXT[race]+"\nB   Recall     V   Backup     K   Upgrades")
 h.explain(Rect2(c-Vector2(38,38),Vector2(76,76)),title+"   ·   Level %d"%a.level,xp_hint(a,sim))
 h.draw_skills(sim,a,a.role,race)

static func xp_hint(a,sim):
 if a.level>=sim.MAX_LEVEL: return "Maximum level"
 return "%d / 100 XP   ·   %d to level %d"%[a.xp,100-a.xp,a.level+1]

# A circular segment whose waterline follows the actual resource fraction.
static func globe(h,p,value,maximum,color,caption):
 var ratio=clampf(float(value)/maximum,0.,1.)
 h.draw_circle(p,47,h.INK,true,-1,true)
 h.draw_circle(p,39,Color("100d20"),true,-1,true)
 if ratio>=1.: h.draw_circle(p,39,color,true,-1,true)
 elif ratio>0:
  var angle=acos(1.-2.*ratio)
  var fill=PackedVector2Array()
  for i in 49:
   fill.append(p+Vector2.DOWN.rotated(lerpf(-angle,angle,i/48.))*39.)
  h.draw_colored_polygon(fill,color)
  h.draw_line(fill[0],fill[-1],color.lightened(.45),1.5,true)
 h.draw_arc(p,45,0,TAU,64,h.BRASS,2.,true)
 h.draw_arc(p,42,0,TAU,64,h.LINE,2.,true)
 h.draw_arc(p,44,PI+.25,PI*1.62,32,h.GOLD,2.,true)
 for direction in [Vector2.DOWN,Vector2.UP]:
  var jewel=p+direction*44
  h.diamond(jewel.x,jewel.y,6,h.GOLD)
  h.diamond(jewel.x,jewel.y,4,color)
 h.draw_arc(p,38,0,TAU,64,Color("18062270"),5.,true)
 h.draw_arc(p,32,3.75,4.66,24,Color("ffffff80"),3.,true)
 h.draw_circle(p+Vector2(-18,-20),4,Color("ffffff77"),true,-1,true)
 h.label(p.x,p.y+6,caption,20,h.INK,h.bold,true)
 h.label(p.x,p.y+5,caption,20,h.IVORY,h.bold,true)

static func wizard(h,sim,a):
 var r=h.action_bounds()
 var c=r.get_center()
 var race=h.Loadouts.lineage(sim,a)
 var rail=Rect2(c-Vector2(166,40),Vector2(332,80))
 h.gradient(rail,Color("473361"),Color("100a22"))
 h.draw_rect(rail,h.BRASS,false,1.5)
 for sign_x in [-1,1]:
  var p=c+Vector2(194*sign_x,0)
  var life=sign_x<0
  var value=maxf(a.hp,0.) if life else a.mana
  var cap=a.cap if life else 100.
  var number=str(ceili(value) if life else floori(value))
  globe(h,p,value,cap,Color("aa1833") if life else Color("2154bb"),number)
  var hint=h.Loadouts.TITLES[a.role][race]+"   ·   "+xp_hint(a,sim) if life else "Shift   Alternate spells\nB   Recall to base"
  h.explain(Rect2(p-Vector2(45,45),Vector2(90,90)),number+" / "+str(int(cap))+(" HP" if life else " mana"),hint)
  var badge=p+Vector2(31*sign_x,26)
  h.draw_circle(badge,14,h.BRASS,true,-1,true)
  h.draw_circle(badge,12,h.BASE,true,-1,true)
  var recall="B" if a.return_cd<=0 else str(ceili(a.return_cd))
  h.label(badge.x,badge.y+5,str(a.level) if life else recall,15,h.GOLD,h.bold,true)
 var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.
 h.bar(c.x-140,c.y+40,280,4,xp,h.GOLD)
 h.draw_skills(sim,a,a.role,race)

# Allies have stable slots in role order, including while down or carried.
static func ally_box(h,role,index):
 if role==h.Roster.WIZARD: return Rect2(15,61+49*index,173,44)
 return Rect2(h.size.x-247,15+46*index,41,41)

static func ally_at(h,p):
 if not h.focused() or h.atlas.expanded: return -1
 var g=h.game
 var index=0
 for id in h.Roster.members(h.Roster.team(g.me)):
  if id==g.me: continue
  if ally_box(h,g.player_role,index).has_point(p): return id
  index+=1
 return -1

static func party(h,sim,a):
 if h.atlas.expanded: return
 var index=0
 for id in h.Roster.members(a.t):
  if id==a.id: continue
  var rect=ally_box(h,a.role,index)
  index+=1
  if not sim.u.has(id): continue
  var b=sim.u[id]
  var center=rect.position+Vector2(20,roundf(rect.size.y*.5))
  var race=h.Loadouts.lineage(sim,b)
  var down=b.hp<=0
  var fraction=clampf(float(b.hp)/b.cap,0.,1.)
  var tint=h.TEAMS[1] if fraction<=.3 else LIFE
  var text="%d%%"%ceili(fraction*100)
  var state="%d / %d HP"%[ceili(b.hp),b.cap]
  if down:
   tint=h.RescueHUD.LIGHT if b.has("carrier") else h.GOLD
   text="%ds"%ceili(b.respawn) if b.respawn>0 else "×"
   state="Returning in "+text if b.respawn>0 else "Fallen"
   if b.has("carrier"): state="Being carried   ·   "+text
   fraction=clampf(b.respawn/maxf(1.,b.get("respawn_time",100.)),0.,1.)
  var healer=a.role==h.Roster.WIZARD
  if healer:
   var strip=Rect2(center.x,center.y-20,rect.size.x-20,40)
   h.gradient(strip,Color("140f21fa"),Color("180c24e3"),true)
   var start=center.x+26
   if not down and fraction<=.3: h.gradient(strip,Color(tint,.27),Color(tint,0.),true)
   h.box(strip.end.x-2,strip.position.y+2,2,36,tint)
   h.label(start,center.y-1,h.role_names[b.role],16,h.IVORY,h.bold)
   h.label(strip.end.x-27,center.y-1,text,15,tint,h.bold,true)
   h.bar(start,center.y+6,115,7,fraction,tint)
  if h.hovered(rect): h.draw_circle(center,22,h.GOLD,true,-1,true)
  h.art.portrait(h,center,16,b.role,race,h.LINE,down)
  if fraction>0: h.draw_arc(center,18.5,-PI*.5,TAU*fraction-PI*.5,40,tint,2.8,true)
  if down and not healer:
   h.draw_circle(center,15,Color("100715c9"))
   h.label(center.x,center.y+4,text,h.fit(text,h.bold,14,31),h.IVORY,h.bold,true)
  if b.has("carrier"): h.RescueHUD.emblem(h,center+Vector2(13,12),6,tint)
  elif down and healer: h.glyph("clock",center.x,center.y,h.IVORY,.85)
  elif not down and b.recall>0:
   h.draw_circle(center+Vector2(12,11),9,h.BASE,true,-1,true)
   h.glyph("home",center.x+12,center.y+11,h.GOLD,.63)
  if h.hovered(rect):
   var hint="Click to view   ·   %d m"%roundi(a.p.distance_to(b.p))
   if a.role==h.Roster.SHOOTER and not h.game.eagle: hint="F   Eagle view to inspect allies"
   if down and b.respawn>0:
    if b.get("carrier",-1)==a.id: hint="B   Recall with your ally to the shrine."
    elif b.has("carrier"): hint="Your team is taking this ally back to the shrine."
    elif a.role!=h.Roster.KING: hint+="\nG   Pick up nearby     B   Recall to the shrine"
   h.explain(rect,h.role_names[b.role]+"   ·   "+state,hint)

static func tactical(h,x,y,w,right):
 var notch=13
 var cut=notch if right else 0
 var path=PackedVector2Array([Vector2(x+cut,y),Vector2(x+w-notch+cut,y),Vector2(x+w,y+48),Vector2(x,y+48)])
 h.draw_colored_polygon(path,Color("0c1017de"))
 h.box(x+cut,y,w-notch,2,h.GOLD)
 h.box(x+cut,y,30,3,Color("fff0be"))

static func shooter(h,a):
 var y=h.size.y-66
 var x=h.size.x-275
 var i=a.weapon
 var bomb=i in h.ShooterHUD.A.BOMBS
 tactical(h,16,y,218,false)
 var life=LIFE if a.hp>a.cap*.25 else h.TEAMS[1]
 h.glyph("heart",39,y+18,life,.78)
 h.label(55,y+27,str(ceili(a.hp)),25,h.IVORY,h.bold)
 h.bar(28,y+33,136,8,a.hp/a.cap,life)
 for tick in range(1,10): h.box(28+13.6*tick,y+33,2,8,h.INK)
 if a.barrier>0: h.bar(28,y+43,136,3,a.barrier/h.S.barrier_cap(a),h.GOLD)
 var power=Rect2(176,y+6,36,36)
 h.art.icon(h,power,h.art.skill_id(a.role,a.lineage,3),h.FAINT if a.cd[3]>0 else Color.WHITE)
 h.explain(power,"E   "+h.S.POWERS[a.lineage],h.S.ACTIVE_TEXT[a.lineage])
 h.explain(Rect2(16,y,154,48),"%d / %d HP"%[ceili(a.hp),a.cap],h.S.TRAITS[a.lineage]+"   ·   "+h.S.PASSIVE_TEXT[a.lineage])
 h.box(171,y+25,23,18,h.INK)
 h.label(182,y+39,"%d"%ceili(a.cd[3]) if a.cd[3]>0 else "E",13,h.GOLD,h.bold,true)
 tactical(h,x,y,259,true)
 h.explain(Rect2(x,y,259,48),h.S.NAMES[i],"1–9   Equip     Q   Swap     R   Reload     K   Armory")
 h.keycap(x+21,y+13,str(i+1))
 var state=h.S.NAMES[i]
 var low=not bomb and a.ammo[i]<=h.ShooterHUD.A.CAPACITY[i]*.2
 var delay=h.ShooterHUD.A.cooldown(a,i,h.game.sim.clock) if bomb else 0.
 if a.loading>0: state="Reloading"
 elif a.ammo[i]==0: state="Empty" if bomb or a.reserve[i]==0 else "R   Load"
 elif delay>0.: state="Ready in %.1fs"%delay
 elif low and a.reserve[i]>0: state="R   Reload"
 h.label(x+54,y+30,state,h.fit(state,h.bold,17,96),h.GOLD if low else h.FAINT,h.bold)
 if a.previous!=i and h.ShooterHUD.A.selectable(a,a.previous) and not h.game.eagle:
  var prev=Rect2(x+60,y-30,199,26)
  h.gradient(prev,Color("0c101700"),Color("0c1017df"),true)
  h.label(x+171,y-12,"Q    "+h.S.NAMES[a.previous],14,h.IVORY,h.bold,true)
  h.ShooterHUD.preview(h,a.previous,Rect2(x+227,y-24,30,14))
 x+=35
 var ammo=str(a.ammo[i])
 h.box(x+119,y+9,1,30,h.LINE)
 var ink=h.TEAMS[1] if not a.ammo[i] else (h.GOLD if low else h.IVORY)
 h.label(x+(170 if bomb else 146),y+34,ammo,h.fit(ammo,h.bold,31,45),ink,h.bold,true)
 if not bomb:
  var reserve="/ "+str(a.reserve[i])
  h.label(x+193,y+31,reserve,h.fit(reserve,h.bold,18,46),h.FAINT,h.bold,true)
 h.ShooterHUD.context_hint(h,a,i,bomb,h.size.y-98)
 if a.loading>0 or a.drawing>0:
  var fill=1.-a.loading/h.S.RELOAD_TIME[i] if a.loading>0 else 1.-a.drawing/h.S.DRAW_TIME
  h.bar(x-30,y+44,250,3,fill,h.GOLD)

static func order(h,r,name,tint):
 var p=r.get_center()
 if name=="Farm": h.wheat(p,tint,1.)
 else: h.glyph(ORDER_ICONS[name],p.x,p.y,tint,.9)

static func kingdom(h,sim,a):
 var crown=sim.crowns[a.t]
 var f=crown.fort
 var totals=h.kingdom_totals(a,sim)
 Command.bank(h,a,totals)
 plate(h,VILLAGE)
 var n=totals.population
 var cap=sim.Pop.capacity(sim,a.t)
 var food=crown.town.food
 h.art.painting(h,Rect2(21,54,22,22),h.art.WHEAT)
 h.label(47,70,str(food),16,h.IVORY if food>=sim.Production.FOOD else h.TEAMS[1],h.bold)
 h.glyph("villager",119,65,MANA,.7)
 h.label(133,70,"%d/%d"%[n,cap],15,h.IVORY if n<cap else h.GOLD,h.bold)
 h.explain(h.village_action(0),"Build farm   ·   Y",Command.farm_help(sim,a.t)+"\nEach recruit costs %d food."%sim.Production.FOOD)
 h.explain(h.village_action(1),"Water   ·   L",h.city.growth(sim,a.t,n)+"\n"+sim.Pop.spring_help(sim,a.t))
 var court=h.court()
 h.finish.deck(h,h.tools.dock(h).grow(4))
 plate(h,court)
 h.art.portrait(h,court.get_center(),22,a.role,crown.race,h.BRASS,a.hp<=0)
 var progress=f.study/sim.Fort.RESEARCH
 h.bar(court.position.x,court.end.y-3,court.size.x,3,progress,h.GOLD)
 if a.hp<a.cap: h.bar(court.position.x,court.position.y,court.size.x,3,a.hp/a.cap,h.TEAMS[1])
 h.explain(court,"Locate King   ·   Space","%s   ·   %d%% research   ·   %d HP"%[h.Guide.AGES[f.age],progress*100,a.hp])
 h.tools.draw(h,sim,a,totals)
 if f.age>=2: h.FleetHUD.draw(h,sim,a)
