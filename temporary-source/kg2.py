from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
s=Path('game.gd').read_text()
a=s.index('   var nearest=INF',s.index('func field_click'))
b=s.index('   return true',a)
change("game",('var army=0','const RTS=preload("res://rts.gd")\nvar selection=preload("res://rts_controls.gd").new()\nvar army=0'),(' army=0\n me=slot',' army=0\n selection.clear()\n selection.groups.clear()\n me=slot'),
('func local_command(id,i,p,path=PackedVector2Array()):','''@rpc("any_peer","reliable")
func squad(tick:int,ids:PackedInt32Array,verb:int,p:Vector2,target:int,index:int):
 var peer=multiplayer.get_remote_sender_id()
 if not accepts_input(peer,tick): return
 var slot=peers[peer]
 if streams[peer].allow_action(Roster.role(slot),Cmd.SQUAD,p,elapsed): local_units(slot,ids,verb,p,target,index)

func local_units(slot,ids,verb,p,target,index):
 var first=sim.effects.size()
 RTS.order(sim,slot,ids,verb,p,target,index)
 if not dedicated: queue_effects(first)

func unit_command(verb,p=Vector2.ZERO,target=-1,index=-1):
 if tutorial_paused() or stalled() or leaving or player_role!=Roster.KING: return
 p=sim.clamp_map(p)
 if mode=="join": squad.rpc_id(1,last_state_tick,selection.ids,verb,p,target,index)
 else: local_units(me,selection.ids,verb,p,target,index)
 if verb not in [RTS.AUTO,RTS.HOLD,RTS.TRAIN]:
  last_target=p
  marker=.7

func local_command(id,i,p,path=PackedVector2Array()):'''),
('   issue(placement,p)\n   placement=-1','   selection.place(self,p)'),
('   issue(Cmd.march(army,e.shift_pressed),p)\n   return true','   if selection.ids.size(): selection.context(self,p,e.shift_pressed)\n   else: issue(Cmd.march(army,e.shift_pressed),p)\n   return true'),
(s[a:b],'   selection.pick(self,e)\n'),
('elif e.button_index==2 and player_role==Roster.KING: issue(Cmd.GATHER_ONE,spring.p)','''elif e.button_index==2 and player_role==Roster.KING:
      if selection.ids.size(): selection.context(self,spring.p)
      else: issue(Cmd.GATHER_ONE,spring.p)'''),
('     if site: issue(Cmd.GATHER_ONE,site.p)','     if selection.ids.size(): selection.context(self,site.p if site else p,e.shift_pressed)\n     elif site: issue(Cmd.GATHER_ONE,site.p)'),
('func king_shortcut(e,atlas):','func king_shortcut(e,atlas):\n if selection.shortcut(self,e): return true'),
('  elif placement>=0: placement=-1','  elif placement>=0: placement=-1\n  elif player_role==Roster.KING and selection.ids.size(): selection.clear()'),
(' if pan_input(e) or map_input(e): return',' if player_role==Roster.KING and selection.input(self,e): return\n if pan_input(e) or map_input(e): return'),
('func set_map(open):','func set_map(open):\n selection.drag=false'))
change("king_hud",(' h.label(x+14,y+25,"ARMY"', ' if h.game.selection.draw(h): return\n h.label(x+14,y+25,"ARMY"'),('Return all groups and the King','Return all groups'),('Left-click inside to reposition the King.', 'Drag to select units. The King stays here.'))
change("hud",(' else: game.issue(Cmd.production(index))',' else: game.selection.train(game,index)'),
('  if army_bounds().has_point(p):','  if army_bounds().has_point(p):\n   if game.selection.click(self,p): return true'),
('  if r==3 and b.t==a.t and not b.has("royal") and b.job!=-2 and K.group(b.k)>0 and game.army in [0,K.group(b.k)]:','  if r==3 and game.selection.ids.has(b.id):'),
('  elif b.k=="farm" and b.t==a.t and r==3:', '''  elif b.k=="foundation" and b.t==a.t and r==3:
   label(q.x,q.y-16,"%s  %d%%"%[b.blueprint.capitalize(),b.progress*100],14,GOLD,bold,true)
   bar(q.x-42,q.y-10,84,4,b.progress,GOLD)
  elif b.k=="settlement" and b.t==a.t and r==3:
   label(q.x,q.y-16,"Settlement",14,GOLD,bold,true)
  elif b.k=="farm" and b.t==a.t and r==3:'''),
('  var radius=Production.radius(sim,index)*bottom/game.zoom','  var settle=game.placement==game.selection.NEW_TOWN\n  var radius=(3. if settle else Production.radius(sim,index))*bottom/game.zoom'),
('  var error=Production.placement_error(sim,a.t,index,where)','  var error=sim.RTS.settlement_error(sim,a.t,where) if settle else Production.placement_error(sim,a.t,index,where)'),
('   hint="Place building"','   hint="Settle   ·   125 wood + 40 stone" if game.placement==game.selection.NEW_TOWN else "Place building"'))
p=Path("hud.gd")
s=p.read_text()
a=s.index('   for j in 4:',s.index('if game.selection.click'))
b=s.index('  if city_bounds()',a)
block=s[a:b]
import re
with open("king_hud.gd","a") as f:
 f.write('\nstatic func group_click(h,p):\n var game=h.game\n var Cmd=game.Cmd\n'+re.sub(r'(?m)^  ','',re.sub(r'\b(squad_box|order_box|order_action)\(',r'h.\1(',block)))
p.write_text(s[:a]+'   KingHUD.group_click(self,p)\n'+s[b:])
change("tactical_map",('b.t==a.t and game.army>0 and b.job!=-2 and sim.Kingdoms.group(b.k)==game.army','game.selection.ids.has(b.id)'))
