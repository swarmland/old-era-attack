from pathlib import Path
p=Path("gait.gd")
s=p.read_text().replace('var last_site:Vector2','var last_site:Vector2\nvar team=2')
p.write_text(s)
p=Path("world.gd")
s=p.read_text().replace('    node=Gait.new()\n    add_child(node)','    node=Gait.new()\n    node.team=b.t\n    add_child(node)')
p.write_text(s)
p=Path("hud.gd")
s=p.read_text().replace('var hero_labels:Array[Rect2]=[]','var hero_labels:Array[Rect2]=[]\nvar marker_exclusions:Array[Rect2]=[]')
a=s.index('   var feet=model.position if model is Gait')
b=s.index('  if b.get("stun_until"',a)
s=s[:a]+'''   var feet=model.position if model is Gait else game.world.pos(b.p,0.)
   BattleHUD.selection_ring(self,cam,feet)
'''+s[b:]
p.write_text(s)
p=Path('battle_hud.gd')
s=p.read_text().replace('   fallen_mark(h,ground,age)','   fallen_mark(h,ground,age,h.TEAMS[actor.team])').replace(' h.troop_losses.clear()',' h.troop_losses.clear()\n h.marker_exclusions.clear()')
s=s.replace('static func fallen_mark(h,point,age):','''static func selection_ring(h,cam,feet):
 var at=cam.unproject_position(feet+Vector3.UP*.12)
 var ring=clampf(370/h.game.zoom,6.,16.)
 if not h.game.world.departures.is_empty():
  # Reserve the whole silhouette above the ring while bodies are visible.
  h.marker_exclusions.append(Rect2(at-Vector2(ring,ring*2.6),Vector2(2.*ring,ring*3.6)))
 # Leave the rear arc open where the legs meet the ground.
 var tilt=clampf(absf(cam.global_basis.z.y),.55,1.)
 h.draw_set_transform(at,0.,Vector2(1.,tilt))
 h.draw_arc(Vector2.ZERO,ring,.03,PI-.03,22,Color("79ffefde"),1.63,true)
 for angle in [PI+.08,TAU-.68]:
  h.draw_arc(Vector2.ZERO,ring,angle,angle+.6,6,Color("79ffefae"),1.32,true)
 h.draw_set_transform(Vector2.ZERO)

const MARK_OFFSETS=[Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,
 Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]

static func mark_position(h,point):
 for offset in MARK_OFFSETS:
  var candidate=point+offset*29.
  var rect=Rect2(candidate-Vector2(13,13),Vector2(26,26))
  if rect.position.x<0. or rect.end.x>h.size.x or rect.position.y<90. or rect.end.y>h.size.y-134.: continue
  if intersects_any(h.marker_exclusions,rect) or intersects_any(h.hero_labels,rect): continue
  h.marker_exclusions.append(rect)
  return candidate
 return Vector2.INF

static func intersects_any(rects,rect):
 for other in rects:
  if rect.intersects(other): return true
 return false

static func fallen_mark(h,ground,age,team_color):''').replace(' if opacity<=0. or over_hero(h.hero_labels,point): return',''' if opacity<=0.: return
 var point=mark_position(h,ground)
 if not point.is_finite(): return''').replace(' var bone=Color(Color("ffdfaf"),opacity)',' var bone=Color(team_color.lightened(.23),opacity)').replace('Color(Color("ed8958"),opacity),1.3','Color(team_color,opacity),2.')
p.write_text(s)
p=Path('test_king_ui.gd')
s=p.read_text().replace(' var hero_labels=[]',' var hero_labels=[]\n var marker_exclusions=[]\n const TEAMS=[Color.CYAN,Color.RED,Color.PURPLE]').replace(' var display_units=', ''' var ground=Vector2(370.,422.)
 var zone=Rect2(ground-Vector2(12,22),Vector2(24,38))
 probe.marker_exclusions.append(zone)
 var at=h.BattleHUD.mark_position(probe,ground)
 check(at.is_finite() and not zone.grow(12.).has_point(at),"Fallen marker clears a selected unit and its ring")
 var other=h.BattleHUD.mark_position(probe,ground)
 check(other.is_finite() and other.distance_to(at)>=26.,"Two nearby falls use distinct marker slots")
 probe.marker_exclusions.append(Rect2(ground-Vector2(70,70),Vector2(140,140)))
 check(not h.BattleHUD.mark_position(probe,ground).is_finite(),"Completely occupied areas suppress overlapping markers")
 var display_units=''')
p.write_text(s)
p=Path('test_motion.gd')
s=p.read_text().replace(' var departure=world.departures.back()', ' var departure=world.departures.back()\n check(horse.team==rider.t,"Confirmed falls retain the visible troop team")')
p.write_text(s)
