from pathlib import Path
def read(k): return Path(k+'.gd').read_text()
def save(k,s): Path(k+'.gd').write_text(s)
s=read('field_hud').replace('const BANK=Rect2(16,16,302,30)','const Command=preload("res://rts_hud.gd")').replace('return BANK.has_point(p)','return Command.panel_at(h,p)')
i=s.index(' plate(h,BANK)');j=s.index(' plate(h,VILLAGE)',i)
s=s[:i]+' Command.bank(h,a,totals)\n'+s[j:]
s=s.replace(' h.KingHUD.command_panel(h,a,totals.army)',' h.KingHUD.command_panel(h,a,totals.army)\n Command.selection(h)')
save('field_hud',s)
s=read('game').replace('  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return true','  if e.button_index==1 and hud.focused() and hud.Field.Command.click(hud,e): return true\n  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return true',1)
s=s.replace(' squad_ui.groups.clear()',' squad_ui.groups.clear()\n squad_ui.last_worker=-1')
save('game',s)
s=read('hud').replace('working=[0,0,0,0],built','working=[0,0,0,0],free_workers=0,built')
i=s.index('  var task=sim.u.get(b.job)');j=s.index(' return totals',i)
s=s[:i]+'''  if not sim.RTS.controls(b,a.t): continue
  var duty=Field.Command.duty(sim,b)
  if duty==5: totals.farmers+=1
  elif duty==4: totals.free_workers+=1
  elif duty>=0: totals.working[duty]+=1
'''+s[j:]
save('hud',s)
s=read('rts_controls').replace('func next_worker(g):','''const Display=preload("res://rts_hud.gd")

func locate(g):
 if not ids.is_empty(): g.focus=g.sim.u[ids[0]].p

func select(g,chosen,center):
 clear()
 ids=chosen.duplicate()
 g.placement=-1
 prune(g)
 if center: locate(g)

func save_group(g,key):
 if ids.is_empty(): groups.erase(key)
 else: groups[key]=ids.duplicate()

func recall_group(g,key):
 if groups.has(key): select(g,groups[key],true)

func next_worker(g,idle_only=false):''').replace('  if not found: found=b','  if idle_only and Display.duty(g.sim,b)!=4: continue\n  if not found: found=b')
s=s.replace('  g.placement=-1\n\nfunc clear()', '  g.placement=-1\n elif idle_only: g.sim.note(g.sim.u[g.me],"All villagers busy")\n\nfunc clear()')
s=s.replace('func prune(g):\n for i in range(ids.size()-1,-1,-1):\n  var b=g.sim.u.get(ids[i])\n  if not RTS.controls(b,g.side) and not RTS.centre(b,g.side): ids.remove_at(i)','''func prune_list(g,list):
 for i in range(list.size()-1,-1,-1):
  var b=g.sim.u.get(list[i])
  if not RTS.controls(b,g.side) and not RTS.centre(b,g.side): list.remove_at(i)

func prune(g):
 prune_list(g,ids)
 for key in groups.keys():
  prune_list(g,groups[key])
  if groups[key].is_empty(): groups.erase(key)''')
s=s.replace('   groups[e.keycode]=ids.duplicate()','   save_group(g,e.keycode)')
i=s.index('   ids=groups.get(e.keycode');j=s.index('   return true',i);s=s[:i]+'   recall_group(g,e.keycode)\n'+s[j:]
s=s.replace('  next_worker(g)','  next_worker(g,e.shift_pressed)')
i=s.index('  var summary=Rect2');j=s.index(' var labels=',i)
s=s[:i]+'  Display.summary(h,names,task,detail)\n'+s[j:]
s=s.replace('   h.Field.order(h,r,labels[i],h.GOLD if h.hovered(r) else h.IVORY)\n   h.explain(r,labels[i]+"   "+keys[i],"Apply to the selection.")','''   var active=g.placement==[Cmd.GATHER if workers else Cmd.ADVANCE,-2,Cmd.FARM,NEW_TOWN,-2][i]
   h.Field.order(h,r,labels[i],h.GOLD if h.hovered(r) or active else h.IVORY)
   if active: h.draw_rect(r,h.GOLD,false,2.)
   h.explain(r,labels[i]+"   "+keys[i],Display.HELP[labels[i]])''')
save('rts_controls',s)
