exec(open('.tmp/rescue/edit.py').read().split("edit('commands'")[0])
edit('hud',('const LobbyHUD=', 'const RescueHUD=preload("res://rescue_hud.gd")\nconst LobbyHUD='),(' draw_world_labels(sim,a)\n',' draw_world_labels(sim,a)\n RescueHUD.draw(self,sim,a)\n'),('  label(x+123,y+48,"Returning to the castle",26,IVORY,title)','  label(x+123,y+41,"Rescue underway" if a.has("carrier") else "Returning to the shrine",24,IVORY,title)\n  label(x+123,y+68,RescueHUD.status(self,sim,a),15,tint_respawn,bold)'),('  label(x+123,y+80,briefing,16,GOLD,bold)','  label(x+123,y+94,briefing,15,GOLD,bold)'),('  if b.recall>0 or sim.Bots.rally_order(sim,b): glyph','  if b.has("carrier"): RescueHUD.emblem(self,Vector2(x+95,y+11),8,RescueHUD.LIGHT)\n  elif b.recall>0 or sim.Bots.rally_order(sim,b): glyph'))
edit('tactical_map',(' rally_flags(a)\n',' rally_flags(a)\n if not expanded or not water_view: hud.RescueHUD.map_icons(self,a)\n'))
edit('world',('  var team=sim.u[me].t\n  for order','''  var team=sim.u[me].t
  var altar=sim.Rescue.shrine(team)
  var carrying=sim.Rescue.carried(sim,sim.u[me])!=null
  field(index,altar,sim.Rescue.RADIUS,sim.Rescue.LIGHT,.9 if carrying else .12,true)
  index+=1
  for id in Roster.heroes(team):
   var body=sim.u[id]
   if sim.Rescue.fallen(body) and not body.has("carrier"):
    field(index,body.p,1.6,Color("ffca66"),body.respawn/body.respawn_time,true)
    index+=1
  for order'''),('  var shown=b.hp>0','''  if b.id<Roster.SIZE and not menu and b.t==t and sim.Rescue.fallen(b):
   # Lay the actual character mesh across the recovery ring. Hide it
   # during transport, when the map and squad badge track the carrier.
   n.visible=not b.has("carrier")
   n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
   n.rotation=Vector3(PI*.5,0.,0.)
   continue
  if b.id<Roster.SIZE and n.rotation.x!=0.: n.rotation=Vector3(0,b.face,0)
  var shown=b.hp>0'''))
edit('snapshot',(' for id in Roster.SIZE:\n  var hero=units.get(id)',' var carriers={}\n for id in Roster.SIZE:\n  var hero=units.get(id)'),('  if Roster.allies(slot,id):\n   if not hero.get("cd")','''  if hero.has("carrier"):
   var helper=hero.carrier
   if not helper is int or not Roster.valid(helper) or not Roster.allies(id,helper) or carriers.has(helper): return false
   if Roster.role(helper)==Roster.KING or hero.role==Roster.KING or hero.hp>0 or units[helper].hp<=0: return false
   carriers[helper]=true
  if Roster.allies(slot,id):
   if not number(hero.get("respawn")): return false
   if hero.respawn>0 and (not number(hero.get("respawn_time")) or hero.respawn_time<=0): return false
   if not hero.get("cd")'''))
