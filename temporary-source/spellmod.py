from pathlib import Path
def change(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('commands',('RESCUE=16,','RESCUE=16,\n FROST=17, PURIFY=18, SHATTER=19,'),(' if action==RESCUE:', ' if action>=FROST and action<=SHATTER: return role==Roster.WIZARD\n if action==RESCUE:'))
change('wizard',('const Roster=', 'const Cmd=preload("res://commands.gd")\nconst Roster='),('const REACH=18.', '''const REACH=18.
# Alternate spells occupy the same four cooldowns as the lineage kit.
const SHIFT_NAMES=["Self heal","Frost pulse","Purify","Shatter"]
const SHIFT_HELP=[
 "Center your healing spell on yourself.",
 "Deal 45 damage around you and slow enemy troops and heroes by 40% for 2s.",
 "Clear blindness, slows and Sunmark from allies in the circle.",
 "Break conjured wall sections in the circle, including your own."]
const SHIFT_RADIUS=[0.,6.,5.,5.]
const SHIFT_COLOR=[Color.AQUAMARINE,Color("7cdaff"),Color("76ffbd"),Color("ffb369")]

static func afflicted(sim,b):
 return b.blind>0 or b.get("slow_until",0.)>sim.clock or b.get("mark_end",0.)>sim.clock

static func alternate(sim,a,action,p):
 var slot=action-Cmd.FROST+1
 if a.blind>0 or a.cd[slot]>0: return
 if a.mana<COST: return sim.note(a,"Need 20 mana")
 var q=a.p if action==Cmd.FROST else aim(sim,a,p)
 var radius=SHIFT_RADIUS[slot]
 var hit=false
 for b in sim.u.values():
  if not sim.active(b) or b.p.distance_squared_to(q)>radius*radius: continue
  match action:
   Cmd.FROST:
    if b.t==a.t or b.t==2 or sim.solid(b): continue
    b.slow_until=maxf(b.get("slow_until",0.),sim.clock+2.)
    sim.hurt(a,b,45)
   Cmd.PURIFY:
    if b.t!=a.t or sim.solid(b) or not afflicted(sim,b): continue
    b.blind=0.
    b.slow_until=0.
    b.mark_end=0.
    sim.helped(a,b)
   Cmd.SHATTER:
    if b.k!="wall" or not b.has("summoner") or not sim.seen(b.p,a.t): continue
    b.hp=0
  hit=true
 if not hit:
  return sim.note(a,["","No enemies within 6 m","No afflicted allies","Aim at a conjured wall"][slot])
 sim.interrupt(a)
 sim.fx(q,q,SHIFT_COLOR[slot],radius)
 a.mana-=COST
 a.cd[slot]=TIMES[a.lineage][slot]

static func bot_response(sim,a,enemy,gap):
 if a.mana<2*COST: return
 if a.cd[2]<=0:
  for id in Roster.members(a.t):
   var ally=sim.u[id]
   if ally.hp>0 and afflicted(sim,ally) and a.p.distance_to(ally.p)<=REACH:
    sim.command(a.id,Cmd.PURIFY,ally.p)
    return
 if enemy.k=="wall" and enemy.has("summoner") and a.cd[3]<=0 and gap<REACH:
  sim.command(a.id,Cmd.SHATTER,enemy.p)
 elif a.hp<a.cap*.4 and gap<4 and enemy.t!=2 and not sim.solid(enemy) and a.cd[1]<=0:
  sim.command(a.id,Cmd.FROST,a.p)
'''))
change('match',('  Cmd.RESCUE: return Rescue.toggle(self,a)','''  Cmd.RESCUE: return Rescue.toggle(self,a)
  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER:
   if a.role==Roster.WIZARD: Wizard.alternate(self,a,action,p)
   return'''),('  if a.cd[2]<=0 and a.mana>=3*Wizard.COST','''  Wizard.bot_response(self,a,enemy,gap)
  if a.cd[2]<=0 and a.mana>=3*Wizard.COST'''))
change('game',('  if i==0 and e.shift_pressed and player_role==Roster.WIZARD: issue(0,sim.u[me].p)','''  if i>=0 and e.shift_pressed and player_role==Roster.WIZARD:
   if i==0: issue(0,sim.u[me].p)
   else: issue(Cmd.FROST+i-1)'''),('  var walls=sim.Wizard.layout(sim,caster,q,true)', '''  if Input.is_key_pressed(KEY_SHIFT):
   world.spell_preview={q=q,walls=[],site={},shift=true}
   return
  var walls=sim.Wizard.layout(sim,caster,q,true)'''))
change('world',('   if preview.walls:', '''   if preview.get("shift",false):
    for slot in [1,2]:
     field(index,sim.u[me].p if slot==1 else preview.q,sim.Wizard.SHIFT_RADIUS[slot],sim.Wizard.SHIFT_COLOR[slot],.32,true)
     index+=1
   elif preview.walls:'''))
