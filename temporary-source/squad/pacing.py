from pathlib import Path
def change(path, *pairs):
 p=Path(path+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
change('resurrection',('const LIGHT=', '''# Help fallen heroes travel back to the front. Never accelerate the opening rush.
const RETURN_TIME=30.
const RETURN_RADIUS=300.
const LIGHT='''),(' b.shield=3.', ' b.shield=3.\n b.return_until=sim.clock+RETURN_TIME'),(' drop(sim,b)\n if b.role',' b.erase("return_until")\n drop(sim,b)\n if b.role'))
change('match',('var shrine={','''var previous_holder=-1
var shrine_streak=0
const FLANK_DISTANCE=75.
var shrine={'''),('  shrine.p=-shrine.p','''  # After three consecutive captures, pull the next fight toward the
  # opposing side. The following round always returns to a central ford.
  if shrine.owner<0: shrine_streak=0
  if shrine_streak>=3:
   shrine.p=Vector2((1-2*previous_holder)*FLANK_DISTANCE,0)
   shrine_streak=0
   announce("Shrine moving to the "+("west" if shrine.p.x<0 else "east")+" road",1-previous_holder)
  else:
   shrine.p=Vector2(0,15 if shrine.round%2 else -15)'''),(' shrine.owner=team\n',''' shrine.owner=team
 shrine_streak=shrine_streak+1 if previous_holder==team else 1
 previous_holder=team
'''),(' if a.id<Roster.SIZE: a.recover_at=clock+RECOVERY_DELAY',''' if a.id<Roster.SIZE:
  a.erase("return_until")
  a.recover_at=clock+RECOVERY_DELAY'''),('  b.recover_at=clock+RECOVERY_DELAY','  b.erase("return_until")\n  b.recover_at=clock+RECOVERY_DELAY'),(' if hero and update_hero(a,dt): return',''' if hero and a.has("return_until"):
  if clock>=a.return_until or a.p.distance_squared_to(a.home)>=Rescue.RETURN_RADIUS*Rescue.RETURN_RADIUS:
   a.erase("return_until")
 if hero and update_hero(a,dt): return'''),('1.65 if a.boost>0 else 1.', '1.65 if a.boost>0 or a.has("return_until") else 1.'),(' var depart=shrine.opens-(85 if shrine.round==0 else 14)',' var depart=shrine.opens-(85 if shrine.round==0 else (20 if shrine.p.x!=0 else 14))'),(' a.goal=a.p\n a.target=-1\n a.scope=false',' a.erase("return_until")\n a.goal=a.p\n a.target=-1\n a.scope=false'),('func cast(a,i,p):\n if a.role==Roster.KING or i<0 or i>3: return','func cast(a,i,p):\n if a.role==Roster.KING or i<0 or i>3: return\n if a.role!=Roster.SHOOTER or i!=2: a.erase("return_until")'),(' a.ammo[a.weapon]-=1',' a.erase("return_until")\n a.ammo[a.weapon]-=1'))
change('battle_hud',(' var side="North" if s.p.y<0 else "South"',' var side="North" if s.p.y<0 else "South"\n if s.p.x!=0: side="West" if s.p.x<0 else "East"'),(' h.explain(rect,side+" shrine   ·   "+detail,"Hold for four seconds to summon two treants. Both teams in the circle pause capture.")',''' var tip="Hold for four seconds to summon two treants. Both teams inside pause capture."
 if s.p.x!=0: tip="Three wins in a row moved this shrine to the side road. Hold it for four seconds to summon two treants."
 h.explain(rect,side+" shrine   ·   "+detail,tip)'''))
change('hud',(' label(left,bottom-110,Loadouts.TITLES[r][race],20,IVORY,title)',''' if a.get("return_until",0.)>sim.clock:
  var time_left=a.return_until-sim.clock
  var relief=Rect2(left,bottom-132,131,28)
  glyph("clock",left+10,bottom-117,life,.75)
  label(left+26,bottom-110,"+65%   %ds"%ceili(time_left),16,life,bold)
  explain(relief,"Return from shrine","Faster travel for up to 30s or 300 m from home. Combat ends the bonus.")
 else: label(left,bottom-110,Loadouts.TITLES[r][race],20,IVORY,title)'''))
change('playtest/controller',(' if tick%4:',' MAP["shrine"]=m.shrine.p\n if tick%4:'),('const MAP={','var MAP={'),(' if intent[3]!=goal:', ' if intent[3]!=goal or m.crowns[0].orders[0]!=MAP[goal]:'))
