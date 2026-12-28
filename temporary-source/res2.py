from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("world",('   if preview.get("casting",false) and not preview.walls:', '''   var user=sim.u[me]
   if preview.get("casting",false) and user.lineage==Roster.Race.DWARF and user.spell.get("action",-1) in [0,1]:
    var reach=(sim.Wizard.HEAL_RADIUS if user.spell.action==0 else sim.Wizard.RADIUS)[user.lineage]+user.spell.rad
    for center in sim.Wizard.Resonance.anchors(sim,user,preview.q,reach):
     field(index,center,sim.Wizard.Resonance.AURA,sim.Wizard.Resonance.STONE,.5,true)
     index+=1
   if preview.walls and user.lineage==Roster.Race.ORC:
    field(index,preview.q,sim.Wizard.Resonance.EYE,sim.Wizard.Resonance.BOLT,.65,true)
    index+=1
   if preview.get("casting",false) and not preview.walls:'''))
change('hud_art',(' elif j==0: help+=" Double healing on other heroes."', ''' elif mage.lineage==Roster.Race.DWARF:
  help=["Heal 45 HP, doubled on other heroes. Shield for 1.5s. Each rune hit extends the ward by 5 m.",
   "Deal 75 and slow for 3s. Targets inside the blast within 5 m of an activated rune are stunned for 1.5s.",
   "Call a 300 HP golem on clear ground. It carries your rune into battle for 16s.",
   "Build a V of rune walls for 12s. Aim Q or E at the sections to activate them."][j]
 else:
  help=["Heal 50 HP, doubled on other heroes. Jump to two injured allies for 40 each. Haste all for 3s.",
   "Deal 85, drain up to 45 HP. Jump to two extra foes for 45 each. Each jump reaches 6 m.",
   "Awaken an unguarded tree for 18s. Aim Q or E within 6 m of it to get four jumps.",
   "Three 55 damage pulses every 1.5s within 4 m. Break all sections to end the storm."][j]'''))
change('tutorial',('  if i==0: return ["Shift Q","Cast %s on yourself"%name,detail]', '''  if a.lineage==Roster.Race.DWARF and i==3:
   return ["R","Raise a Citadel on open ground","Hold right click to preview. Hit walls with Q to spread healing or E to stun."]
  if a.lineage==Roster.Race.ORC and i==3:
   return ["R","Trap a group in Thunder Cage","Hold right click to preview. Block the escape route and aim E into the storm."]
  if i==0: return ["Shift Q","Cast %s on yourself"%name,detail]'''))
change('impacts',('    emit(trails,trace_pose(start,end),e[2],int(breath),.42 if breath else .14)', '''    var bolt=e[2]==Wizard.Resonance.BOLT
    emit(trails,trace_pose(start,end),e[2],2 if bolt else int(breath),.29 if bolt else (.42 if breath else .14))'''))
change('tracer.gdshader',(' float width=flame>.5?', ' float width=flame>1.5?1.1:flame>.5?'),(' if(flame>.5){',''' if(flame>1.5){
  float u=UV.y*14.;
  float key=seed*53.+floor(age*5.);
  vec2 knots=fract(sin(vec2(floor(u),floor(u)+1.)+key)*4375.1)-.5;
  float delta=mix(knots.x,knots.y,fract(u))*sin(UV.y*3.14159);
  d=abs(UV.x*2.-1.+delta);
  ALBEDO=mix(COLOR.rgb,vec3(.87,.96,1.),exp(-d*18.));
  ALPHA=(exp(-d*26.)+.42*exp(-d*6.))*(1.-age*age);
 }else if(flame>.5){'''))
change('playtest/controller',('  if m.Wizard.afflicted(a):','  if m.Wizard.afflicted(m,a):'),('   var point=m.Wizard.aim(m,a,enemy.p)','''   var point=m.Wizard.aim(m,a,enemy.p)
   if a.lineage==m.Roster.Race.DWARF: point=m.Wizard.aim(m,a,point+a.p.direction_to(point)*3.)'''))
