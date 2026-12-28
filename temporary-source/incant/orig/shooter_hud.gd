extends RefCounted
const S=preload("res://shooter.gd")
const Roster=preload("res://roster.gd")

static func display(h,a,sim):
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
  if a.finish: txt+="  KO"
  elif a.critical: txt+="  CRIT"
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
 if a.barrier>0: h.bar(35,y+50,271,3,a.barrier/30.,h.GOLD)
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
 var rounds="%02d / %02d"%[a.ammo[index],S.CAPACITY[index]] if index<2 else "× 1"
 var state="AIR" if a.air>0 else ("CROUCH" if a.duck>.5 else ("WALK" if a.stance==S.WALK else ""))
 if a.loading>0: state="RELOAD"
 elif a.drawing>0: state="DRAW"
 elif index<2 and a.ammo[index]==0: state="R  RELOAD"
 elif index>=2 and a.cd[index-2]>0: state="%.1fs"%a.cd[index-2]
 h.label(x+224,y+24,state,14,h.GOLD,h.bold,true)
 h.label(x+325,y+26,rounds,23,color,h.bold,true)
 if a.loading>0 or a.drawing>0:
  var fill=1.-a.loading/S.RELOAD_TIME[index] if a.loading>0 else 1.-a.drawing/S.DRAW_TIME
  h.draw_arc(h.size*.5,22,-PI*.5,TAU*fill-PI*.5,32,color,2.,true)
 for i in 4:
  var card=h.skill_box(i)
  var px=card.position.x
  var selected=index==i
  var hue=color if selected else h.FAINT
  h.box(px,y+37,80,37,Color(hue,.21 if selected else .065))
  h.label(px+6,y+61,str(i+1),15,h.IVORY,h.bold)
  if i<2:
   var length=42 if i==0 else 51
   h.box(px+24,y+51,length,4,hue)
   h.box(px+23,y+50,23,10,hue)
   h.box(px+29,y+59,5,7,hue)
   if i==1: h.box(px+36,y+44,19,5,hue)
  else:
   h.art.icon(h,Rect2(px+28,y+39,32,32),h.art.skill_id(1,a.lineage,i-2))
  var fraction=float(a.ammo[i])/S.CAPACITY[i] if i<2 else 1.-a.cd[i-2]/h.Loadouts.SHOOTER_TIMES[i-2]
  if selected and a.loading>0: fraction=1.-a.loading/S.RELOAD_TIME[i]
  h.bar(px,y+72,80,3,fraction,hue)
  h.explain(card,"%d   ·   %s"%[i+1,S.NAMES[i]],S.INFO[i]+"  Wheel cycles. Q swaps.")
 var power="E   "+S.POWERS[a.lineage]
 if a.cd[3]>0: power+="   %ds"%ceili(a.cd[3])
 elif a.lineage!=Roster.Race.ELF and a.hp>0:
  var allies=S.nearby_allies(sim,a)
  if allies: power+="   +%d"%allies
 h.label(246,y+28,power,14,h.GOLD,h.bold,true)
 var hint=S.ACTIVE_TEXT[a.lineage]
 if a.lineage!=Roster.Race.ELF: hint+=" +N counts other allies in range."
 h.explain(Rect2(175,y,144,39),power,hint)

static func guide(h,_a,i,left,row,hue):
 var key=["1–4","Q","R","M1"][i]
 h.keycap(left,row,key,hue)
 h.label(left+47,row+17,["Equip","Swap","Reload","Fire"][i],16,h.IVORY,h.bold)
 var hint=["Carbine, rifle, blast, flash. Wheel cycles.","Return to the previous slot.","Refill the active gun. Switching cancels.","Right click to focus or use rifle zoom."][i]
 h.label(left+134,row+17,hint,14,h.FAINT)
