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
 elif A.stock(a,index)==0:
  hint_text="B   Recall    ·    K   Free pistol refill" if index==A.PISTOL else "5   Pistol    ·    K   Supply    ·    M   Chests"
 elif a.prone: hint_text="PRONE    ·    Spotted within 8 m"
 if hint_text:
  h.frame(h.size.x*.5-177,y+23,354,35)
  h.label(h.size.x*.5,y+46,hint_text,15,h.GOLD,h.bold,true)

static func guide(h,_a,i,left,row,hue):
 var key=["1–9","Q","R","Z"][i]
 h.keycap(left,row,key,hue)
 h.label(left+47,row+17,["Equip","Swap","Reload","Prone"][i],16,h.IVORY,h.bold)
 var hint=["Start with 5. Buy other slots in K.","Return to the previous slot.","Spend reserves. Refill in base or at a chest.","Hide beyond 8 m. F for eagle view."][i]
 h.label(left+134,row+17,hint,14,h.FAINT)

static func summary(h,a):
 h.frame(18,78,259,75)
 h.glyph("bag",43,99,h.GOLD,.85)
 h.label(65,105,"K   Armory",16,h.IVORY,h.bold)
 h.atlas.resource(Vector2(187,99),0,1.)
 h.label(204,105,str(a.gold),16,h.GOLD,h.bold)
 h.label(33,136,"F   Eagle view     ·     Z   Prone",15,h.FAINT,h.bold)

const SIZE=Vector2(1080,718)
const ORDER=[4,5,2,0,8,3,7,1,6]
const CLOSE=Rect2(1018,8,54,50)

static func panel(h):
 return Rect2(((h.size-SIZE)*.5).floor(),SIZE)

static func tile(i):
 var pos=ORDER.find(i)
 return Rect2(24+pos%3*222,106+pos/3*143,212,133)

static func button(i,j):
 if i==9: return Rect2(24+j*208,588,200,86)
 if j==0: return Rect2(721,403,314,51)
 return Rect2(721+(j-1)*161,463,153,50)

static func action(i,j):
 if i==9: return Cmd.SWIFT_ARMOR if j==0 else Cmd.POWER+j-1
 return [Cmd.SELECT,Cmd.SUPPLY,Cmd.TUNE][j]+i

static func option(a,i,j):
 var cmd=action(i,j)
 if i==9 and j>0:
  var cost=S.PRISM_COST if j==4 else Cmd.ITEM_COST
  var can=a.items.size()<Cmd.ITEM_LIMIT and (j!=4 or not "Prism" in a.items)
  return [cmd,cost if can else -1,""]
 if j==0 and i!=9:
  if A.owned(a,i):
   if not A.selectable(a,i): return [cmd,-1,"Empty"]
   return [cmd,-1,"Equipped"] if a.weapon==i else [cmd,0,"Equip"]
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
 var next=roundi(A.DAMAGE[i]*a.power*(1.+.01*A.POWER[rank+1]))
 return [cmd,cost,"%d → %d"%[power(a,i),next]]

static func power(a,i):
 return roundi(A.DAMAGE[i]*a.power*A.multiplier(a,i))

static func activate(h,i,j):
 var a=h.game.sim.u[h.game.me]
 var info=option(a,i,j)
 if a.hp<=0 or info[1]<0 or info[1]>a.gold: return
 h.game.issue(info[0],a.p)
 if info[0]>=Cmd.SELECT and info[0]<Cmd.BUY_GUN: h.game.set_build(false)

static func key(h,code):
 if code>=KEY_1 and code<=KEY_9: h.armory_slot=code-KEY_1
 elif code in [KEY_ENTER,KEY_KP_ENTER]: activate(h,h.armory_slot,0)
 elif code==KEY_R: activate(h,h.armory_slot,1)
 elif code==KEY_U: activate(h,h.armory_slot,2)

static func click(h,p):
 var area=panel(h)
 var local=p-area.position
 if not area.has_point(p) or CLOSE.has_point(local):
  h.game.set_build(false)
  return
 for i in 9:
  if tile(i).has_point(local):
   h.armory_slot=i
   return
 for j in 3:
  if button(h.armory_slot,j).has_point(local): return activate(h,h.armory_slot,j)
 for j in 5:
  if button(9,j).has_point(local): return activate(h,9,j)

static func preview(h,i,rect):
 var sheet=h.art.armory
 var size=sheet.get_size()/3.
 var src=Rect2(Vector2(i%3,i/3)*size,size)
 h.draw_texture_rect_region(sheet,rect,src)

static func pips(h,x,y,n):
 for k in 3: h.box(x+k*15,y,12,4,h.GOLD if k<n else h.LINE)

static func card(h,a,i,origin):
 var rect=tile(i)
 rect.position+=origin
 var x=rect.position.x
 var y=rect.position.y
 var owned=A.owned(a,i)
 var selected=h.armory_slot==i
 var equipped=a.weapon==i
 var hover=rect.has_point(h.pointer)
 var tone=h.GOLD if selected else (h.IVORY if hover else h.LINE)
 h.gradient(rect,Color("37404a") if selected else (Color("274254") if hover else h.PANEL),h.BASE)
 h.draw_rect(rect,tone,false,2 if selected else 1)
 h.keycap(x+10,y+9,str(i+1),tone if selected else h.FAINT)
 h.label(x+44,y+26,A.NAMES[i],17,h.IVORY,h.bold)
 preview(h,i,Rect2(x+18,y+31,176,66))
 if owned:
  var color=h.TEAMS[0] if A.stock(a,i)>0 else h.TEAMS[1]
  var state="Equipped" if equipped else "Owned"
  if A.stock(a,i)==0: state="Empty"
  h.label(x+12,y+119,state,14,color,h.bold)
  var count="%d / %d"%[a.ammo[i],a.reserve[i]] if i not in A.BOMBS else "× %d"%a.ammo[i]
  h.label(x+165,y+119,count,15,h.IVORY,h.bold,true)
  if a.tuning[i]>0: pips(h,x+12,y+124,a.tuning[i])
 else:
  var ready=A.PRICE[i]<=a.gold
  h.label(x+12,y+119,A.INFO[i],14,h.FAINT)
  h.atlas.resource(Vector2(x+154,y+114),0,.78)
  h.label(x+169,y+119,A.PRICE[i],15,h.GOLD if ready else h.FAINT,h.bold)

static func stat(h,x,y,title,value,ratio,reference=-1.):
 h.label(x,y,title,15,h.FAINT,h.bold)
 h.bar(x+106,y-9,124,6,ratio,h.TEAMS[0])
 if reference>=0.: h.box(x+105+124*minf(reference,1.),y-13,3,14,h.GOLD)
 h.label(x+276,y,value,15,h.IVORY,h.bold,true)

static func details(h,a,origin):
 var i=h.armory_slot
 var x=origin.x+721
 var y=origin.y
 var owned=A.owned(a,i)
 var bomb=i in A.BOMBS
 h.gradient(Rect2(x-19,y+74,352,451),Color("203748"),h.BASE)
 h.draw_rect(Rect2(x-19,y+74,352,451),h.LINE,false)
 h.label(x,y+109,A.NAMES[i],25,h.IVORY,h.bold)
 h.label(x,y+132,A.INFO[i],15,h.GOLD,h.bold)
 if A.DAMAGE[i]>0: pips(h,x+270,y+103,a.tuning[i])
 preview(h,i,Rect2(x+13,y+138,288,108))
 var damage=power(a,i)
 if bomb:
  var radius=A.blast_radius(a,i)
  stat(h,x,y+275,"Radius","%.2f m"%radius,radius/10.)
  if i==2: stat(h,x,y+304,"Peak hit",damage,damage/320.)
  else: stat(h,x,y+304,"Duration","3 s" if i==3 else "9 s",.333 if i==3 else 1.)
  stat(h,x,y+333,"Charges",a.ammo[i] if owned else A.CAPACITY[i],float(a.ammo[i])/A.CAPACITY[i] if owned else 1.)
 else:
  var held=a.weapon
  var compare=held!=i and held not in A.BOMBS
  if compare:
   h.box(x+157,y+121,3,13,h.GOLD)
   h.label(x+168,y+133,A.NAMES[held],14,h.FAINT,h.bold)
  var ceiling=A.DAMAGE[A.SNIPER]*(1.+A.POWER[-1]*.01)*a.power
  stat(h,x,y+275,"Damage",damage,damage/ceiling,power(a,held)/ceiling if compare else -1.)
  stat(h,x,y+304,"Range","%d m"%A.RANGE[i],A.RANGE[i]/55.,A.RANGE[held]/55. if compare else -1.)
  stat(h,x,y+333,"Fire rate","%.1f/s"%(1./A.RATE[i]),.14/A.RATE[i],.14/A.RATE[held] if compare else -1.)
 var caption="Includes %d charges"%A.CAPACITY[i] if bomb else "%d + %d rounds    ·    %.2f s reload"%[A.CAPACITY[i],A.RESERVE[i],A.RELOAD[i]]
 if owned and not bomb: caption="%d loaded    ·    %d reserve    ·    %.2f s reload"%[a.ammo[i],a.reserve[i],A.RELOAD[i]]
 if not owned and a.gold<A.PRICE[i]: caption="Need %d more gold"%(A.PRICE[i]-a.gold)
 if owned and A.stock(a,i)==0: caption="Refill here to use this slot" if A.home(a) else "Return to base for supplies"
 h.label(x+157,y+376,caption,15,h.FAINT,h.bold,true)
 for j in 3:
  var rect=button(i,j)
  rect.position+=origin
  var info=option(a,i,j)
  var cost=info[1]
  var ready=cost>=0 and a.gold>=cost and a.hp>0
  var active=j==0 and ready
  var ink=h.BASE if active else (h.IVORY if ready else h.FAINT)
  h.draw_rect(rect,h.GOLD if active else h.PANEL)
  if ready and rect.has_point(h.pointer): h.draw_rect(rect,Color(h.IVORY,.15))
  h.draw_rect(rect,h.GOLD if ready and not active else h.LINE,false)
  var c=rect.get_center()
  var text=info[2]
  if j==0:
   if cost>0: text+="    ·    %d gold"%cost
   if active: text+="     [Enter]"
   h.label(c.x,c.y+6,text,18,ink,h.bold,true)
  else:
   if not owned:
    var future="%d gold"%A.upgrade_cost(0) if A.DAMAGE[i]>0 else "Unavailable"
    if j==1: future="%d gold"%A.COST[i] if A.COST[i] else "Free"
    action_text(h,c,"Refill at base" if j==1 else "Upgrade",future,ink)
   elif j==2 and not A.DAMAGE[i]: action_text(h,c,"Damage","Unavailable",ink)
   else:
    var price="%d gold"%cost if cost>0 else ("Free" if cost==0 else text)
    var title="Refill" if j==1 else "Damage"
    if cost>=0: title="R   Refill" if j==1 else "U   "+text+" dmg"
    action_text(h,c,title,price,h.GOLD if ready else ink)

static func action_text(h,c,title,detail,ink):
 h.label(c.x,c.y-3,title,15,ink,h.bold,true)
 h.label(c.x,c.y+16,detail,14,h.FAINT,h.bold,true)

static func equipment(h,a,origin,j):
 var rect=button(9,j)
 rect.position+=origin
 var x=rect.position.x
 var y=rect.position.y
 var info=option(a,9,j)
 var cost=info[1]
 var ready=cost>=0 and cost<=a.gold
 var hover=rect.has_point(h.pointer)
 h.gradient(rect,h.PANEL,h.BASE)
 h.draw_rect(rect,h.GOLD if hover and ready else h.LINE,false)
 var title="Swift armor" if j==0 else h.OFFER_NAMES[j-1]
 var bonus=info[2] if j==0 else h.offer_bonus(j-1,a.items)
 var count=a.boots if j==0 else a.items.count("Prism" if j==4 else Cmd.ITEMS[j-1])
 if cost<0: bonus="Rank 3" if j==0 else ("Owned × %d"%count if count else "Not owned")
 if j==0:
  h.glyph("soldier",x+28,y+33,h.GOLD,1.5)
  pips(h,x+7,y+60,a.boots)
  h.explain(rect,title,"Each rank adds HP, 6%% speed and %d%% resistance to Wizard damage."%roundi(A.MAGIC_RESIST*100))
 else:
  h.draw_texture_rect(h.art.relics[j-1],Rect2(x+8,y+18,46,46),false)
  if count:
   h.box(x+7,y+51,22,17,h.BASE)
   h.label(x+18,y+65,"×%d"%count,13,h.TEAMS[0],h.bold,true)
  var note=h.offer_effect(j-1,a.items,a.role)
  if cost<0: note="Equipped in %d of %d slots"%[count,Cmd.ITEM_LIMIT] if count else "No open gear slots"
  h.explain(rect,title,note)
 h.label(x+61,y+24,title,15,h.IVORY,h.bold)
 h.label(x+61,y+46,bonus,15,h.TEAMS[0],h.bold)
 var status="Equipped" if j==4 and "Prism" in a.items else "Slots full"
 if j==0: status="Max rank"
 if cost>=0: status="%d gold"%cost
 h.label(x+61,y+69,status,15,h.GOLD if ready else h.FAINT,h.bold)

static func market(h,a):
 var origin=panel(h).position
 var x=origin.x
 var y=origin.y
 h.can_hover=true
 h.tip_title=""
 h.box(0,0,h.size.x,h.size.y,Color("030911ce"))
 h.frame(x,y,SIZE.x,SIZE.y)
 h.box(x+1,y+1,SIZE.x-2,SIZE.y-2,h.BASE)
 h.glyph("bag",x+42,y+34,h.GOLD,1.15)
 h.label(x+70,y+44,"Armory",28,h.IVORY,h.bold)
 h.glyph("home",x+275,y+34,h.TEAMS[0] if A.home(a) else h.FAINT,.85)
 h.label(x+299,y+40,"Base supplies available" if A.home(a) else "Refill at base   ·   M for supply chests",16,h.FAINT,h.bold)
 h.atlas.resource(Vector2(x+890,y+34),0,1.15)
 h.label(x+910,y+41,"%d gold"%a.gold,19,h.GOLD,h.bold)
 h.label(x+1045,y+43,"×",26,h.IVORY,h.bold,true)
 h.box(x+24,y+64,1032,1,h.LINE)
 for col in 3:
  h.label(x+24+col*222,y+94,["LIGHT & RAPID","HEAVY & SCOPED","UTILITY"][col],14,h.FAINT,h.bold)
 for i in 9: card(h,a,i,origin)
 details(h,a,origin)
 h.box(x+24,y+543,1032,1,h.LINE)
 h.label(x+24,y+574,"ARMOR",14,h.FAINT,h.bold)
 h.label(x+232,y+574,"PASSIVE GEAR     %d / %d"%[a.items.size(),Cmd.ITEM_LIMIT],14,h.FAINT,h.bold)
 for j in 5: equipment(h,a,origin,j)
 h.label(x+24,y+702,"1–9   Inspect      Enter   Buy or equip      R   Refill      U   Upgrade",15,h.FAINT,h.bold)
 h.label(x+951,y+702,"K   Close",15,h.GOLD,h.bold)
 h.draw_tip()
