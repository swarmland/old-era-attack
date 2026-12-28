from pathlib import Path
def read(k): return Path(k+'.gd').read_text()
def save(k,s): Path(k+'.gd').write_text(s)
s=read('rts')
i=s.index('static func build(');j=s.index(' sim.banks[t][1]-=item.cost',i)
s=s[:i]+'''# Both the cursor preview and the authoritative order evaluate this read-only plan.
static func build_plan(sim,t,units,index,p):
 var workers=units.filter(func(b):return b.k=="villager")
 if units.is_empty() or (units.size()==1 and centre(units[0],t)):
  var worker=available_builder(sim,t,p)
  if worker: workers.append(worker)
 var item={kind="settlement",cost=WOOD,stone=STONE} if index==SETTLE else P.CATALOG[index]
 var error=""
 if workers.is_empty(): error="Select a villager to build"
 elif index==SETTLE:
  error=settlement_error(sim,t,p)
  if sim.banks[t][1]<WOOD or sim.banks[t][2]<STONE: error="Need 125 wood and 40 stone"
 else:
  error=P.prerequisite_error(sim,t,index)
  if error=="": error=P.placement_error(sim,t,index,p)
 return {item=item,workers=workers,error=error}

static func build(sim,king,units,index,p):
 var t=king.t
 if index<P.ARMORY or index>SETTLE: return false
 var plan=build_plan(sim,t,units,index,p)
 if plan.error!="":
  sim.note(king,plan.error)
  return false
 var item=plan.item
 var workers=plan.workers
'''+s[j:]
save('rts',s)
s=read('game').replace('  marker=.7\n\nfunc local_command','  marker=.7\n return true\n\nfunc local_command')
save('game',s)
s=read('rts_controls').replace('func place(g,p):\n var index','func place(g,p):\n prune(g)\n var index').replace('  g._unit_command(RTS.BUILD,p,-1,RTS.SETTLE if g.placement==NEW_TOWN else index)','  if not g._unit_command(RTS.BUILD,p,-1,RTS.SETTLE if g.placement==NEW_TOWN else index): return')
s=s.replace('  if b.k!="villager"','  if b.k!="villager"')
s=s.replace(' if b.has("directive"):', ' if b.has("directive"):')
s=s.replace('  if h.order_box(4).has_point(p): clear()','  if h.order_box(4).has_point(p):\n   clear()\n   g.placement=-1').replace('  match i:\n   0: g.placement=', '  g.placement=-1\n  match i:\n   0: g.placement=')
save('rts_controls',s)
s=read('hud')
i=s.index(' if game.placement==Cmd.SAIL:',s.index('func draw_targeting'));j=s.index(' if game.marker>0:',i)
s=s[:i]+' if r==Roster.KING: Field.Command.targeting(self,sim,a,cam)\n'+s[j:]
i=s.index('  var hint=""',s.index('func draw_action_bar'));j=s.index(' if focused(): return Field.belt',i)
s=s[:i]+'  return Field.Command.notice(self,sim,a)\n'+s[j:]
save('hud',s)
