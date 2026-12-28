extends RefCounted

# The field layout shares its hit tests with the commands in the full HUD.
const SHOP=Rect2(16,16,98,30)
const LAYOUT=Rect2(118,16,32,30)
const MENU=Rect2(152,16,32,30)
const VILLAGE=Rect2(16,50,180,30)
const Command=preload("res://.tmp/keep/rts_hud.gd")
const INK=Color("20110aed")
const LIFE=Color("59e1ae")
const MANA=Color("7ac7ff")
const ORDER_ICONS={"Gather":"pick","Auto":"cycle","March":"march","Hold":"hold","Guard":"guard","Home":"home","Settle":"settle","Clear":"clear","Worker":"villager"}

static func plate(h,r):
 h.finish.frame(h,r)

static func fleet_at(h,p,fort):
 return (not h.focused() or fort.age>=2) and h.FleetHUD.bounds(fort,h.focused()).has_point(p)

static func panel_at(h,p,fort):
 return h.tools.tray(h).has_point(p) or Command.panel_at(h,p) or VILLAGE.has_point(p) or h.action_bounds().has_point(p) or fleet_at(h,p,fort) or h.objective_rect.has_point(p)

static func click(h,p,role):
 if role==h.Roster.KING: return false
 if SHOP.has_point(p): h.game.set_build(true)
 elif LAYOUT.has_point(p): h.compact=false
 elif MENU.has_point(p): h.game.set_options(true)
 else: return false
 return true

static func header(h,sim,a):
 var mid=h.size.x*.5
 var score=Rect2(mid-104,14,208,30)
 h.objective_rect=score
 h.finish.deck(h,score)
 var integrity=[h.palace_health(sim,0),h.palace_health(sim,1)]
 for i in 2:
  var color=h.TEAMS[i]
  var badge=Vector2(mid+(-87 if i==0 else 87),29)
  if sim.king_alive(i): h.atlas.castle(badge,color,.68)
  else: h.glyph("clear",badge.x,badge.y,color,.72)
  if a.t==i: h.diamond(badge.x,score.end.y,3,h.GOLD)
  h.bar(mid+(-73 if i==0 else 36),27,37,5,integrity[i],color)
 h.finish.surface(h,Rect2(mid-32,15,64,28),h.finish.DAMASK)
 h.label(mid,35,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],17,h.IVORY,h.bold,true)
 h.explain(score,"Palaces   ·   M","Tide %d%%   ·   Ember %d%%   ·   Open objectives and tactical map."%[100*integrity[0],100*integrity[1]])
 if a.role==h.Roster.KING: return kingdom(h,sim,a)
 plate(h,SHOP)
 h.art.painting(h,Rect2(22,20,20,20),h.art.COIN)
 h.label(45,36,str(a.gold),h.fit(str(a.gold),h.bold,16,39),h.GOLD,h.bold)
 var points=a.get("points",0)
 h.keycap(86,20,"K")
 if points:
  h.log_rect(SHOP,h.GOLD,false)
  h.log_circle(Vector2(111,17),10,h.GOLD,true,-1,true)
  h.label(111,22,str(points),14,h.INK,h.bold,true)
 var tip="Spend gold on equipment."
 if points:
  tip="%d points available. Choose a skill or stat."%points if h.Build.P.can_train_stat(a) else "Choose Q, E or F to start."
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
 else: hero(h,sim,a)
 if a.role==h.Roster.WIZARD and a.spell: h.art.cast_bar(h,a,sim.clock)
 elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  var p=h.size*Vector2(.5,1.)
  h.box(p.x-195,p.y-126,390,36,h.INK)
  h.label(p.x,p.y-102,sim.notices[a.id][0],16,h.GOLD,h.bold,true)

static func health(h,a,x,y,w):
 var color=LIFE if a.hp>a.cap*.25 else h.TEAMS[1]
 h.glyph("heart",x+8,y+10,color,.66)
 h.label(x+22,y+16,"%d"%ceili(a.hp),19,h.IVORY,h.bold)
 h.bar(x,y+22,w,5,a.hp/a.cap,color)

static func hero(h,sim,a):
 var r=h.action_bounds()
 var race=h.Loadouts.lineage(sim,a)
 var c=r.position+Vector2(29,28)
 var x=c.x+33
 var y=r.position.y
 h.finish.deck(h,r)
 h.finish.surface(h,Rect2(r.position+Vector2(4,4),Vector2(186,48)),h.finish.DAMASK,.75)
 h.box(r.position.x+194,y+5,1,46,h.BRASS)
 h.art.portrait(h,c,21,a.role,race,h.BRASS,a.hp<=0)
 var xp=1. if a.level==sim.MAX_LEVEL else a.xp/100.
 if xp>0: h.log_arc(c,24,-PI*.5,TAU*xp-PI*.5,48,h.GOLD,2,true)
 h.log_circle(c+Vector2(15,15),12,h.BRASS,true,-1,true)
 h.log_circle(c+Vector2(15,15),10,h.BASE,true,-1,true)
 h.label(c.x+15,c.y+20,str(a.level),15,h.GOLD,h.bold,true)
 health(h,a,x,y+5,120)
 h.glyph("home",x+89,y+15,h.FAINT,.62)
 h.label(x+109,y+20,"B" if a.return_cd<=0 else str(ceili(a.return_cd)),12,h.GOLD,h.bold,true)
 var detail="Shift   Alternate spells"
 if a.role==h.Roster.WIZARD:
  for i in 5: h.bar(x+i*17,y+42,14,5,(a.mana-i*h.Z.COST)/float(h.Z.COST),MANA)
  h.label(x+105,y+49,str(floori(a.mana)),13,MANA,h.bold,true)
 else:
  detail=h.W.AURA_TEXT[race]
  h.glyph("guard" if h.W.front(a) else "march",x+8,y+44,h.GOLD,.65)
  if h.W.front(a):
   var rank=h.W.rank(a)
   for i in 4: h.box(x+22+i*10,y+42,7,5,h.GOLD if i<=rank else h.LINE)
   h.label(x+66,y+49,"%d%% +8"%roundi(h.W.PROTECTION[rank]*100),12,h.GOLD,h.bold)
  else: h.label(x+22,y+49,"+8%   ·   8 m",13,h.GOLD,h.bold)
 h.explain(Rect2(r.position,Vector2(193,56)),"%s   ·   %d / %d HP"%[h.Loadouts.TITLES[a.role][race],ceili(a.hp),a.cap],detail+"\nB   Recall     V   Backup     K   Upgrades")
 h.draw_skills(sim,a,a.role,race)

static func shooter(h,a):
 var y=h.size.y-56
 var x=h.size.x-185
 var i=a.weapon
 var bomb=i in h.ShooterHUD.A.BOMBS
 h.finish.deck(h,Rect2(16,y,169,40))
 health(h,a,27,y+6,104)
 if a.barrier>0: h.bar(27,y+35,104,3,a.barrier/h.S.barrier_cap(a),h.GOLD)
 var power=Rect2(144,y+2,36,36)
 h.art.icon(h,power,h.art.skill_id(a.role,a.lineage,3),h.FAINT if a.cd[3]>0 else Color.WHITE)
 h.explain(power,"E   "+h.S.POWERS[a.lineage],h.S.ACTIVE_TEXT[a.lineage])
 h.explain(Rect2(16,y,122,40),"%d / %d HP"%[ceili(a.hp),a.cap],h.S.TRAITS[a.lineage]+"   ·   "+h.S.PASSIVE_TEXT[a.lineage])
 h.box(139,y+21,23,18,h.INK)
 h.label(150,y+35,"%d"%ceili(a.cd[3]) if a.cd[3]>0 else "E",13,h.GOLD,h.bold,true)
 h.finish.deck(h,Rect2(x,y,169,40))
 h.explain(Rect2(x,y,169,40),h.S.NAMES[i],"1–9   Equip     Q   Swap     R   Reload     K   Armory")
 var state=h.S.NAMES[i]
 if a.prone: state="Prone"
 if a.loading>0: state="Reload"
 elif a.ammo[i]==0: state="Empty" if bomb or a.reserve[i]==0 else "R   Load"
 h.label(x+10,y+25,state,h.fit(state,h.bold,15,78),h.FAINT,h.bold)
 var ammo=str(a.ammo[i])
 h.box(x+88,y+7,1,26,h.LINE)
 h.label(x+(128 if bomb else 108),y+27,ammo,h.fit(ammo,h.bold,23,35),h.IVORY if a.ammo[i] else h.TEAMS[1],h.bold,true)
 if not bomb:
  var reserve="/ "+str(a.reserve[i])
  h.label(x+145,y+26,reserve,h.fit(reserve,h.bold,15,37),h.FAINT,h.bold,true)
 h.ShooterHUD.context_hint(h,a,i,bomb,h.size.y-98)
 if a.loading>0 or a.drawing>0:
  var fill=1.-a.loading/h.S.RELOAD_TIME[i] if a.loading>0 else 1.-a.drawing/h.S.DRAW_TIME
  h.bar(x+3,y+35,163,3,fill,h.GOLD)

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
