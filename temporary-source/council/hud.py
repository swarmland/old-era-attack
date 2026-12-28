exec(open('.tmp/council/change.py').read().split("s=read('commands')")[0])
s=read("hud")
s=s.replace('["R    "+K.POWERS[race],K.DECREE[race]]','["Steel age","Research shipbuilding and launch a fleet at the coast."]').replace('Royal power    /    15 water    /    20s cooldown    /    Shields allies for 4s','WASD   Pan     Tab   Groups     Right-click   March     Shift + Right-click   Guard     1–0   Production')
s=cut(s,'const CITY=', 'const SHORTCUTS','''const ECONOMY=Rect2(18,78,259,124)
const ORDER_NAMES=["Gather","Auto","March","Guard","Home"]
const ORDER_KEYS=["Q","G","E","⇧ E","F"]
const ORDER_HELP=["Click a deposit to assign all workers or a farm to assign one. Shift + Q sends one worker.",
 "Distribute workers across nearby deposits.","Click a destination or right-click the field to advance.",
 "Click to hold a position or Shift + right-click the field.","Return all groups and the King to the castle. Request help during an alarm."]

func court():
 return Rect2(size.x*.5-565,size.y-162,248,148)

func army_bounds():
 return Rect2(size.x*.5-308,size.y-162,406,148)

func city_bounds():
 return Rect2(size.x*.5+107,size.y-162,458,148)

func king_panel_at(p):
 var fort=game.sim.crowns[game.sim.u[game.me].t].fort
 return ECONOMY.has_point(p) or village_bounds().has_point(p) or FleetHUD.bounds(fort).has_point(p) or court().has_point(p) or army_bounds().has_point(p) or city_bounds().has_point(p) or SHORTCUTS.has_point(p)

''')
s=cut(s,'func squad_box','func kingdom_totals','''func squad_box(i):
 return Rect2(army_bounds().position+Vector2(12+i*96,37),Vector2(92,44))

func order_box(i):
 return Rect2(army_bounds().position+Vector2(12+i*77,89),Vector2(73,48))

func order_action(i):
 return [Cmd.GATHER,Cmd.AUTO_GATHER,Cmd.march(game.army,false),Cmd.march(game.army,true),Cmd.HOME_GUARD][i]

func production_row(index:int) -> Rect2:
 return Rect2(city_bounds().position+Vector2(74+62*(index%6),14+62*floori(index/6.)),Vector2(58,56))

func production_click(index):
 game.placement=-1
 if index==Production.CATALOG.size(): game.issue(Cmd.REINFORCE,Vector2.ZERO)
 elif Production.CATALOG[index].source==Production.BUILDING: game.placement=Cmd.production(index)
 else: game.issue(Cmd.production(index))

func inspect_box(index):
 if game.player_role==Roster.KING: return production_row(index)
 return skill_box(index)

''')
s=cut(s,'func command_panel','func menu()', '''func command_panel(a,counts):
 var crown=game.sim.crowns[a.t]
 var area=army_bounds()
 var x=area.position.x
 var y=area.position.y
 frame(x,y,area.size.x,area.size.y)
 label(x+14,y+25,"ARMY",15,GOLD,bold)
 label(x+85,y+25,K.GROUPS[game.army],16,IVORY,bold)
 var stance="Guard" if crown.guard[game.army] else "Advance"
 if game.army==0 and (crown.guard.count(crown.guard[1])<4 or crown.orders.count(crown.orders[1])<4): stance="Split orders"
 label(x+197,y+25,stance,14,TEAMS[a.t],bold)
 label(x+348,y+25,"Tab",14,FAINT,bold)
 for i in 4:
  var r=squad_box(i)
  var selected=game.army==i
  gradient(r,Color(GOLD,.24) if selected else Color(IVORY,.1 if hovered(r) else .045),BASE)
  draw_rect(r,GOLD if selected else LINE,false,1.)
  glyph(["flag","soldier","archer","cavalry"][i],r.position.x+23,r.get_center().y,GOLD if selected else IVORY,.94)
  label(r.position.x+61,r.get_center().y+6,counts[i],17,TEAMS[a.t],bold,true)
  explain(r,K.GROUPS[i]+"   ·   "+str(counts[i]),"Select this group. Click again to locate a unit. Tab cycles groups.")
 for i in 5:
  var r=order_box(i)
  var hot=hovered(r) or game.placement==order_action(i)
  var tint=GOLD if hot else (Color("83dcc7") if i<2 else IVORY)
  draw_rect(r,Color(tint,.13 if hot else .05))
  draw_rect(r,tint if hot else LINE,false)
  label(r.get_center().x,r.position.y+19,ORDER_NAMES[i],14,tint,bold,true)
  label(r.get_center().x,r.end.y-7,ORDER_KEYS[i],13,GOLD,bold,true)
  explain(r,ORDER_NAMES[i]+"   ·   "+ORDER_KEYS[i],ORDER_HELP[i])

func court_panel(sim,a):
 var r=court()
 var x=r.position.x
 var y=r.position.y
 var f=sim.crowns[a.t].fort
 var race=sim.crowns[a.t].race
 frame(x,y,r.size.x,r.size.y)
 gradient(r,Color(TEAMS[a.t],.09),Color(TEAMS[a.t],0.),true)
 art.portrait(self,Vector2(x+48,y+52),34,Roster.KING,race,BRASS,a.hp<=0)
 label(x+95,y+42,Guide.AGES[f.age],21,IVORY,title)
 glyph("heart",x+103,y+64,TEAMS[a.t],.66)
 label(x+120,y+69,"%d / %d"%[ceili(a.hp),a.cap],15,IVORY,bold)
 bar(x+96,y+79,133,5,a.hp/a.cap,TEAMS[a.t])
 var progress=clampf(f.study/sim.Fort.RESEARCH,0.,1.)
 glyph("academy",x+25,y+113,GOLD,.84)
 bar(x+48,y+110,130,7,progress,GOLD)
 label(x+208,y+119,"%d%%"%floori(progress*100),14,GOLD,bold,true)
 explain(r,"Locate King   ·   Space","Click to return the camera to the courtyard. Left-click inside to reposition the King.\\n"+K.ARMY[race])

''')
s=cut(s,' if role==3 and ARMY.has_point',' return false\n\nfunc sidebar(',''' if role==Roster.KING:
  if court().has_point(p):
   game.placement=-1
   game.focus=game.sim.u[game.me].p
  if army_bounds().has_point(p):
   for j in 4:
    if not squad_box(j).has_point(p): continue
    game.placement=-1
    if game.army==j:
     for b in game.sim.u.values():
      var group=K.group(b.k)
      if b.t==game.side and b.hp>0 and b.job!=-2 and not b.has("royal") and group>0 and j in [0,group]:
       game.focus=b.p
       break
    game.army=j
   for i in 5:
    if not order_box(i).has_point(p): continue
    var action=order_action(i)
    if action in [Cmd.AUTO_GATHER,Cmd.HOME_GUARD]:
     game.placement=-1
     game.issue(action,Vector2.ZERO)
    else: game.placement=action if game.placement!=action else -1
  if city_bounds().has_point(p):
   for j in Production.CATALOG.size()+1:
    if production_row(j).has_point(p): production_click(j)
  return king_panel_at(p)
''')
s=s.replace('  frame(CITY.position.x,CITY.position.y,CITY.size.x,CITY.size.y)','  frame(ECONOMY.position.x,ECONOMY.position.y,ECONOMY.size.x,ECONOMY.size.y)\n  court_panel(sim,a)')
s=cut(s,'  for j in Production.FARM:\n   production_tile',' else:\n  if focused():','''  var area=city_bounds()
  frame(area.position.x,area.position.y,area.size.x,area.size.y)
  for i in 2:
   label(area.position.x+37,area.position.y+47+62*i,["TRAIN","BUILD"][i],14,GOLD,bold,true)
  for j in Production.CATALOG.size():
   production_tile(sim,a,j,race,bank,totals.built)
  var reserve=production_row(Production.CATALOG.size())
  var deployed=sim.crowns[a.t].fort.reinforced
  draw_rect(reserve,Color(GOLD,.16 if hovered(reserve) else .06))
  draw_rect(reserve,BRASS,false)
  glyph("check" if deployed else "soldier",reserve.get_center().x+3,reserve.get_center().y+2,GOLD,1.03)
  label(reserve.position.x+6,reserve.position.y+15,"U",13,GOLD,bold)
  explain(reserve,"Royal guard   ·   U","Reserve deployed" if deployed else "Add two defenders to the courtyard for 60 gold and 80 stone.")
''')
s=s.replace('var key=str((j+1)%10)','var key="Y" if j==Production.FARM else str((j+1)%10)').replace(' glyph(item.kind,row.get_center().x+3,row.get_center().y+2,color,1.13)',' if j==Production.FARM: wheat(row.get_center()+Vector2(3,2),color,1.1)\n else: glyph(item.kind,row.get_center().x+3,row.get_center().y+2,color,1.13)')
s=cut(s,'   if Input.is_key_pressed(KEY_SHIFT) and not atlas.panel.has_point(cursor)','   var site=sim.Vale.closest')
s=s.replace(' elif game.placement>=0:\n  var p=get_local_mouse_position()', ''' elif Cmd.is_march(game.placement) or game.placement==Cmd.GATHER:
  var cursor=get_local_mouse_position()
  if not king_panel_at(cursor) and not atlas.panel.has_point(cursor):
   draw_arc(cursor,18,0,TAU,32,GOLD,1.8,true)
   glyph("villager" if game.placement==Cmd.GATHER else ("soldier" if game.placement>=Cmd.DEFEND else "flag"),cursor.x,cursor.y,GOLD,.86)
 elif game.placement>=0:
  var p=get_local_mouse_position()''')
s=s.replace('func draw_action_bar(sim,a):','''func draw_action_bar(sim,a):
 if a.role==Roster.KING:
  var hint=""
  if game.placement>=0:
   hint="Place building"
   if game.placement==Cmd.SAIL: hint="Choose coast or sea"
   elif game.placement==Cmd.GATHER: hint="Choose a resource or farm"
   elif Cmd.is_march(game.placement): hint="Choose a position"
   hint+="   ·   Esc cancels"
  elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock: hint=sim.notices[a.id][0]
  if hint!="":
   frame(size.x*.5-236,size.y-211,472,36)
   label(size.x*.5,size.y-187,hint,16,GOLD,bold,true)
  return''')
s=cut(s,'  Roster.KING:\n   glyph(["flag"', ' explain(Rect2(mid-394')
s=s.replace('  var royal=r==3 and j==3\n','').replace(' and (not royal or sim.banks[a.t][3]>=K.WATER)','')
s=cut(s,'   if royal: help+=','   if r==2: help=').replace('K.POWERS[race] if role==Roster.KING','K.SPECIALISTS[race] if role==Roster.KING')
s=s.replace('WASD pans. Click to move. Tab cycles groups.', 'WASD pans. Click a troop to select its group. Tab cycles.').replace('  keycap(left,row,KEYS[i],hue)','''  if role==Roster.KING:
   keycap(left,row,["Q","E","F","Y"][i],hue)
   label(left+37,row+17,["Gather","March","Defend","Farm"][i],16,IVORY,bold)
   label(left+134,row+17,["Shift + Q assigns one worker.","Right-click to move. Shift holds ground.","Send everyone home to the castle.","Place a farm and assign a villager."][i],15,FAINT)
   continue
  keycap(left,row,KEYS[i],hue)''')
save('hud',s)
save('fleet_hud',read('fleet_hud').replace('const TOP=520','const TOP=214'))
save('test_menu',read('test_menu').replace('g.hud.CITY.', 'g.hud.city_bounds().').replace('g.hud.RESERVE.', 'g.hud.production_row(11).').replace('g.hud.ARMY.', 'g.hud.army_bounds().'))
