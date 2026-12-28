p="comms.gd"
s=open(p).read().replace("var wheel=false","var wheel=false\nvar inspecting=false").replace("return wheel or entry.visible","return inspecting or wheel or entry.visible").replace(" wheel=false\n Input.mouse_mode"," wheel=false\n inspecting=false\n Input.mouse_mode")
s=s.replace("  elif wheel:\n","  elif inspecting and e is InputEventKey and e.keycode==KEY_F1 and not e.pressed: close()\n  elif wheel:\n")
s=s.replace("  KEY_ENTER,KEY_KP_ENTER,KEY_C:",'''  KEY_F1:
   voice.stop_mic()
   game.dragging_map=false
   cursor=game.hud.get_local_mouse_position()
   inspecting=true
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  KEY_ENTER,KEY_KP_ENTER,KEY_C:''')
open(p,"w").write(s)
p="game.gd"
s=open(p).read().replace("player_role==Roster.WIZARD and not comms.busy()","player_role==Roster.WIZARD and (not comms.busy() or comms.inspecting)")
open(p,"w").write(s)
p="hud.gd"
s=open(p).read().replace('func focused()', '''var icons=preload("res://hud_icons.gd").new()
var tip_title=""
var tip_body=""
var tip_rect=Rect2()
var can_hover=false
var pointer=Vector2.ZERO

func glyph(key,x,y,c=IVORY,scale_factor=1.):
 icons.paint(self,key,Vector2(x,y),c,scale_factor)

func hovered(rect:Rect2) -> bool:
 return can_hover and rect.has_point(pointer)

func explain(rect:Rect2,heading:String,detail:String=""):
 if not hovered(rect): return
 tip_title=heading
 tip_body=detail
 tip_rect=rect

func draw_tip():
 if not can_hover: return
 if game.comms.inspecting:
  frame(size.x*.5-218,size.y-192,436,38)
  label(size.x*.5,size.y-167,"Hover an icon    ·    Release F1 to resume controls",16,GOLD,bold,true)
 if tip_title.is_empty(): return
 draw_rect(tip_rect,GOLD,false,1.5)
 var width=352.
 var flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
 var lines=body.get_multiline_string_size(tip_body,HORIZONTAL_ALIGNMENT_LEFT,width-32,16,flags).y
 var height=44. if tip_body.is_empty() else 53.+lines
 var x=clampf(pointer.x+20,12.,size.x-width-12.)
 var y=pointer.y+24
 if y+height>size.y-12: y=pointer.y-height-20
 y=clampf(y,12.,size.y-height-12.)
 frame(x,y,width,height)
 box(x+1,y+1,width-2,height-2,BASE)
 box(x,y,3,height,GOLD)
 label(x+16,y+28,tip_title,17,GOLD,bold)
 if not tip_body.is_empty():
  draw_multiline_string(body,Vector2(x+16,y+52),tip_body,HORIZONTAL_ALIGNMENT_LEFT,width-32,16,-1,IVORY,flags)

func focused()''')
s=s.replace('func _draw():','''func _draw():
 can_hover=false
 tip_title=""
 tip_body=""
 pointer=get_local_mouse_position()''')
s=s.replace(' draw_world_labels(sim,a)',''' can_hover=game.comms.active() and a.hp>0 and not game.stalled() and (game.comms.inspecting or (not Roster.mouse_look(a.role) and not game.comms.busy() and game.placement<0))
 draw_world_labels(sim,a)''')
s=s.replace(' draw_overlays(sim,a,objective)',' draw_overlays(sim,a,objective)\n draw_tip()')
s=s.replace(' return Rect2(size.x*.5-496,size.y-136,992,122)',' return Rect2(size.x*.5-396,size.y-136,792,122)').replace(' return Rect2(size.x*.5-485,size.y-49,175,30)',' return Rect2(size.x*.5-384,size.y-49,83,30)')
s=s.replace(' var gap=28 if Production.CATALOG[index].source==Production.BUILDING else 0\n return Rect2(28,223+index*29+gap,237,28)',''' var gap=20 if Production.CATALOG[index].source==Production.BUILDING else 0
 return Rect2(28+121*(index%2),211+floori(index/2.)*62+gap,116,58)''')
a=s.index(' var point=get_local_mouse_position()',s.index('func command_panel'))
b=s.index('func menu()',a)
s=s[:a]+''' explain(Rect2(28,602,234,27),"Army groups   ·   Tab","Cycle groups or select a formation below.")
 explain(Rect2(28,709,234,32),"Army orders","E advances the selected group. Shift + E guards a location.")

'''+s[b:]
s=s.replace(' label(33,620,"Army",20,IVORY,title)\n label(133,619,"Tab   Cycle group",15,FAINT)',' glyph("flag",46,614,GOLD,.86)\n label(237,619,"Tab",15,FAINT,bold,true)')
s=s.replace('  label(r.position.x+9,r.position.y+22,K.GROUPS[i],15,GOLD if selected else IVORY,bold)','''  glyph(["flag","soldier","archer","cavalry"][i],r.position.x+26,r.position.y+16,GOLD if selected else IVORY,.95)
  explain(r,K.GROUPS[i]+"   ·   %d"%counts[i],"Select this group for movement and guard orders.")''')
s=s.replace(' label(33,728,"E   Advance      Shift+E   Guard",15,IVORY,bold)',''' keycap(39,713,"E")
 glyph("arrow",89,724)
 label(145,729,"Shift + E",15,GOLD,bold)
 glyph("soldier",235,724,IVORY,.82)''')
s=s.replace(' var race=sim.crowns[a.t].race\n var counts=', ' var counts=')
a=s.index(' label(33,48,game.mode')
b=s.index(' if a.role==3:',a)
s=s[:a]+''' glyph("villager",43,42,TEAMS[a.t],.9)
 label(63,48,"%d / 8"%sim.humans.size(),16,IVORY,bold)
 keycap(132,31,"T")
 glyph("roster",179,42,FAINT,.86)
 label(214,48,"Esc",14,FAINT,bold)
 for j in 3: box(248,37+j*5,14,2,FAINT)
 explain(Rect2(18,18,189,48),"Roster   ·   T","%s   ·   %d humans and %d bots. View both teams."%[game.mode.capitalize(),sim.humans.size(),8-sim.humans.size()])
 explain(Rect2(207,18,70,48),"Match menu   ·   Esc","Role guide, sound, graphics and HUD options.")
''' +s[b:]
s=s.replace('  label(184,111,"%d gathering"%working.reduce(func(x,y): return x+y),13,FAINT,bold)','''  glyph("villager",215,104,FAINT,.78)
  label(235,110,str(working.reduce(func(x,y): return x+y)),15,IVORY,bold)
  explain(Rect2(18,78,259,46),Roster.RACES[race],K.ECONOMY[race]+"   ·   Workers gathering resources")''')
s=s.replace('   label(p.x+94,p.y+21,sim.Vale.RESOURCES[i],13,FAINT,body,true)','''   glyph("villager",p.x+83,p.y+16,FAINT,.56)
   label(p.x+102,p.y+22,str(working[i]),14,FAINT,bold,true)
   explain(Rect2(p,Vector2(116,33)),sim.Vale.RESOURCES[i],"%d stored   ·   %d assigned workers"%[bank[i],working[i]])''')
a=s.index('  for j in Production.FARM:',s.index('func sidebar(a,sim)'))
b=s.index(' else:\n  if focused():',a)
s=s[:a]+'''  for j in Production.FARM:
   var row=production_row(j)
   var x=row.position.x
   var y=row.position.y
   var item=Production.CATALOG[j]
   var index=Production.resource(item)
   var enough=Production.affordable(bank,j) and Production.unlocked(sim.crowns[a.t].fort,j)
   var col=Roster.COLORS[race] if item.kind==K.SPECIALTY[race] else IVORY
   if not enough: col=FAINT
   var chosen=game.placement==Cmd.production(j)
   gradient(row,Color(col,.17 if hovered(row) or chosen else .07),Color(col,.02),true)
   draw_rect(row,GOLD if chosen else LINE,false,1.)
   keycap(x+5,y+5,str((j+1)%10))
   glyph(item.kind,x+61,y+18,col,1.13)
   if not Production.unlocked(sim.crowns[a.t].fort,j): glyph("lock",x+98,y+16,FAINT,.62)
   var offset=14 if item.stone else 36
   atlas.resource(Vector2(x+offset,y+43),index,1.05)
   label(x+offset+12,y+49,str(item.cost),15,atlas.RESOURCE_COLORS[index] if bank[index]>=item.cost else TEAMS[1],bold)
   if item.stone:
    atlas.resource(Vector2(x+73,y+43),Production.STONE,.95)
    label(x+86,y+49,str(item.stone),15,FAINT if bank[Production.STONE]>=item.stone else TEAMS[1],bold)
   if hovered(row):
    var verb="Build" if item.source==Production.BUILDING else "Train"
    explain(row,verb+" "+K.name_of(item.kind,race)+"   ·   "+str((j+1)%10),Production.hint(sim,a.t,j))
  box(29,403,235,1,BRASS)
  if game.placement>=0: label(33,565,"Click ground   ·   Esc cancels",14,GOLD,bold)
  else:
   keycap(33,548,"U")
   glyph("soldier",77,559,GOLD,.86)
   if sim.crowns[a.t].fort.reinforced: glyph("check",141,559,TEAMS[0])
   else:
    label(95,565,"+2",15,IVORY,bold)
    atlas.resource(Vector2(149,559),0,1.)
    label(161,565,"60",15,GOLD,bold)
    atlas.resource(Vector2(207,559),2,1.)
    label(221,565,"80",15,FAINT,bold)
   explain(Rect2(27,544,239,32),"Royal guard   ·   U","Reserve deployed" if sim.crowns[a.t].fort.reinforced else "Add two defenders to the courtyard for 60 gold and 80 stone.")
''' +s[b:]
open(p,'w').write(s)
