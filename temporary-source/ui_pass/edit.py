p='game.gd'
s=open(p).read().replace('  if e.keycode==KEY_T:', '''  if e.keycode==KEY_F7:
   hud.compact=not hud.compact
   return
  if e.keycode==KEY_T:''')
s=s.replace('  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return','''  if hud.action_bounds().has_point(e.position):
   if e.button_index==1 and hud.layout_button().has_point(e.position): hud.compact=not hud.compact
   return
  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return''')
open(p,'w').write(s)
p='hud.gd'
s=open(p).read().replace('var buttons = []','''var buttons = []
var compact=false

func focused() -> bool:
 return game.me>=0 and game.tutorial==null and (compact or game.sim.u[game.me].scope)

func action_bounds() -> Rect2:
 return Rect2(size.x*.5-496,size.y-136,992,122)

func layout_button() -> Rect2:
 return Rect2(size.x*.5-485,size.y-49,175,30)
''').replace('    31,32:', '    37: compact=not compact\n    31,32:')
s=s.replace(' button(x+32,y+395', ''' button(x+32,y+337,266,47,37,"F7     HUD    "+("Compact" if compact else "Full"))
 button(x+32,y+401''')
s=s.replace(' if role==0:\n  for i in 3:', ''' if role==0:
  if focused(): return Rect2(18,78,259,39).has_point(p)
  for i in 3:''')
s=s.replace('  frame(18,78,259,192)', '''  if focused():
   frame(18,78,259,39)
   atlas.resource(Vector2(39,98),0,1.1)
   label(56,103,"%dg"%a.gold,16,GOLD,bold)
   var hint="F7   Shop" if not a.points else "%d talent   ·   4 / 5"%a.points
   label(192,103,hint,15,IVORY,bold,true)
   return
  frame(18,78,259,192)''')
a=s.index(' frame(18,y,259,158)')
b=s.index(' if preview.walls:',a)
s=s[:a]+' if not focused():\n'+''.join(' '+l for l in s[a:b].splitlines(True))+s[b:]
s=s.replace(' frame(18,282,259,102)',' if focused(): return\n frame(18,282,259,102)').replace(' if r==0: warrior_display',' if r==0 and not focused(): warrior_display')
s=s.replace(' if y+56<=end:', ' if not focused() and y+56<=end:').replace(' else:\n  y-=34\n  frame(x,y,338,34)',' elif not focused():\n  y-=34\n  frame(x,y,338,34)')
a=s.index(' var action="B   Recall"')
b=s.index('  frame(mid-170',a)
s=s[:a]+' if a.recall>0:\n'+s[b:]
a=s.index(' var recall_x=')
b=s.index(' for strike in sim.strikes:',a)
s=s[:a]+s[b:]
a=s.index(' frame(mid-332,16')
b=s.index('func draw_field_hints',a)
s=s[:a]+''' frame(mid-332,16,664,65)
 for t in 2:
  var x=mid-316+382*t
  var hp=palace_health(sim,t)
  var tint=TEAMS[t]
  var alive=sim.king_alive(t)
  gradient(Rect2(x,20,250,54),Color(tint,.13),Color(tint,0.),true)
  crown(Vector2(x+18,38),GOLD if alive else FAINT,.45)
  label(x+40,44,Roster.TEAMS[t].to_upper(),16,tint,bold)
  label(x+110,44,"King down" if not alive else ("Your keep" if t==a.t else "Enemy"),14,IVORY if alive else GOLD,body)
  label(x+224,44,"%d%%"%ceili(hp*100.),16,tint,bold,true)
  bar(x,55,250,10,hp,tint)
  for notch in range(1,10): box(x+25*notch,55,1,10,Color("07162188"))
 var points=PackedVector2Array([Vector2(-61,0),Vector2(-43,-32),Vector2(43,-32),Vector2(61,0),Vector2(43,32),Vector2(-43,32),Vector2(-61,0)])
 draw_set_transform(Vector2(mid,48))
 draw_colored_polygon(points,BASE)
 draw_polyline(points,BRASS,1.5,true)
 draw_set_transform(Vector2.ZERO)
 label(mid,56,"%02d:%02d"%[int(sim.clock/60),int(sim.clock)%60],23,IVORY,bold,true)

'''+s[b:]
s=s.replace(' if not show_boss:\n  frame(x,94',' if not show_boss and (not focused() or sim.shrine_open() or s.opens-sim.clock<=5. and s.owner<0):\n  frame(x,94')
s=s.replace(' frame(mid-246,140,492,42)',''' if focused() and f.alarm<=sim.clock and a.get("mark_end",0.)<=sim.clock and not sim.Dragon.awake(sim):
  return goal_text
 frame(mid-246,140,492,42)''')
a=s.index(' frame(mid-496,bottom-136')
b=s.index(' for j in 4:',a)
s=s[:a]+''' var bounds=action_bounds()
 frame(bounds.position.x,bounds.position.y,bounds.size.x,bounds.size.y)
 var tint=TEAMS[a.t]
 var race=Loadouts.lineage(sim,a)
 var left=mid-406
 var center=Vector2(mid-451,bottom-91)
 var health=clampf(a.hp/a.cap,0.,1.)
 var life=Color("ff765c") if health<=.25 else tint
 gradient(Rect2(mid-494,bottom-134,374,84),Color(life,.15),Color(life,0.),true)
 draw_circle(center,35,BASE)
 draw_arc(center,33,0,TAU,52,LINE,3,true)
 draw_arc(center,33,-PI/2,-PI/2+TAU*health,52,life,3,true)
 role_icon(center,r,tint)
 var nameplate=role_names[r]+("   Lv. %d"%a.level if r in [0,2] else "")
 label(left,bottom-105,nameplate,21,IVORY,title)
 label(left+212,bottom-105,"%d / %d HP"%[ceili(a.hp),a.cap],16,life,bold,true)
 bar(left,bottom-96,266,12,health,life)
 for i in range(1,10): box(left+26.6*i,bottom-96,1,12,Color("07162166"))
 if r==Roster.WIZARD:
  for i in 5: bar(left+i*35,bottom-75,32,7,(a.mana-i*20)/20.,Color("77c9ff"))
  label(left+224,bottom-65,"%d MP"%a.mana,14,Color("93d8ff"),bold,true)
 elif r==Roster.WARRIOR:
  for i in 3: box(left+39*i,bottom-75,35,7,GOLD if i<a.momentum else LINE)
  label(left+196,bottom-65,"Q empowered" if a.momentum==W.MAX_STACKS else "Momentum  %d / 3"%a.momentum,14,GOLD if a.momentum else FAINT,bold,true)
 elif r==Roster.SHOOTER:
  if a.barrier>0: bar(left,bottom-75,146,7,a.barrier/30.,Roster.COLORS[race])
  else: label(left,bottom-65,S.TRAITS[race],14,FAINT,bold)
  label(left+223,bottom-65,"%d / %d hits"%[a.charge,S.threshold(a)],14,Roster.COLORS[race],bold,true)
 else:
  label(left,bottom-65,"Army   /   "+K.GROUPS[game.army],14,FAINT,bold)
 box(mid-483,bottom-51,966,1,LINE)
 if r in [0,2]:
  bar(mid-116,bottom-52,597,3,1. if a.level==sim.MAX_LEVEL else a.xp/100.,GOLD)
''' +s[b:]
s=s.replace('  box(x,bottom-57,144*(1.-a.cd[j]/duration),2,accent)','''  var fraction=clampf(1.-a.cd[j]/duration,0.,1.)
  box(x,bottom-58,144*fraction,3,accent)
  if a.cd[j]>0: box(x+144*fraction,bottom-125,144*(1.-fraction),66,Color("02091294"))''')
a=s.index(' if a.call_ready>sim.clock:',s.index('func draw_action_bar'))
b=s.index(' if sim.notices.has',a)
s=s[:a]+''' var baseline=bottom-27
 var toggle=layout_button()
 if not Roster.mouse_look(r) and toggle.has_point(get_local_mouse_position()): draw_rect(toggle,PANEL)
 label(mid-472,baseline,"F7   "+("Full HUD" if compact else "Compact HUD"),15,GOLD,bold)
 var recall="B   Recall"
 if a.recall>0: recall="B   Cancel"
 elif not sim.has(a.t,"palace"): recall="Palace lost"
 elif a.return_cd>0: recall="Recall  %ds"%ceili(a.return_cd)
 label(mid-283,baseline,recall,15,FAINT if a.return_cd>0 else IVORY,bold)
 var detail=["Click to move","RMB   Scope","Shift Q   Self-heal","Space   Center"][r]
 if r in [0,2]: detail+="     ·     "+("Max level" if a.level==sim.MAX_LEVEL else "%d / 100 XP"%a.xp)
 label(mid+46,baseline,detail,15,FAINT,body,true)
 if a.call_ready>sim.clock:
  label(mid+352,baseline,"Rally ready in %ds"%ceili(a.call_ready-sim.clock),15,FAINT,bold,true)
 else:
  label(mid+242,baseline,"Z   Rally",15,IVORY,bold)
  label(mid+365,baseline,"V   Backup" if sim.Bots.helper_for(sim,a) else "M   Map",15,IVORY,bold)
''' +s[b:]
open(p,'w').write(s)
