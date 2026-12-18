extends RefCounted
const P=preload("res://sim/progression.gd")
const Cmd=preload("res://sim/commands.gd")
const Loadouts=preload("res://sim/loadouts.gd")
const Tonics=preload("res://sim/tonics.gd")

# Book artwork includes the binding and cover beyond the interactive pages.
const COVER=Rect2(-58,-36,1086,616)
const CLOSE=Rect2(937,27,32,32)

static func bounds(h):
 return Rect2((h.size-Vector2(1000,548))*.5,Vector2(1000,548))

static func tile(i):
 if i<4: return Rect2(24,101+i*84,442,76)
 if i<6: return Rect2(24+(i-4)*225,449,217,58)
 if i<15: return Rect2(506+(i-6)%3*159,101+(i-6)/3*99,152,92)
 return Rect2(506+(i-15)*119,449,112,58)

static func tonic_card(i):
 return Rect2(506+i*159,113,152,199)

static func enabled(a,i,clock=0.):
 if i<4: return P.can_train(a,i)
 if i<6: return P.can_train_stat(a)
 if i<9 and Tonics.unlocked(a): return a.hp>0 and a.gold>=Tonics.PRICE and clock>=a.tonic_ready
 if i<9: return a.items.size()<Cmd.ITEM_LIMIT and a.gold>=Cmd.ITEM_COST
 if i<15: return a.items.size()<Cmd.ITEM_LIMIT and a.gold>=P.COST[i-9] and not P.GEAR[i-9] in a.items
 return i-15<a.items.size() and not a.get("forged",0) & (1<<(i-15)) and a.gold>=P.UPGRADE

static func activate(h,i):
 var a=h.game.sim.u[h.game.me]
 if not enabled(a,i,h.game.sim.clock): return
 if i>=15: h.game.issue(Cmd.FORGE+i-15)
 elif i>=9: h.game.issue(Cmd.RELIC+i-9)
 elif i>=6: h.game.issue((Cmd.EMBER_TONIC if Tonics.unlocked(a) else Cmd.POWER)+i-6)
 elif i>=4: h.game.issue(Cmd.STRENGTH+i-4)
 else: h.game.issue(Cmd.TRAIN_SKILL+i)

static func key(h,event):
 if event.ctrl_pressed:
  var slot=[KEY_Q,KEY_E,KEY_F,KEY_R].find(event.keycode)
  if slot>=0: activate(h,slot)
 elif event.keycode>=KEY_1 and event.keycode<=KEY_5:
  activate(h,[6,7,8,4,5][event.keycode-KEY_1])

static func click(h,p):
 var area=bounds(h)
 var local=p-area.position
 if not COVER.has_point(local) or CLOSE.has_point(local):
  h.game.set_build(false)
  return
 var a=h.game.sim.u[h.game.me]
 for i in 19:
  if Tonics.unlocked(a) and i>=6 and i<15:
   if i<9 and tonic_card(i-6).has_point(local): return activate(h,i)
  elif tile(i).has_point(local): return activate(h,i)

const INK=Color("28150c")
const BROWN=Color("593319")
const RED=Color("7c1b10")
const GREEN=Color("15503b")
const RULE=Color("905421")

static func rule(h,x,y,w):
 h.box(x,y,w,1,Color(RULE,.75))
 h.diamond(x+w*.5,y,4,RED)
 h.diamond(x+w*.5,y,2,Color("ffda88"))

static func draw(h,a):
 h.can_hover=true
 h.tip_title=""
 var origin=bounds(h).position
 var x=origin.x
 var y=origin.y
 h.box(0,0,h.size.x,h.size.y,Color("130904ac"))
 var cover=Rect2(origin+COVER.position,COVER.size)
 h.draw_rect(Rect2(cover.position+Vector2(0,6),cover.size).grow(5),Color("090303a0"))
 h.finish.deck(h,cover.grow(6))
 h.draw_texture_rect(h.finish.book,cover,false)
 h.art.portrait(h,Vector2(x+51,y+49),25,a.role,a.lineage,h.BRASS)
 h.label(x+90,y+49,"Skills",29,RED,h.display)
 h.label(x+205,y+47,"LEVEL  %d"%a.level,16,BROWN,h.bold)
 var lesson="Learn Q, E or F to begin" if a.ranks.max()==0 else "Improve a skill or a stat"
 if not a.points: lesson="All points spent" if a.level>=P.MAX_LEVEL else "%d XP to your next point"%(100-a.xp)
 h.label(x+90,y+74,lesson,16,INK)
 var points="%d point%s"%[a.points,"" if a.points==1 else "s"]
 h.label(x+407,y+52,points,21,RED,h.title,true)
 rule(h,x+357,y+62,100)
 h.art.badge(h,Vector2(x+531,y+49),h.art.ANVIL,48,h.BRASS)
 h.label(x+570,y+49,"Armory",29,RED,h.display)
 var full=Tonics.unlocked(a)
 var stock="4 / 4 equipped    ·    Tonics unlocked" if full else "%d / 4 equipped    ·    First row stacks"%a.items.size()
 h.label(x+570,y+74,stock,16,INK)
 h.art.painting(h,Rect2(x+820,y+30,26,26),h.art.COIN)
 h.label(x+853,y+50,str(a.gold),h.fit(str(a.gold),h.bold,21,77),INK,h.bold)
 var close=Rect2(origin+CLOSE.position,CLOSE.size)
 h.draw_circle(close.get_center(),17,h.BRASS,true,-1,true)
 h.draw_circle(close.get_center(),15,RED.lightened(.1) if h.hovered(close) else RED,true,-1,true)
 h.label(x+953,y+49,"×",24,h.IVORY,h.bold,true)
 rule(h,x+24,y+92,437)
 rule(h,x+506,y+92,470)
 if full: tonic_page(h,a,origin)
 for i in 19:
  if full and i>=6 and i<15: continue
  var r=tile(i)
  r.position+=origin
  var ready=enabled(a,i,h.game.sim.clock)
  if i<4: skill_row(h,a,i,r,ready)
  elif i<6: stat_row(h,a,i,r,ready)
  elif i<15: offer(h,a,i-6,r,ready)
  else: socket(h,a,i-15,r,ready)
 h.label(x+506,y+427,"Forge",17,RED,h.display)
 h.label(x+585,y+427,"+8% power and +180 health once per slot",15,INK)
 h.label(x+56,y+531,"Ctrl + Q / E / F / R    Train directly",14,BROWN)
 h.label(x+555,y+531,"1–3    "+("Drink tonic" if full else "Buy from top row"),14,BROWN)
 h.label(x+868,y+531,"K    Close",14,RED,h.bold)
 h.draw_tip()

static func vial(h,p,i,bright):
 var color=[Color("d93515"),Color("269951"),Color("1c72c3")][i]
 if not bright: color=color.darkened(.36)
 var shadow=p+Vector2(0,3)
 h.draw_circle(shadow,30,Color(INK,.22),true,-1,true)
 h.draw_circle(p,29,BROWN,true,-1,true)
 h.draw_circle(p,27,h.GOLD,true,-1,true)
 h.draw_circle(p,25,color.darkened(.58),true,-1,true)
 h.draw_circle(p+Vector2(0,2),22,color,true,-1,true)
 h.draw_arc(p,23,PI+.18,PI*1.42,20,Color(h.IVORY,.82),2.,true)
 h.draw_arc(p,22,.35,1.83,20,Color(h.INK,.39),3.,true)
 h.box(p.x-9,p.y-41,18,15,BROWN)
 h.box(p.x-6,p.y-39,12,11,Color("cf8552"))
 h.box(p.x-13,p.y-35,26,9,INK)
 h.gradient(Rect2(p.x-12,p.y-34,24,7),h.GOLD,h.BRASS)
 h.glyph(["power","heart","march"][i],p.x,p.y,h.IVORY,1.18)

static func tonic_page(h,a,origin):
 var now=h.game.sim.clock
 var active=Tonics.active(a,now)
 var wait=maxi(0,ceili(a.tonic_ready-now))
 var ready=enabled(a,6,now)
 var effects=["damage to units","damage taken","movement speed"]
 for i in 3:
  var r=tonic_card(i)
  r.position+=origin
  var x=r.get_center().x
  var y=r.position.y
  var ink=GREEN if active==i else (RED if ready else BROWN)
  h.draw_rect(r,Color(ink,.16 if h.hovered(r) or active==i else .05))
  h.draw_rect(r,ink,false,1.)
  if active==i: h.draw_rect(r.grow(-3),GREEN,false)
  h.keycap(r.position.x+9,y+9,str(i+1))
  vial(h,Vector2(x,y+60),i,ready or active==i)
  h.label(x,y+112,Tonics.NAMES[i],22,ink,h.title,true)
  h.label(x,y+135,Tonics.BONUS[i],19,INK,h.bold,true)
  h.label(x,y+155,effects[i],15,BROWN,h.bold,true)
  if active==i: h.label(x,y+183,"%ds active"%ceili(a.tonic_until-now),16,GREEN,h.bold,true)
  else:
   h.art.painting(h,Rect2(x-26,y+169,18,18),h.art.COIN)
   h.label(x-3,y+184,str(Tonics.PRICE),17,ink,h.bold)
  var tip=Tonics.DESCRIPTION[i]+"   "+Tonics.BONUS[i]+" for %ds."%int(Tonics.DURATION)
  if wait: tip+=" Ready in %ds."%wait
  elif a.gold<Tonics.PRICE: tip+=" Need %d more gold."%(Tonics.PRICE-a.gold)
  h.explain(r,Tonics.NAMES[i]+" tonic",tip)
 var center=origin.x+741
 var line="Drink one tonic for %ds"%int(Tonics.DURATION)
 if wait: line="Next tonic in %ds"%wait
 elif a.hp<=0: line="Available after revival"
 elif not ready: line="Need %d more gold"%(Tonics.PRICE-a.gold)
 h.label(center,origin.y+342,line,19,RED,h.title,true)
 h.label(center,origin.y+365,"All tonics share a %ds cooldown."%int(Tonics.COOLDOWN),16,BROWN,h.body,true)
 var track=Rect2(origin.x+513,origin.y+380,455,5)
 h.draw_rect(track,Color(RULE,.3))
 track.size.x*=clampf(1.-(a.tonic_ready-now)/Tonics.COOLDOWN,0.,1.)
 h.draw_rect(track,GREEN if ready else RULE)

const EFFECTS=[
 ["Force melee","Stun nearby foes","Block frontal hits","Spinning attack"],
 ["Haste","Draw a slash","Blink","Shadow echo"],
 ["Drain and heal","Area damage","Reflect damage","Raise a peak"],
 ["Healing rain","Root field","Restore HP and MP","Awaken trees"],
 ["Heal and shield","Damage and slow","Summon golem","Raise walls"],
 ["Heal and hasten","Chain lightning","Awaken a tree","Lightning trap"]]

static func cooldown(h,a,i):
 if a.role==h.Roster.WARRIOR: return h.W.cooldown(a,i)
 return P.cooldown(a,i,Loadouts.cooldown(a.role,a.lineage,i))

static func skill_status(a,i):
 var gate=P.gate(a,i)
 if not gate: return "Max rank"
 if gate>a.level: return "Level %d"%gate
 if not a.points: return "Rank %d"%P.rank(a,i) if P.rank(a,i) else "Unlearned"
 return "Rank up" if P.rank(a,i) else "Learn"

static func rank_tip(h,a,i):
 var rank=P.rank(a,i)
 var gate=P.gate(a,i)
 var detail=Loadouts.description(a.role,a.lineage,i)
 if a.role==h.Roster.WIZARD: detail=h.art.wizard_tip(h,i,false,detail)
 if not gate: return detail+"\nMaximum rank reached."
 var condition="1 point" if gate<=a.level else "Level %d"%gate
 if rank:
  # Use the live computation, including gear and Battle Cry's own rank curve.
  var next={role=a.role,lineage=a.lineage,ranks=a.ranks.duplicate(),items=a.items}
  next.ranks[i]+=1
  detail+="\nRank %d   ·   %s   ·   %.1fs → %.1fs cooldown"%[rank+1,condition,cooldown(h,a,i),cooldown(h,next,i)]
  if a.role==h.Roster.WARRIOR and h.W.front(a) and i==0:
   detail+="\nNext taunt   ·   %d m for %.1fs"%[h.W.CRY_RANGE[rank],h.W.CRY_TIME[rank]]
 else: detail+="\nLearn   ·   "+condition
 return detail

static func skill_row(h,a,i,r,ready):
 var x=r.position.x
 var y=r.position.y
 var hover=h.hovered(r)
 var rank=P.rank(a,i)
 var gate=P.gate(a,i)
 var locked=gate>a.level
 var skill=Loadouts.skill(a.role,a.lineage,i)
 if hover: h.draw_rect(r,Color(RED,.11))
 h.box(x+6,r.end.y+3,r.size.x-12,1,Color(RULE,.55))
 var icon=Rect2(x+8,y+8,60,60)
 h.art.icon(h,icon,h.art.skill_id(a.role,a.lineage,i),Color("8994a8") if not rank and not ready else Color.WHITE)
 h.draw_rect(icon.grow(1),BROWN,false,2.)
 h.draw_rect(icon,h.BRASS,false,1.)
 h.keycap(x+78,y+12,h.KEYS[i])
 h.label(x+112,y+30,skill,h.fit(skill,h.title,23,199),BROWN if locked else INK,h.title)
 var cd=cooldown(h,a,i)
 h.glyph("clock",x+89,y+54,BROWN,.66)
 var kit=(0 if h.W.front(a) else 1) if a.role==h.Roster.WARRIOR else 2+a.lineage
 h.label(x+105,y+59,"%.1fs    ·    %s"%[cd,EFFECTS[kit][i]],16,BROWN)
 var status=skill_status(a,i)
 if ready: h.finish.face(h,Rect2(x+323,y+11,104,30),hover,true,h.BRASS)
 if locked: h.glyph("lock",x+334,y+26,BROWN,.72)
 var ink=h.IVORY if ready else (BROWN if gate else GREEN)
 h.label(x+375+(9 if locked else 0),y+32,status,16,ink,h.display if ready else h.bold,true)
 var count=P.GATES[i].size()
 for j in count:
  var mid=x+375+(j-(count-1)*.5)*21
  h.diamond(mid,y+57,6,(RED if gate else GREEN) if j<rank else RULE)
  if j>=rank: h.diamond(mid,y+57,4,Color("ffe7aa"))
 if hover: h.explain(r,"%s   ·   %d / %d"%[skill,rank,count],rank_tip(h,a,i))

static func stat_row(h,a,i,r,ready):
 var x=r.position.x
 var y=r.position.y
 var stat="+%d%% power"%Cmd.strength_percent(a.role) if i==4 else "+%d health"%Cmd.FORTITUDE_HP
 h.draw_rect(r,Color(RED,.15 if h.hovered(r) else .06))
 h.draw_rect(r,Color(RULE,.6),false)
 h.keycap(x+12,y+18,str(i))
 h.art.item_icon(h,Rect2(x+47,y+11,36,36),i-4,Color.WHITE if ready else Color("b7a999"))
 h.label(x+93,y+35,stat,17,RED if ready else BROWN,h.bold)
 var hint="Costs one skill point." if ready else "No skill points available."
 h.explain(r,stat,"Learn a skill first." if a.ranks.max()==0 else hint)

static func offer(h,a,i,r,ready):
 var x=r.position.x
 var y=r.position.y
 var cost=Cmd.ITEM_COST if i<3 else P.COST[i-3]
 var item=Cmd.ITEMS[i] if i<3 else P.GEAR[i-3]
 var detail=h.offer_effect(i,a.items) if i<3 else P.BONUS[i-3]
 var owned=i>=3 and item in a.items
 var ink=GREEN if owned else (RED if ready else BROWN)
 if ready: h.draw_rect(r,Color(RED,.06))
 if h.hovered(r) or owned:
  h.draw_rect(r,Color(GREEN if owned else RED,.12))
  h.draw_rect(r,Color(ink,.77),false)
 if i%3: h.box(x-4,y+8,1,76,Color(RULE,.45))
 if i<6: h.box(x+5,y+95,142,1,Color(RULE,.5))
 var icon=Rect2(x+8,y+9,46,46)
 h.art.item_icon(h,icon,i,Color.WHITE if ready or owned else Color("c4b69b"))
 h.draw_rect(icon.grow(1),BROWN,false,2.)
 h.draw_rect(icon,h.BRASS,false,1.)
 h.label(x+62,y+27,item,h.fit(item,h.title,20,86),INK,h.title)
 if owned: h.label(x+62,y+49,"Equipped",14,ink,h.bold)
 else:
  h.art.painting(h,Rect2(x+62,y+35,16,16),h.art.COIN)
  h.label(x+83,y+49,str(cost),16,ink,h.bold)
 h.label(x+76,y+81,detail,h.fit(detail,h.body,16,141),INK if ready else BROWN,h.body,true)
 var reason="%d gold"%cost
 if owned: reason="Already equipped"
 elif a.items.size()==Cmd.ITEM_LIMIT: reason="All slots full"
 elif not ready: reason="Need %d more gold"%(cost-a.gold)
 if i<3 and ready: detail+="   ·   Press %d or click to buy."%(i+1)
 h.explain(r,item+"   ·   "+reason,detail)

static func socket(h,a,slot,r,ready):
 var x=r.position.x
 var y=r.position.y
 if slot>=a.items.size():
  h.draw_rect(r,Color(RULE,.12))
  h.draw_rect(r,RULE,false)
  var mid=r.get_center()
  h.diamond(mid.x,mid.y,14,RULE)
  h.diamond(mid.x,mid.y,12,Color("f9d99c"))
  h.label(mid.x,mid.y+5,["I","II","III","IV"][slot],14,BROWN,h.title,true)
  h.explain(r,"Empty slot","Buy an item above to equip it.")
  return
 var forged=a.get("forged",0) & (1<<slot)
 var item=a.items[slot]
 var index=Cmd.ITEMS.find(item) if item in Cmd.ITEMS else 3+P.GEAR.find(item)
 h.finish.face(h,r,h.hovered(r),forged!=0,h.BRASS)
 h.art.item_icon(h,Rect2(x+6,y+14,30,30),index)
 h.label(x+41,y+23,item,h.fit(item,h.bold,14,68),h.IVORY,h.bold)
 h.label(x+41,y+43,"Forged" if forged else "↑ %d"%P.UPGRADE,14,h.GOLD if forged or ready else h.FAINT,h.bold)
 var hint="Forge once for %d gold."%P.UPGRADE if ready else "Need %d more gold to forge."%(P.UPGRADE-a.gold)
 h.explain(r,item,"Already forged." if forged else hint)

static func feedback(h,a):
 var g=h.game
 var mid=h.size.x*.5
 var r=a.get("receipt",{})
 if r and g.sim.clock-r.at<1.9:
  var title="ASSIST" if r.assist else ("HERO SLAIN" if r.hero else "KILL")
  if r.count>1: title+="  ×%d"%r.count
  var y=132+10*exp(-10*(g.sim.clock-r.at))
  h.frame(mid-174,y,348,38)
  var xp="   +%d XP"%r.xp if r.xp else ""
  var currency="city gold" if a.role==h.Roster.KING else "gold"
  h.label(mid,y+26,title+"     +%d %s"%[r.gold,currency]+xp,17,h.GOLD,h.bold,true)
 if g.elapsed-g.level_flash<2.5:
  h.frame(mid-162,180,324,36)
  h.label(mid,205,"LEVEL %d    ·    K   Spend points"%a.level,17,h.TEAMS[0],h.bold,true)
 if h.Roster.click_hero(a.role) and not g.following and not h.atlas.expanded and not a.get("spell",{}):
  h.frame(mid-110,h.size.y-184,220,32)
  h.label(mid,h.size.y-162,"Space    Return to hero",15,h.IVORY,h.bold,true)

static func shortcut(h,a):
 if a.points>0:
  h.frame(18,270,259,72)
  h.label(147,293,"+%d    K   Skills"%a.points,17,h.GOLD,h.bold,true)
  if not P.can_train_stat(a):
   h.label(147,323,"Click + to learn a skill",16,h.IVORY,h.bold,true)
   return
  for i in 2:
   var x=29+119*i
   h.keycap(x,307,str(4+i))
   h.glyph(h.OFFERS[i],x+46,318,h.OFFER_COLORS[i],.9)
   h.label(x+69,324,["+%d%%"%Cmd.strength_percent(a.role),"+%d"%Cmd.FORTITUDE_HP][i],16,h.IVORY,h.bold)
   var effect=["Increase attack power by %d%%."%Cmd.strength_percent(a.role),"Increase maximum health by %d."%Cmd.FORTITUDE_HP][i]
   h.explain(Rect2(x,302,117,35),"Spend a talent point   ·   "+str(4+i),effect)
