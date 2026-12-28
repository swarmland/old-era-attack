exec(open('.tmp/real/edit136.py').read().split("change('hud'")[0])
change("battle_hud",'''static func troop_bar_anchor(h,at:Vector2,width:float)->Vector2:''','''static func troop_width(zoom):
 return clampf(884./zoom,26.,40.)

static func troop_bar_anchor(h,at:Vector2,width:float,departure=false)->Vector2:''')
change('battle_hud',''' for offset in BAR_ROWS:
  var q=at+Vector2(0.,offset)''',''' # Leave the column over a standing troop free when a fall overlaps
 # it. Move the fading interval beside that column before trying rows.
 for i in range(BAR_ROWS.size()+(2 if departure else 0)):
  var q=at
  if departure and i in [1,2]:
   q.x+=pitch.x*(1. if i==1 else -1.)
   if q.x<width*.5 or q.x>h.size.x-width*.5: continue
  else:
   q.y+=BAR_ROWS[i-2 if departure and i>2 else i]''')
change('battle_hud',' var w=clampf(670./zoom,18.,32.)',' var w=troop_width(zoom)')
change('battle_hud','  var anchor=troop_bar_anchor(h,at,w)','  var anchor=troop_bar_anchor(h,at,w,true)')
change('battle_hud','  var at=cam.unproject_position(pos)','  var at=cam.unproject_position(pos)')
change('battle_hud','  var alpha=1.-smoothstep(.29,.55,age)','  var alpha=1.-smoothstep(.29,.55,age)')
change('battle_hud','  h.box(left.x-1.,left.y-1.,w+2.,6.,Color(h.INK,alpha))','  h.box(left.x-1.,left.y-1.,w+2.,8.,Color(h.INK,alpha))')
change('battle_hud','  if drain>.5: h.box(left.x,left.y,drain,4.,Color(ember,alpha))','  if drain>.5: h.box(left.x,left.y,drain,6.,Color(ember,alpha))')
change('battle_hud','  var end=left+Vector2(drain,2.)','  var end=left+Vector2(drain,3.)')
change('hud','  if r==Roster.KING and game.squad_ui.ids.has(b.id):','  var selected=r==Roster.KING and game.squad_ui.ids.has(b.id)\n  if selected:')
change('hud','  elif b.id>=Roster.SIZE and b.hp==b.cap and b.k not in ["guard","whelp"]: continue','  elif b.id>=Roster.SIZE and b.hp==b.cap and b.k not in ["guard","whelp"] and not (selected and b.k in ["soldier","cavalry","archer"]): continue')
change('hud','   w=clampf(670./game.zoom,18.,32.)','   w=BattleHUD.troop_width(game.zoom)')
change('hud','  var thickness=4 if compact else 5','  var thickness=6 if compact else 5')
change('hud','\nconst Gait=preload("res://gait.gd")\n\nfunc draw_world_labels','\nconst Gait=preload("res://gait.gd")\nfunc draw_world_labels')
change('test_king_ui','670./26.', '884./26.') if False else None
p=Path('test_king_ui.gd')
p.write_text(p.read_text().replace("670./26.","884./26.").replace('probe.boxes[1].position.y==311.', 'probe.boxes[1].position==Vector2(417.,320.)'))
