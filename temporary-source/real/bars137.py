from pathlib import Path
p=Path('hud.gd')
s=p.read_text().replace('var troop_bar_cells={}','var troop_bar_cells={}\nvar hero_labels:Array[Rect2]=[]').replace(' troop_bar_cells.clear()',' troop_bar_cells.clear()\n hero_labels.clear()').replace('  if b.id<Roster.SIZE:\n   var badge=q','  if b.id<Roster.SIZE:\n   if r==Roster.KING: hero_labels.append(Rect2(q-Vector2(34,34),Vector2(68,46)))\n   var badge=q')
s=s.replace('   if anchor!=q:', '   if anchor!=q and not BattleHUD.over_hero(hero_labels,q):').replace('    q=anchor\n  var thickness','   q=anchor\n  var thickness')
s=s.replace('# Use the exact painted rectangle. A raised map pin can be several metres\n# from its resource when projected back onto the ground.','# Hit-test painted pins because elevated markers project away from their resource.').replace('var hero_labels:Array[Rect2]=[]\n\nfunc','var hero_labels:Array[Rect2]=[]\nfunc').replace(' return null\n\nconst Gait=', ' return null\nconst Gait=')
p.write_text(s)
p=Path("battle_hud.gd")
s=p.read_text()
a=s.index('static func troop_bar_anchor')
b=s.index('  var cell=Vector2i',a)
s=s[:a]+'''static func over_hero(labels,point):
 for box in labels:
  if box.has_point(point): return true
 return false

# Prefer the nearest side of a badge over covering its portrait with a
# health bar. Only already painted, visible labels reserve screen space.
static func clear_badges(labels,at,width):
 var q=at
 for box in labels:
  if not box.intersects(Rect2(q-Vector2(width*.5,1.),Vector2(width,8.))): continue
  var half=width*.5+3.
  q.x=box.position.x-half if q.x<box.get_center().x else box.end.x+half
 return q

static func troop_bar_anchor(h,at:Vector2,width:float,departure=false)->Vector2:
 var pitch=Vector2(width+4.,9.)
 var occupied:Dictionary=h.troop_bar_cells
 var bottom:float=h.size.y-134.
 # Keep the fading interval in a separate column when it would crowd
 # the active troop. Try the other side before resorting to rows.
 var origin=clear_badges(h.hero_labels,at,width)
 for i in range(BAR_ROWS.size()+(2 if departure else 0)):
  var q=origin
  if departure and (i==1 or i==2):
   q.x+=pitch.x*(1. if i==1 else -1.)
  else:
   q.y+=BAR_ROWS[i-2 if departure and i>2 else i]
  if q.y<90. or q.y>bottom or q.x<width*.5 or q.x>h.size.x-width*.5: continue
  if q!=origin and clear_badges(h.hero_labels,q,width)!=q: continue
'''+s[b:]
s=s.replace('absf(other.y-q.y)<pitch.y','absf(other.y-q.y)<(17. if departure else pitch.y)').replace(' var pitch=Vector2(width+4.,9.)',' var pitch=Vector2(width+4.,17.)').replace('else pitch.y)','else 9.)')
s=s.replace('  var anchor=troop_bar_anchor(h,at,w,true)\n','').replace('  if tip.distance_squared_to(anchor)>49.:','  at.x=tip.x\n  var anchor=troop_bar_anchor(h,at,w,true)\n  if tip.distance_squared_to(anchor)>49.:')
p.write_text(s)
p=Path('test_king_ui.gd')
s=p.read_text().replace(' var troop_bar_cells={}', ' var troop_bar_cells={}\n var hero_labels=[]')
p.write_text(s)
