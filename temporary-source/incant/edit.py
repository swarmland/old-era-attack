from pathlib import Path
def read(k):return Path(k+'.gd').read_text()
def save(k,s):Path(k+'.gd').write_text(s)
def cut(s,a,b,new=''):return s[:s.index(a)]+new+s[s.index(b,s.index(a)):]
s=read('wizard').replace('const COST=20','''# Server seconds. E's warning and its cast run on the same clock.
const CAST_SECONDS=[.55,.65,1.15,.90]
const SHIFT_SECONDS=[.55,.35,.40,.60]
const COST=20''').replace('refund_until=0.','refund_until=0.,spell={}')
s=cut(s,'static func alternate',' var radius=SHIFT_RADIUS', '''static func progress(spell,clock):
 return clampf(1.-(spell.ends-clock)/spell.duration,0.,1.)

static func begin(sim,a,action,p):
 var shifted=action>=Cmd.FROST
 var slot=action-Cmd.FROST+1 if shifted else action
 if a.hp<=0 or a.blind>0 or a.cd[slot]>0 or a.spell: return
 if a.mana<COST: return sim.note(a,"Need 20 mana")
 var q=a.p if action==Cmd.FROST else aim(sim,a,p)
 var seconds=SHIFT_SECONDS[slot] if shifted else CAST_SECONDS[slot]
 var spell={action=action,slot=slot,q=q,duration=seconds,ends=sim.clock+seconds,rad=a.items.count("Blast")*Cmd.BLAST_RADIUS}
 if action==Cmd.THIRD:
  var site=summon_site(sim,a,q)
  if not site: return sim.note(a,"Choose open ground" if a.lineage==Roster.Race.DWARF else "Aim near an unguarded tree within 18 m")
  spell.tree=site.get("id",-1)
  spell.q=site.p
 if action==Cmd.ULTIMATE and not layout(sim,a,q).any(func(part): return part.free):
  return sim.note(a,"No open ground for a wall")
 sim.interrupt(a)
 a.spell=spell
 if q!=a.p: a.face=atan2(q.x-a.p.x,q.y-a.p.y)
 if action==Cmd.SECONDARY:
  sim.windup(a,q,RADIUS[a.lineage]+spell.rad,DAMAGE[a.lineage],seconds)
  sim.strikes.back().school=a.lineage

static func cancel(sim,a):
 if not a.spell: return
 if a.spell.action==Cmd.SECONDARY:
  for i in range(sim.strikes.size()-1,-1,-1):
   var strike=sim.strikes[i]
   if strike.source==a.id and strike.has("school"): sim.strikes.remove_at(i)
 a.spell={}

static func advance(sim,a):
 var spell=a.spell
 if not spell: return
 if a.hp<=0 or a.blind>0 or a.recall>0:
  cancel(sim,a)
  return
 if sim.clock+.00001<spell.ends: return
 a.spell={}
 var success=false
 if spell.action>=Cmd.FROST: success=release_alternate(sim,a,spell.action,spell.q)
 else: success=release(sim,a,spell)
 if success:
  a.mana-=COST
  a.cd[spell.slot]=TIMES[a.lineage][spell.slot]

static func release_alternate(sim,a,action,q):
 var slot=action-Cmd.FROST+1
''')
s=s.replace(' sim.interrupt(a)\n sim.fx(q,q,SHIFT_COLOR[slot],radius)\n a.mana-=COST\n a.cd[slot]=TIMES[a.lineage][slot]', ' sim.fx(q,q,SHIFT_COLOR[slot],radius)\n return true')
s=cut(s,'static func cast(sim,a,i,q,rad):','   if race!=Roster.Race.DWARF: site.hp=0','''static func release(sim,a,spell):
 var race=a.lineage
 var q=spell.q
 match spell.action:
  Cmd.PRIMARY: heal(sim,a,q,spell.rad)
  Cmd.SECONDARY: pass # The existing warning resolves once in Match.resolve_strikes.
  Cmd.THIRD:
   var site=summon_site(sim,a,q)
   if not site or site.get("id",-1)!=spell.tree: return sim.note(a,"Summon site unavailable")
''').replace('  3:\n   var count=0','  Cmd.ULTIMATE:\n   var count=0').replace(' a.mana-=COST\n a.cd[i]=TIMES[race][i]',' return true')
save('wizard',s)
save('commands',read('commands').replace('HOME_GUARD=55,','HOME_GUARD=55, CANCEL_CAST=56,').replace('if action>=FROST and action<=SHATTER:', 'if action==CANCEL_CAST or (action>=FROST and action<=SHATTER):'))
save('replication',read('replication').replace('VERSION=13','VERSION=14'))
s=read('match').replace('func resolve_strikes():\n','''func resolve_strikes():
 # Finish casts before resolving any pending area hits. A cancelled cast
 # removes its warning before it can deal damage, even on the final tick.
 for t in 2:
  var mage=u[Roster.slot(t,Roster.WIZARD)]
  if mage.spell: Wizard.advance(self,mage)
''').replace('  Rescue.die(self,b)','  if b.role==Roster.WIZARD: Wizard.cancel(self,b)\n  Rescue.die(self,b)').replace('   if flash: b.blind=3','   if flash:\n    b.blind=3\n    if b.k=="wizard": Wizard.cancel(self,b)')
s=s.replace('  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER:\n   if a.role==Roster.WIZARD: Wizard.alternate(self,a,action,p)','  Cmd.CANCEL_CAST:\n   if a.role==Roster.WIZARD: Wizard.cancel(self,a)\n   return\n  Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER:\n   if a.role==Roster.WIZARD: Wizard.begin(self,a,action,p)')
s=s.replace(' a.recall=RECALL_SECONDS',' if a.role==Roster.WIZARD: Wizard.cancel(self,a)\n a.recall=RECALL_SECONDS')
s=s.replace(' if a.role==Roster.KING: return\n if i<0 or i>3 or a.cd[i]>0 or a.blind>0: return',' if a.role==Roster.KING or i<0 or i>3: return\n if a.role==Roster.WIZARD: return Wizard.begin(self,a,i,p)\n if a.cd[i]>0 or a.blind>0: return').replace('var q = Wizard.aim(self,a,p) if a.role==2 else a.p+', 'var q = a.p+').replace('  2: return Wizard.cast(self,a,i,q,rad)\n','')
s=s.replace(' return channel(a,dt)',' if a.role==Roster.WIZARD and a.spell: return true\n return channel(a,dt)').replace('  heal_lowest_ally(a)\n var plan','  heal_lowest_ally(a)\n  if a.spell: return\n var plan').replace('   if enemy.hp<=0: return\n  if gap', '   if enemy.hp<=0 or (a.role==Roster.WIZARD and a.spell): return\n  if gap')
save('match',s)
save('bots',read('bots').replace('func handoff(sim,id,human):\n var a=sim.u[id]','func handoff(sim,id,human):\n var a=sim.u[id]\n if a.role==Roster.WIZARD: sim.Wizard.cancel(sim,a)'))
s=read('game').replace(' if e.keycode==KEY_SPACE: focus=sim.u[me].p\n\nfunc camera',' if e.keycode==KEY_SPACE:\n  if player_role==Roster.WIZARD: issue(Cmd.CANCEL_CAST)\n  else: focus=sim.u[me].p\n\nfunc camera')
s=s.replace(' var previous_wait=sim.u[me].wait',' var previous_wait=sim.u[me].wait\n var spell=sim.u[me].get("spell") if tutorial else null').replace('  tutorial.movement(hero,focus)','  if spell and not hero.spell: tutorial.released(hero,spell)\n  tutorial.movement(hero,focus)')
s=s.replace('  var q=sim.Wizard.aim(sim,caster,aim_point())','''  if caster.spell:
   var spell=caster.spell
   var sections=sim.Wizard.layout(sim,caster,spell.q,true) if spell.action==Cmd.ULTIMATE else []
   world.spell_preview={q=spell.q,walls=sections,site={},casting=true}
   return
  var q=sim.Wizard.aim(sim,caster,aim_point())''')
save('game',s)
s=read('tutorial').replace(' if i!=slot(a.role)', ' if a.role==Roster.WIZARD: return\n if i!=slot(a.role)').replace(' if step==SECOND and a.role==Roster.WIZARD and p!=a.p: return\n step+=1',''' step+=1

func released(a,spell):
 if spell.action!=slot(Roster.WIZARD) or a.cd[spell.slot]<=0: return
 if step==SECOND and spell.q!=a.p: return
 step+=1''').replace(' if role==Roster.WIZARD and a.mana<', ''' if role==Roster.WIZARD and a.spell:
  return ["Space","Finish casting","Watch the cast bar. Space cancels without spending mana."]
 if role==Roster.WIZARD and a.mana<''')
save('tutorial',s)
save('team_view',read('team_view').replace(' if seen and b.role==Roster.WARRIOR', ''' if seen and b.role==Roster.WIZARD and b.spell:
  unit.spell={ends=b.spell.ends,duration=b.spell.duration}
 if seen and b.role==Roster.WARRIOR'''))
save('gait',read('gait').replace(' # A new shot may interrupt', ''' if unit.k=="wizard" and unit.get("spell"):
  windup=1.
  strike=0.
  follow=0.
 # A new shot may interrupt'''))
