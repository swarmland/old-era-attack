from pathlib import Path
p=Path("gait.gd")
s=p.read_text().replace('var previous_cap=0.', 'var previous_cap=0.\nvar last_loss=0.').replace('  var lost=previous_hp-unit.get("hp",previous_hp)','  var lost=previous_hp-unit.get("hp",previous_hp)\n  last_loss=maxf(0.,lost)').replace('  previous_hp=-1.','  previous_hp=-1.\n  last_loss=0.')
p.write_text(s)
p=Path("hud.gd")
s=p.read_text().replace('var hero_labels:Array[Rect2]=[]','var hero_labels:Array[Rect2]=[]\nvar troop_losses:Array[Vector4]=[]\n')
s=s.replace(' troop_bar_cells.clear()\n hero_labels.clear()', ' BattleHUD.begin_labels(self)')
a=s.index('  if model is Gait and model.hit_time<.65:')
b=s.index('  if b.get("spell")',a)
s=s[:a]+'''  if model is Gait and model.hit_time<.65:
   BattleHUD.lost_health(self,model,b,q,w,thickness,compact)
'''+s[b:]
s=s.replace(' if r==Roster.KING: BattleHUD.last_contacts(self,game.world.departures,cam,game.zoom)',''' if r==Roster.KING:
  BattleHUD.last_contacts(self,game.world.departures,cam,game.zoom)
  BattleHUD.draw_losses(self,game.zoom)''').replace(' return null\nconst Gait=', ' return null\n\nconst Gait=')
p.write_text(s)
p=Path("battle_hud.gd")
s=p.read_text()
a=s.index('  var amount="−%d"')
b=s.index('  var end=left+',a)
s=s[:a]+'''  h.troop_losses.append(Vector4(anchor.x,anchor.y,ceili(actor.previous_hp),alpha))
'''+s[b:]
s+='''
static func begin_labels(h):
 h.troop_bar_cells.clear()
 h.troop_losses.clear()
 h.hero_labels.clear()

static func lost_health(h,model,b,q,w,thickness,compact):
 var remaining=h.bar_width(w,b.hp/b.cap)
 var loss=h.bar_width(w,model.damage_trail(b.hp)/b.cap)-remaining
 if loss<=.5: return
 var ember=Color("fff3bc").lerp(Color("dc7735"),smoothstep(.05,.46,model.hit_time))
 h.box(q.x-w/2+remaining,q.y,loss,thickness,ember)
 if compact and model.last_loss>=b.cap*.2 and model.hit_time<.55:
  var alpha=1.-smoothstep(.29,.55,model.hit_time)
  h.troop_losses.append(Vector4(q.x,q.y,ceili(model.last_loss),alpha))

# Wait for the last bar to take its place before drawing numbers. Never
# cover the unit above with text, even in a tightly packed selection.
static func draw_losses(h,zoom):
 if h.troop_losses.is_empty(): return
 var pitch=Vector2(troop_width(zoom)+4.,9.)
 for loss in h.troop_losses:
  var at=Vector2(loss.x,loss.y)
  if at.y<110.: continue
  var cell=Vector2i((at/pitch).floor())
  var clear=true
  for dy in range(0,-4,-1):
   for dx in range(-1,2):
    var q:Vector2=h.troop_bar_cells.get(cell+Vector2i(dx,dy),Vector2.INF)
    if q.y<at.y and q.y>at.y-26. and absf(q.x-at.x)<pitch.x:
     clear=false
     break
   if not clear: break
  if not clear or clear_badges(h.hero_labels,at-Vector2(0,16),pitch.x)!=at-Vector2(0,16): continue
  var amount="−%d"%int(loss.z)
  var ink=Color(h.INK,loss.w)
  var baseline=at+Vector2(-h.bold.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x*.5,-4.)
  h.draw_string_outline(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,5,ink)
  h.draw_string(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(Color("ffd899"),loss.w))
'''
p.write_text(s)
p=Path("test_king_ui.gd")
s=p.read_text().replace(' var hero_labels=[]',' var hero_labels=[]\n var troop_losses=[]').replace(' check(probe.losses==["−55"]',' h.BattleHUD.draw_losses(probe,884./26.)\n check(probe.losses==["−55"]')
p.write_text(s)
