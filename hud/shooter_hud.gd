extends RefCounted
const Armor=preload("res://sim/shooter_armor.gd")
const A=preload("res://sim/arsenal.gd")
const Cmd=preload("res://sim/commands.gd")
const S=preload("res://sim/shooter.gd")
const Roster=preload("res://sim/roster.gd")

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
  var age=clampf(.42-a.hit_until+sim.clock+h.game.world.damage.between,0.,.42)
  var snap=1.-smoothstep(0.,.115,age)
  var fade=1.-smoothstep(.21,.42,age)
  var inner=8.+snap*7.
  var outer=inner+(14. if a.finish else 9.)+snap*3.
  hit_color.a=fade
  var outline=Color(h.INK,fade)
  for j in 4:
   var d=Vector2.from_angle(PI/4.+j*PI/2)
   h.draw_line(h.size*.5+d*inner,h.size*.5+d*outer,outline,5,true)
   h.draw_line(h.size*.5+d*inner,h.size*.5+d*outer,hit_color,3 if a.critical else 2,true)
   if a.finish:
    var angle=d.angle()
    h.draw_arc(h.size*.5,24.+age*70.,angle-.34,angle+.34,12,Color(hit_color,1.-smoothstep(.04,.3,age)),2.,true)
  var txt=str(a.hit_damage)
  if a.critical: txt+="  HEADSHOT"
  if a.finish: txt+="  KO"
  var at=Vector2(x+34,y-15.-age*45.)
  var points=roundi((20. if a.finish or a.critical else 17.)+snap*4.)
  h.draw_string_outline(h.bold,at,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,points,5,outline)
  h.label(at.x,at.y,txt,points,hit_color,h.bold)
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
 h.finish.deck(h,Rect2(x-12,y-5,394,89))
 h.finish.deck(h,Rect2(18,y-5,306,89))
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

const SHOP=Rect2(18,78,259,75)
static func summary(h,a):
 h.frame(SHOP.position.x,SHOP.position.y,SHOP.size.x,SHOP.size.y)
 h.glyph("bag",43,99,h.GOLD,.85)
 h.label(65,105,"K   Armory",16,h.IVORY,h.bold)
 h.atlas.resource(Vector2(187,99),0,1.)
 h.label(204,105,str(a.gold),h.fit(str(a.gold),h.bold,16,64),h.GOLD,h.bold)
 var hint="F   Return     ·     Space   Center" if h.game.eagle else "F   Eagle view     ·     Z   Prone"
 h.label(33,136,hint,15,h.FAINT,h.bold)
 h.explain(SHOP,"K   Armory","Inspect equipment, refill supplies and upgrade gear.")

const SIZE=Vector2(1080,718)
const ORDER=[4,5,2,0,8,3,7,1,6]
const CLOSE=Rect2(1018,8,54,50)

static func panel(h):
 return Rect2(((h.size-SIZE)*.5).floor(),SIZE)

static func tile(i):
 var pos=ORDER.find(i)
 return Rect2(24+pos%3*222,106+pos/3*143,212,133)

static func button(i,j):
 if i==9: return Rect2(24+((j+4)%5)*208,588,200,86)
 if j==0: return Rect2(721,403,314,51)
 return Rect2(721+(j-1)*161,463,153,50)

static func action(i,j):
 if i==9: return Cmd.SWIFT_ARMOR if j==0 else Cmd.HELMET+j-1
 return [Cmd.SELECT,Cmd.SUPPLY,Cmd.TUNE][j]+i

static func option(a,i,j):
 var cmd=action(i,j)
 if i==9 and j>0:
  return [cmd,Armor.price(a,j-1),Armor.BONUS[j-1]]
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
 elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
  var pos=ORDER.find(h.armory_slot)
  var col=pos%3
  var row=pos/3
  if code in [KEY_LEFT,KEY_RIGHT]: col=posmod(col+(1 if code==KEY_RIGHT else -1),3)
  else: row=posmod(row+(1 if code==KEY_DOWN else -1),3)
  h.armory_slot=ORDER[row*3+col]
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

static func preview(h,i,rect,dim=false):
 var sheet=h.art.armory
 var size=sheet.get_size()/3.
 var src=Rect2(Vector2(i%3,i/3)*size,size)
 h.draw_texture_rect_region(sheet,rect,src,Color("c2b4a4") if dim else Color.WHITE)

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
 var affordable=A.PRICE[i]<=a.gold
 var tone=h.GOLD if selected else (h.TEAMS[0] if equipped else h.FAINT)
 h.finish.face(h,rect,hover,selected,h.GOLD)
 h.gradient(Rect2(x+3,y+3,206,95),Color("160d0999"),Color("140e0c22"))
 if selected:
  h.box(x+4,y+3,204,2,h.GOLD)
  for edge in [x+4,x+206]: h.box(edge,y+4,2,12,h.GOLD)
 h.keycap(x+10,y+9,str(i+1),tone)
 h.label(x+44,y+26,A.NAMES[i],19,h.GOLD if selected else h.IVORY,h.title)
 if equipped: h.glyph("check",x+191,y+20,h.TEAMS[0],.85)
 preview(h,i,Rect2(x+18,y+31,176,66),not owned and not affordable and not selected and not hover)
 h.box(x+5,y+98,202,30,Color(h.BASE,.66))
 if owned:
  var color=h.TEAMS[0] if A.stock(a,i)>0 else h.TEAMS[1]
  var state="Equipped" if equipped else "Owned"
  if A.stock(a,i)==0: state="Empty"
  h.label(x+12,y+119,state,14,color,h.bold)
  var count="%d / %d"%[a.ammo[i],a.reserve[i]] if i not in A.BOMBS else "× %d"%a.ammo[i]
  h.label(x+165,y+119,count,15,h.IVORY,h.bold,true)
  if a.tuning[i]>0: pips(h,x+74,y+112,a.tuning[i])
 else:
  h.label(x+12,y+119,A.INFO[i],14,h.FAINT)
  h.art.painting(h,Rect2(x+144,y+105,17,17),h.art.COIN,Color.WHITE if affordable else h.FAINT)
  h.label(x+168,y+120,A.PRICE[i],16,h.GOLD if affordable else h.FAINT,h.bold)

static func stat(h,x,y,title,value,ratio,reference=-1.):
 h.label(x,y,title,15,h.FAINT,h.bold)
 h.bar(x+100,y-10,136,7,ratio,h.TEAMS[0])
 if reference>=0.:
  var marker=x+100+136*clampf(reference,0.,1.)
  h.box(marker-2,y-15,4,17,h.BASE)
  h.box(marker-1,y-14,2,15,h.GOLD)
 h.label(x+277,y,value,16,h.IVORY,h.bold,true)

static func details(h,a,origin):
 var i=h.armory_slot
 var x=origin.x+721
 var y=origin.y
 var owned=A.owned(a,i)
 var bomb=i in A.BOMBS
 var well=Rect2(x-19,y+74,352,451)
 h.finish.inset(h,well)
 h.gradient(well.grow(-2),Color("573624a0"),Color("180e09b9"))
 h.draw_rect(well,h.LINE,false)
 h.label(x,y+109,A.NAMES[i],29,h.IVORY,h.title)
 h.label(x,y+132,A.INFO[i],15,h.GOLD,h.bold)
 if A.DAMAGE[i]>0: pips(h,x+270,y+103,a.tuning[i])
 preview(h,i,Rect2(x+29,y+138,256,96))
 var damage=power(a,i)
 var held=a.weapon
 var compare=held!=i and held not in A.BOMBS and not bomb
 if bomb:
  var radius=A.blast_radius(i)
  stat(h,x,y+254,"Radius","%.2f m"%radius,radius/10.)
  if i==2: stat(h,x,y+282,"Peak hit",damage,damage/320.)
  else: stat(h,x,y+282,"Duration","3 s" if i==3 else "9 s",.333 if i==3 else 1.)
  stat(h,x,y+310,"Charges",a.ammo[i] if owned else A.CAPACITY[i],float(a.ammo[i])/A.CAPACITY[i] if owned else 1.)
 else:
  if compare:
   h.box(x+157,y+121,3,13,h.GOLD)
   h.label(x+168,y+133,A.NAMES[held],14,h.FAINT,h.bold)
  var ceiling=A.DAMAGE[A.SNIPER]*(1.+A.POWER[-1]*.01)*a.power
  stat(h,x,y+254,"Damage",damage,damage/ceiling,power(a,held)/ceiling if compare else -1.)
  stat(h,x,y+282,"Range","%d m"%A.RANGE[i],A.RANGE[i]/55.,A.RANGE[held]/55. if compare else -1.)
  stat(h,x,y+310,"Fire rate","%.1f/s"%(1./A.RATE[i]),.14/A.RATE[i],.14/A.RATE[held] if compare else -1.)
 var fastest=A.SPEED.max()
 stat(h,x,y+338,"Move speed","%d%%"%roundi(100*A.SPEED[i]),A.SPEED[i]/fastest,A.SPEED[held]/fastest if compare else -1.)
 var caption="%d + %d rounds    ·    %.2f s reload"%[A.CAPACITY[i],A.RESERVE[i],A.RELOAD[i]]
 if owned: caption="%d loaded    ·    %d reserve    ·    %.2f s reload"%[a.ammo[i],a.reserve[i],A.RELOAD[i]]
 if bomb: caption="Refills at base   ·   %d gold"%A.COST[i]
 if owned and A.stock(a,i)==0: caption="Refill here to use this slot" if A.home(a) else "Return to base for supplies"
 h.box(x,y+352,314,1,Color(h.LINE,.4))
 h.label(x+157,y+381,caption,h.fit(caption,h.bold,15,308),h.FAINT,h.bold,true)
 for j in 3: purchase_button(h,a,i,j,origin)

static func purchase_button(h,a,i,j,origin):
 var rect=button(i,j)
 rect.position+=origin
 var c=rect.get_center()
 var info=option(a,i,j)
 var text=info[2]
 var cost=info[1]
 var ready=cost>=0 and a.gold>=cost and a.hp>0
 var hover=rect.has_point(h.pointer)
 if ready and j==0: h.finish.gold(h,rect,hover)
 elif ready: h.finish.face(h,rect,hover,true,h.GOLD)
 else: h.finish.inset(h,rect)
 if j==0:
  if cost>0: text+="   ·   %d gold"%cost
  if ready: text+="      [Enter]"
  elif cost>a.gold: text+="   ·   Need %d more"%(cost-a.gold)
  var equipped=a.weapon==i and A.stock(a,i)>0
  var ink=h.BASE if ready else (h.TEAMS[0] if equipped else h.FAINT)
  if not ready: h.glyph("check" if equipped else "lock",rect.position.x+21,c.y,ink,.8)
  h.label(c.x,c.y+6,text,h.fit(text,h.bold,18,258),ink,h.bold,true)
  return
 var label="Refill" if j==1 else "Damage"
 var detail=text
 if not A.owned(a,i): detail="Buy first"
 elif j==2 and not A.DAMAGE[i]: detail="Unavailable"
 elif cost>=0:
  if j==2: label=text+" dmg"
  detail="%d gold"%cost if cost>0 else "Free"
  if cost>a.gold: detail="Need %d more"%(cost-a.gold)
 if ready:
  h.keycap(rect.position.x+8,c.y-11,"R" if j==1 else "U")
  c.x+=14
 h.label(c.x,c.y-3,label,h.fit(label,h.bold,15,117),h.GOLD if ready else h.FAINT,h.bold,true)
 h.label(c.x,c.y+16,detail,14,h.IVORY if ready else h.FAINT,h.bold,true)

static func equipment(h,a,origin,j):
 var rect=button(9,j)
 rect.position+=origin
 var x=rect.position.x
 var y=rect.position.y
 var info=option(a,9,j)
 var cost=info[1]
 var ready=cost>=0 and cost<=a.gold and a.hp>0
 var hover=rect.has_point(h.pointer)
 var equipped=cost<0
 if equipped or ready: h.finish.face(h,rect,hover and ready,equipped,h.TEAMS[0] if equipped else h.GOLD)
 else: h.finish.inset(h,rect)
 var title="Swift boots" if j==0 else Armor.NAMES[j-1]
 var note="Each rank adds 6% speed and extra HP."
 h.art.badge(h,Vector2(x+31,y+34 if j==0 else y+43),8 if j==0 else 31+j,44,h.BRASS if ready else h.LINE)
 if j==0:
  pips(h,x+7,y+60,a.boots)
 else:
  note=Armor.HELP[j-1]
  if j-1!=Armor.VEST: note+="  +%d HP"%Armor.HEALTH[j-1]
 if cost>a.gold: note+="  Need %d more gold."%(cost-a.gold)
 h.explain(rect,title,note)
 h.label(x+60,y+24,title,h.fit(title,h.title,19,134),h.IVORY,h.title)
 h.label(x+60,y+46,info[2],15,h.TEAMS[0] if ready or equipped else h.FAINT,h.bold)
 var status="Max rank" if j==0 else "Equipped"
 var tint=h.GOLD if ready else (h.TEAMS[0] if equipped else h.FAINT)
 if not equipped: status="%d gold"%cost
 if ready: h.art.painting(h,Rect2(x+60,y+56,16,16),h.art.COIN)
 else: h.glyph("check" if equipped else "lock",x+68,y+64,tint,.63)
 h.label(x+82,y+69,status,15,tint,h.bold)

static func market(h,a):
 var origin=panel(h).position
 var x=origin.x
 var y=origin.y
 h.can_hover=true
 h.tip_title=""
 h.box(0,0,h.size.x,h.size.y,Color("100805ce"))
 h.frame(x,y,SIZE.x,SIZE.y)
 h.gradient(Rect2(x+8,y+8,SIZE.x-16,56),Color("b9893825"),Color("85552500"),true)
 h.art.badge(h,Vector2(x+42,y+34),h.art.ANVIL,36,h.BRASS)
 h.label(x+70,y+44,"Armory",30,h.IVORY,h.display)
 h.glyph("home",x+275,y+34,h.TEAMS[0] if A.home(a) else h.FAINT,.85)
 h.label(x+299,y+40,"Base supplies available" if A.home(a) else "Refill at base   ·   M for supply chests",16,h.FAINT,h.bold)
 h.art.painting(h,Rect2(x+878,y+22,24,24),h.art.COIN)
 var balance="%d gold"%a.gold
 h.label(x+910,y+41,balance,h.fit(balance,h.bold,19,106),h.GOLD,h.bold)
 var close=Rect2(origin+CLOSE.position,CLOSE.size)
 h.draw_circle(close.get_center(),17,h.BRASS,true,-1,true)
 h.draw_circle(close.get_center(),15,h.Build.RED.lightened(.14) if h.hovered(close) else h.Build.RED,true,-1,true)
 h.label(x+1045,y+41,"×",24,h.IVORY,h.bold,true)
 h.box(x+24,y+64,1032,1,h.LINE)
 for col in 3:
  h.label(x+24+col*222,y+94,["LIGHT & RAPID","HEAVY & SCOPED","UTILITY"][col],14,h.FAINT,h.bold)
 for i in 9: card(h,a,i,origin)
 details(h,a,origin)
 h.box(x+24,y+543,1032,1,h.LINE)
 h.section(x+24,y+574,824,"ARMOR    %d / %d"%[a.items.size(),Cmd.ITEM_LIMIT])
 h.section(x+856,y+574,200,"BOOTS    %d / 3"%a.boots)
 for j in 5: equipment(h,a,origin,j)
 h.label(x+24,y+702,"1–9 or arrows   Inspect      Enter   Buy or equip      R   Refill      U   Upgrade",15,h.FAINT,h.bold)
 h.label(x+951,y+702,"K   Close",15,h.GOLD,h.bold)
 h.draw_tip()
