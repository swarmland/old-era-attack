extends RefCounted
const P=preload("res://progression.gd")
const Cmd=preload("res://commands.gd")
const Loadouts=preload("res://loadouts.gd")

static func bounds(h):
 return Rect2((h.size-Vector2(1000,548))*.5,Vector2(1000,548))

static func tile(i):
 if i<4: return Rect2(24,101+i*84,442,76)
 if i<6: return Rect2(24+(i-4)*225,449,217,58)
 if i<15: return Rect2(506+(i-6)%3*159,101+(i-6)/3*99,152,92)
 return Rect2(506+(i-15)*119,449,112,58)

static func enabled(a,i):
 if i<4: return P.can_train(a,i)
 if i<6: return P.can_train_stat(a)
 if i<9: return a.items.size()<4 and a.gold>=Cmd.ITEM_COST
 if i<15: return a.items.size()<4 and a.gold>=P.COST[i-9] and not P.GEAR[i-9] in a.items
 return i-15<a.items.size() and not a.get("forged",0) & (1<<(i-15)) and a.gold>=P.UPGRADE

static func click(h,p):
 var area=bounds(h)
 var local=p-area.position
 if not area.has_point(p) or Rect2(929,0,71,64).has_point(local):
  h.game.build_open=false
  return
 var a=h.game.sim.u[h.game.me]
 for i in 19:
  if tile(i).has_point(local) and enabled(a,i):
   var action=Cmd.TRAIN_SKILL+i
   if i>=15: action=Cmd.FORGE+i-15
   elif i>=9: action=Cmd.RELIC+i-9
   elif i>=6: action=Cmd.POWER+i-6
   elif i>=4: action=Cmd.STRENGTH+i-4
   h.game.issue(action)
   return

static func draw(h,a):
 h.can_hover=true
 h.tip_title=""
 var area=bounds(h)
 var x=area.position.x
 var y=area.position.y
 h.box(0,0,h.size.x,h.size.y,Color("040c16b8"))
 h.frame(x,y,1000,548)
 h.box(x+485,y+24,1,500,h.LINE)
 h.label(x+24,y+44,"Skills   ·   Level %d"%a.level,28,h.IVORY,h.title)
 h.label(x+348,y+44,"%d point%s"%[a.points,"" if a.points==1 else "s"],18,h.GOLD,h.bold)
 h.label(x+506,y+44,"Armory",28,h.IVORY,h.title)
 h.atlas.resource(Vector2(x+793,y+37),0,1.)
 h.label(x+812,y+44,str(a.gold),18,h.GOLD,h.bold)
 h.label(x+961,y+44,"×",26,h.FAINT,h.bold,true)
 h.label(x+24,y+80,"Learn Q, E or F to begin" if a.ranks.max()==0 else "Learn a skill, upgrade a rank or boost a stat",16,h.FAINT)
 h.label(x+506,y+80,"%d / 4 equipped    ·    Only the first row can stack."%a.items.size(),16,h.FAINT)
 for i in 19:
  var rect=tile(i)
  rect.position+=area.position
  var left=rect.position.x
  var top=rect.position.y
  var mid=rect.get_center().x
  var ready=enabled(a,i)
  var hover=rect.has_point(h.pointer)
  var ink=h.GOLD if ready else h.FAINT
  h.gradient(rect,h.PANEL.lightened(.075) if hover else h.PANEL,h.BASE)
  if ready: h.draw_rect(rect,Color(h.GOLD,.1 if hover else .04))
  h.draw_rect(rect,ink if hover or ready else h.LINE,false,1.5)
  if i<4:
   var rank=P.rank(a,i)
   var gate=P.gate(a,i)
   h.art.icon(h,Rect2(left+10,top+10,56,56),h.art.skill_id(a.role,a.lineage,i))
   var skill=Loadouts.skill(a.role,a.lineage,i)
   h.keycap(left+76,top+11,h.KEYS[i])
   h.label(left+108,top+28,skill,h.fit(skill,h.title,19,186),h.IVORY,h.title)
   h.explain(rect,skill,Loadouts.description(a.role,a.lineage,i))
   var cd=h.W.cooldown(a,i) if a.role==0 else P.cooldown(a,i,Loadouts.cooldown(a.role,a.lineage,i))
   h.label(left+78,top+57,"%.1fs cooldown   ·   −%d%% per rank"%[cd,12 if i==3 else 8],14,h.FAINT)
   for j in P.GATES[i].size():
    h.box(left+297+j*31,top+48,27,6,h.TEAMS[0] if j<rank else h.LINE)
   var status="MAX" if not gate else (("+ Rank" if rank else "Learn") if ready else ("Lv %d"%gate if a.level<gate else "1 point"))
   if ready: h.box(left+315,top+9,80,26,h.GOLD)
   h.label(left+355,top+28,status,16,h.INK if ready else ink,h.bold,true)
  elif i<6:
   var stat="+%d%% power"%Cmd.strength_percent(a.role) if i==4 else "+%d health"%Cmd.FORTITUDE_HP
   h.keycap(left+14,top+18,str(i))
   h.label(mid+16,top+35,stat,17,ink,h.bold,true)
  elif i<15:
   var n=i-9
   var cost=Cmd.ITEM_COST if n<0 else P.COST[n]
   var item=Cmd.ITEMS[i-6] if n<0 else P.GEAR[n]
   var detail=h.offer_effect(i-6,a.items) if n<0 else P.BONUS[n]
   if n<0: h.draw_texture_rect(h.art.relics[i-6],Rect2(mid-16,top+6,32,32),false)
   else: h.glyph(P.GLYPHS[n],mid,top+22,h.TEAMS[0],1.15)
   var owned=n>=0 and item in a.items
   var price="✓" if owned else str(cost)
   h.label(mid,top+57,item+"   "+price,16,h.TEAMS[0] if owned else ink,h.bold,true)
   h.label(mid,top+79,detail,h.fit(detail,h.body,15,142),h.IVORY,h.body,true)
   var reason="%d gold"%cost
   if owned: reason="Already equipped"
   elif a.items.size()==Cmd.ITEM_LIMIT: reason="All slots full"
   elif not ready: reason="Need %d more gold"%(cost-a.gold)
   h.explain(rect,item+"   ·   "+reason,detail)
  else:
   var slot=i-15
   var forged=a.get("forged",0) & (1<<slot)
   var equipped=slot<a.items.size()
   h.label(mid,top+24,a.items[slot] if equipped else "—",14,h.IVORY,h.bold,true)
   if equipped: h.label(mid,top+44,"Forged" if forged else "↑ %d"%P.UPGRADE,14,h.TEAMS[0] if forged else ink,h.bold,true)
 h.label(x+506,y+425,"Forge each slot once    ·    +8% power and +180 health",15,h.GOLD,h.bold)
 h.label(x+24,y+531,"Ctrl + Q / E / F / R    Train directly",14,h.FAINT)
 h.label(x+900,y+531,"K    Close",15,h.GOLD,h.bold)
 h.draw_tip()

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
