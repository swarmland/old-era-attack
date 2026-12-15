extends RefCounted
const A=preload("res://arsenal.gd")
const Cmd=preload("res://commands.gd")
const S=preload("res://shooter.gd")
const Roster=preload("res://roster.gd")

static func display(h,a,sim):
 if h.game.eagle: return
 if a.weapon in A.BOMBS and a.ammo[a.weapon]>0 and not h.game.build_open:
  for short_throw in [false,true]:
   var point=h.game.world.pos(A.landing(sim,a,short_throw),.16)
   var cam=h.game.world.cam
   if cam.is_position_behind(point): continue
   var at=cam.unproject_position(point)
   var hue=h.TEAMS[0] if short_throw else h.GOLD
   h.draw_arc(at,9,0,TAU,24,h.INK,4.,true)
   h.draw_arc(at,9,0,TAU,24,hue,2.,true)
   h.diamond(at.x,at.y,3,hue)
 var col=Roster.COLORS[a.lineage]
 var count=S.threshold(a)
 var x=h.size.x*.5
 var y=h.size.y*.5
 var lit=a.proc_until>sim.clock
 var cooldown=clampf((a.charge_until-sim.clock)/4.,0.,1.)
 # Keep the charge state visible when the scope hides the crystal.
 for i in count:
  var px=x+(i-(count-1)*.5)*16
  h.diamond(px,y+34,6,h.INK)
  h.diamond(px,y+34,4, col if lit or i<a.charge else Color("637786"))
 if a.charge>0: h.bar(x-23,y+43,46,2,cooldown,col)
 if a.hit_until>sim.clock:
  var hit_color=h.TEAMS[1] if a.finish else (h.GOLD if a.critical else h.IVORY)
  for j in 4:
   var d=Vector2.from_angle(PI/4.+j*PI/2)
   h.draw_line(h.size*.5+d*8,h.size*.5+d*17,h.INK,4,true)
   h.draw_line(h.size*.5+d*8,h.size*.5+d*17,hit_color,2,true)
  var txt=str(a.hit_damage)
  if a.critical: txt+="  HEADSHOT"
  if a.finish: txt+="  KO"
  h.draw_string_outline(h.bold,Vector2(x+30,y-18),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,17,5,h.INK)
  h.label(x+30,y-18,txt,17,hit_color,h.bold)
 var message=""
 if lit: message=S.TRAITS[a.lineage]+" activated"
 elif a.haven_until>sim.clock: message="Haven   ·   %.1fs"%(a.haven_until-sim.clock)
 elif a.barrier>0: message="Barrier   +%d HP"%ceili(a.barrier)
 elif a.boost>0: message="Haste   ·   %.1fs"%a.boost
 if message!="":
  h.box(x-106,h.size.y-234,212,32,h.INK)
  h.label(x,h.size.y-212,message,16,col,h.bold,true)

static func gap(a,clock):
 var pulse=1.-smoothstep(0.,.18,clock-a.shot_at)
 return 4.+pulse*5.+a.lift*6.-a.duck*1.5

static func belt(h,sim,a):
 var x=h.size.x-400
 var y=h.size.y-98
 h.gradient(Rect2(x-12,y-5,394,89),Color("101c2be6"),Color("06101af5"))
 h.box(x-12,y-5,394,1,h.BRASS)
 h.gradient(Rect2(18,y-5,306,89),Color("101c2bea"),Color("06101aef"))
 h.box(18,y-5,306,1,h.BRASS)
 var life=h.TEAMS[0] if a.hp>a.cap*.25 else h.TEAMS[1]
 h.glyph("heart",46,y+22,life)
 h.label(68,y+32,str(ceili(a.hp)),27,h.IVORY,h.bold)
 h.bar(35,y+42,271,6,a.hp/a.cap,life)
 if a.barrier>0: h.bar(35,y+50,271,3,a.barrier/S.barrier_cap(a),h.GOLD)
 h.explain(Rect2(18,y,306,48),"%d / %d HP"%[ceili(a.hp),a.cap],S.TRAITS[a.lineage]+"   ·   "+S.PASSIVE_TEXT[a.lineage])
 h.art.aura_badge(h,sim,a,Vector2(194,y-9))
 h.label(35,y+71,"B   "+("Home" if a.return_cd<=0 else "%ds"%ceili(a.return_cd)),14,h.FAINT,h.bold)
 h.label(141,y+71,"F1   Inspect",14,h.FAINT,h.bold)
 h.label(235,y+71,"V   "+("Help" if a.call_ready<=sim.clock else "%ds"%ceili(a.call_ready-sim.clock)),14,h.FAINT,h.bold)
 if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:
  h.box(h.size.x*.5-195,y-88,390,39,h.INK)
  h.label(h.size.x*.5,y-62,sim.notices[a.id][0],17,h.GOLD,h.bold,true)
 var color=Roster.COLORS[a.lineage]
 var index=a.weapon
 h.label(x,y+25,S.NAMES[index].to_upper(),19,h.IVORY,h.bold)
 var bomb=index in A.BOMBS
 var rounds="× %d"%a.ammo[index] if bomb else "%d / %d"%[a.ammo[index],a.reserve[index]]
 var state="AIR" if a.air>0 else ("CROUCH" if a.duck>.5 else ("RUN" if a.stance==S.RUN else ""))
 if a.prone: state="PRONE"
 if a.loading>0: state="RELOAD"
 elif a.ammo[index]==0: state="EMPTY" if a.reserve[index]==0 else "R   LOAD"
 elif bomb and A.cooldown(a,index,sim.clock)>0: state="%.1fs"%A.cooldown(a,index,sim.clock)
 h.label(x+200,y+24,state,14,h.GOLD,h.bold,true)
 h.label(x+309,y+26,rounds,21,color,h.bold,true)
 if a.loading>0 or a.drawing>0:
  var fill=1.-a.loading/S.RELOAD_TIME[index] if a.loading>0 else 1.-a.drawing/S.DRAW_TIME
  h.draw_arc(h.size*.5,22,-PI*.5,TAU*fill-PI*.5,32,color,2.,true)
 for i in A.NAMES.size():
  var px=x+i*42
  var selected=index==i
  var hue=color if selected else h.FAINT
  h.box(px,y+37,38,37,Color(hue,.27 if selected else .08))
  if A.owned(a,i):
   h.label(px+19,y+61,str(i+1),17,h.IVORY if selected else hue,h.bold,true)
   h.bar(px,y+71,38,3,float(a.ammo[i])/A.CAPACITY[i],hue)
  else: h.glyph("lock",px+19,y+55,h.LINE,.73)
 context_hint(h,a,index,bomb,y)
 var power="E   "+S.POWERS[a.lineage]
 if a.cd[3]>0: power+="   %ds"%ceili(a.cd[3])
 elif a.lineage!=Roster.Race.ELF and a.hp>0:
  var allies=S.nearby_allies(sim,a)
  if allies: power+="   +%d"%allies
 h.label(246,y+28,power,14,h.GOLD,h.bold,true)
 var hint=S.ACTIVE_TEXT[a.lineage]
 if a.lineage!=Roster.Race.ELF: hint+=" +N counts other allies in range."
 h.explain(Rect2(175,y,144,39),power,hint)

static func context_hint(h,a,index,bomb,y):
 var hint_text=""
 if h.game.eagle: hint_text="EAGLE    WASD   Pan    ·    F   Return"
 elif bomb: hint_text="LMB   Gold throw    ·    RMB   Teal lob"
 elif A.stock(a,index)==0: hint_text="5   Pistol    ·    K   Supply    ·    M   Chests"
 elif a.prone: hint_text="PRONE    ·    Spotted within 8 m"
 if hint_text:
  h.frame(h.size.x*.5-177,y+23,354,35)
  h.label(h.size.x*.5,y+46,hint_text,15,h.GOLD,h.bold,true)

static func guide(h,_a,i,left,row,hue):
 var key=["1–9","Q","R","Z"][i]
 h.keycap(left,row,key,hue)
 h.label(left+47,row+17,["Equip","Swap","Reload","Prone"][i],16,h.IVORY,h.bold)
 var hint=["Wheel cycles owned slots. K opens gear.","Return to the previous slot.","Spend reserves. Refill in base or at a chest.","Hide beyond 8 m. F for eagle view."][i]
 h.label(left+134,row+17,hint,14,h.FAINT)

static func summary(h,a):
 h.frame(18,78,259,75)
 h.glyph("bag",43,99,h.GOLD,.85)
 h.label(65,105,"K   Armory",16,h.IVORY,h.bold)
 h.atlas.resource(Vector2(187,99),0,1.)
 h.label(204,105,str(a.gold),16,h.GOLD,h.bold)
 h.label(33,136,"F   Eagle view     ·     Z   Prone",15,h.FAINT,h.bold)

static func panel(h):
 return Rect2((h.size-Vector2(990,658))*.5,Vector2(990,658))

static func button(i,j):
 if i==9: return Rect2(22+j*191,570,180,59)
 return Rect2(403+183*j,109+49*i,174,39)

static func action(i,j):
 if i==9: return Cmd.SWIFT_ARMOR if j==0 else Cmd.POWER+j-1
 return [Cmd.SELECT,Cmd.SUPPLY,Cmd.TUNE][j]+i

static func option(a,i,j):
 var cmd=action(i,j)
 if i==9 and j>0:
  var cost=S.PRISM_COST if j==4 else Cmd.ITEM_COST
  var can=a.items.size()<4 and (j!=4 or not "Prism" in a.items)
  return [cmd,cost if can else -1,""]
 if j==0 and i!=9:
  if A.owned(a,i):
   if not A.selectable(a,i): return [cmd,-1,"Empty"]
   return [cmd,0,"In hand" if a.weapon==i else "Equip"]
  cmd=Cmd.BUY_GUN+i
  return [cmd,A.PRICE[i],"Buy"]
 var cost=A.price(a,cmd)
 if j==1:
  if not A.owned(a,i): return [cmd,-1,"—"]
  if A.full(a,i): return [cmd,-1,"Full"]
  if not A.home(a): return [cmd,-1,"Base only"]
  return [cmd,cost,"Refill"]
 if i!=9 and (not A.owned(a,i) or A.DAMAGE[i]==0): return [cmd,-1,"—"]
 if cost<0: return [cmd,cost,"MAX"]
 if i==9: return [cmd,cost,"+%d HP"%A.ARMOR_HP[a.boots]]
 var rank=a.tuning[i]
 return [cmd,cost,"+%d%%"%(A.POWER[rank+1]-A.POWER[rank])]

static func click(h,p):
 var area=panel(h)
 var local=p-area.position
 if not area.has_point(p) or Rect2(925,0,65,66).has_point(local):
  h.game.set_build(false)
  return
 var a=h.game.sim.u[h.game.me]
 for i in 10:
  for j in (5 if i==9 else 3):
   if not button(i,j).has_point(local): continue
   var info=option(a,i,j)
   if info[1]<0 or info[1]>a.gold: return
   h.game.issue(info[0],a.p)
   if info[0]>=Cmd.SELECT and info[0]<Cmd.BUY_GUN: h.game.set_build(false)
   return

static func market(h,a):
 var area=panel(h)
 var x=area.position.x
 var y=area.position.y
 h.box(0,0,h.size.x,h.size.y,Color("040c16bc"))
 h.frame(x,y,990,658)
 h.label(x+25,y+43,"Armory",27,h.IVORY,h.bold)
 h.label(x+183,y+42,"Base supply online" if A.home(a) else "M    Find supply chests at rich camps",16,h.TEAMS[0],h.bold)
 h.atlas.resource(Vector2(x+775,y+35),0,1.)
 h.label(x+795,y+42,"%d gold"%a.gold,19,h.GOLD,h.bold)
 h.label(x+956,y+44,"×",28,h.FAINT,h.bold,true)
 h.box(x+22,y+60,946,1,h.LINE)
 for j in 5:
  h.label(x+[28,296,454,636,815][j],y+91,["LOADOUT","AMMO","SELECT","SUPPLY","DAMAGE"][j],14,h.FAINT,h.bold)
 for i in 10:
  if i<9:
   var py=y+109+i*49
   var ink=h.TEAMS[0] if a.weapon==i else h.IVORY
   if a.weapon==i: h.box(x+21,py,376,40,Color(ink,.12))
   h.keycap(x+28,py+9,str(i+1))
   h.label(x+66,py+17,A.NAMES[i],16,ink,h.bold)
   h.label(x+66,py+35,A.INFO[i],13,h.FAINT)
   var rounds=str(a.ammo[i]) if i in A.BOMBS else "%d / %d"%[a.ammo[i],a.reserve[i]]
   h.label(x+326,py+26,rounds if A.owned(a,i) else "—",16,h.FAINT,h.bold,true)
  for j in (5 if i==9 else 3):
   var rect=button(i,j)
   rect.position+=area.position
   var info=option(a,i,j)
   var cost=info[1]
   var ready=cost>=0 and cost<=a.gold
   var hue=h.GOLD if cost>0 else h.TEAMS[0]
   if not ready: hue=h.FAINT
   var center=rect.get_center()
   h.gradient(rect,Color(hue,.26 if rect.has_point(h.pointer) else .11),h.BASE)
   h.draw_rect(rect,hue if ready else h.LINE,false)
   var text=info[2]
   if cost>0: text+="   %dg"%cost
   elif cost==0 and j==1: text+="   Free"
   if i==9:
    var title=("Armor  +6% speed" if a.boots<3 else "Armor  +18% speed") if j==0 else h.OFFER_NAMES[j-1]+"   "+h.offer_bonus(j-1,a.items)
    h.label(center.x,center.y-4,title,15,h.IVORY,h.bold,true)
    if cost<0 and j>0: text="Equipped" if j==4 and "Prism" in a.items else "Slots full"
   h.label(center.x,center.y+(18 if i==9 else 5),text,15,hue,h.bold,true)
   if i==9 and j==0:
    for k in 3: h.box(center.x-44+30*k,center.y+24,26,3,h.TEAMS[0] if k<a.boots else h.LINE)
   if i<9 and j==2 and A.DAMAGE[i]>0:
    for k in 3: h.box(center.x-44+30*k,center.y+12,26,3,h.TEAMS[0] if k<a.tuning[i] else h.LINE)
 h.label(x+25,y+649,"K   Close     ·     %d / 4 gear slots     ·     Damage and armor upgrades persist through death"%a.items.size(),13,h.FAINT)
