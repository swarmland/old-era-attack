from pathlib import Path
p=Path('battle_hud.gd')
s=p.read_text().replace('  if entry.age>=.55 or entry.id<Roster.SIZE: continue','  if entry.age>=2.1 or entry.id<Roster.SIZE: continue').replace('  var alpha=1.-smoothstep(.29,.55,age)','''  # Once the health interval has drained, mark the visible resting
  # position briefly. Heroes in the rescue system have their own UI.
  if age>=.55:
   var ground=cam.unproject_position(actor.position)
   fallen_mark(h,ground,age)
   continue
  var alpha=1.-smoothstep(.29,.55,age)''')
s=s.replace('  var baseline=at+Vector2(-h.bold.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x*.5,-4.)\n  h.draw_string_outline(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,5,ink)\n  h.draw_string(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color(Color("ffd899"),loss.w))','''  var points=h.fit(amount,h.bold,21,pitch.x-4.)
  var extent=h.bold.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
  var baseline=at+Vector2(-extent*.5,-5.)
  h.draw_rect(Rect2(at.x-extent*.5-2.,at.y-24.,extent+4.,23.),Color(ink,.89*loss.w))
  h.draw_string(h.bold,baseline,amount,HORIZONTAL_ALIGNMENT_LEFT,-1,points,Color(Color("fff4cd"),loss.w))

static func fallen_mark(h,point,age):
 var opacity=smoothstep(.55,.69,age)*(1.-smoothstep(1.67,2.1,age))
 if opacity<=0. or over_hero(h.hero_labels,point): return
 var dark=Color(h.INK,.90*opacity)
 var bone=Color(Color("ffdfaf"),opacity)
 h.draw_circle(point,12.,dark)
 h.draw_arc(point,11.,0.,TAU,24,Color(Color("ed8958"),opacity),1.3,true)
 h.draw_circle(point+Vector2(0,-2),6.,bone)
 h.draw_rect(Rect2(point.x-3.,point.y+1.,6.,5.),bone)
 for x in [-2.5,2.5]:
  h.draw_circle(point+Vector2(x,-1),1.65,dark)
 h.draw_line(point+Vector2(0,4),point+Vector2(0,6),dark,1.)''')
p.write_text(s)
p=Path('test_king_ui.gd')
s=p.read_text().replace(' func draw_string_outline(_font,_pos,_text,_alignment,_width,_size,_outline,_color): pass',''' var markers=0
 func fit(_text,_font,size_hint,_width): return size_hint
 func draw_rect(_r,_color): pass
 func draw_circle(_p,_r,_color): markers+=1
 func draw_arc(_p,_r,_a,_b,_count,_color,_width,_smooth): pass''').replace(' func draw_line(_a,_b,_c,width,_aa):',' func draw_line(_a,_b,_c,width,_aa=false):').replace(' entry.age=.08\n entry.id=1',''' entry.age=.8
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.markers>0,"A visible troop fall gets a short confirmation after the health trail")
 var marks=probe.markers
 entry.age=2.1
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 entry.age=.8
 entry.id=1
 h.BattleHUD.last_contacts(probe,[entry],probe,884./26.)
 check(probe.markers==marks,"No late markers or permanent defeat symbol on a rescuable hero")
 entry.age=.08''')
p.write_text(s)
