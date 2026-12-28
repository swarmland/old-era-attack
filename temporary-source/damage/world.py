exec(open('.tmp/damage/first.py').read().split("edit('game'")[0])
edit('world',
 ('var models = {}','''var models = {}
var departures=[]
var last_match=0'''),
 ('func render(sim,me,dt):','''# Bodies outside the rescue system are cosmetic only. Retain an already
# rendered rig only when a visible death burst confirms its disappearance.
func retire_models(sim,menu):
 var changed=last_match!=sim.get_instance_id()
 last_match=sim.get_instance_id()
 for i in range(departures.size()-1,-1,-1):
  var entry=departures[i]
  var age=sim.clock-entry.at
  if menu or changed or age>=1.65 or not in_sight(entry.node.last_site):
   entry.node.queue_free()
   departures.remove_at(i)
   continue
  entry.node.fall(entry.id,age)
  entry.node.position.y=entry.floor_y-.64*smoothstep(1.14,1.65,age)
 var deaths=[]
 if not menu and not changed:
  for effect in sim.effects:
   if effect[2]==Color("ff754a") and in_sight(effect[0]): deaths.append(effect[0])
 for id in models.keys():
  var b=sim.u.get(id)
  if b and (deaths.is_empty() or b.hp>0 or (id<Roster.SIZE and b.t==sight_team)): continue
  var n=models[id]
  if not deaths.is_empty() and n is Gait and n.visible and n.champion_rig and not n.champion_rig.steed:
   if departures.size()<[3,6,10,16][detail] and n.last_site in deaths:
    n.fall(id,0.)
    departures.append({node=n,id=id,at=sim.clock,floor_y=n.position.y})
    models.erase(id)
    continue
  if not b:
   n.queue_free()
   models.erase(id)

func render(sim,me,dt):'''),
 (''' for id in models.keys():
  if not sim.u.has(id):
   models[id].queue_free()
   models.erase(id)''',''' retire_models(sim,menu)'''),
 ('''   n.visible=not b.has("carrier")
   n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
   n.rotation=Vector3(PI*.5,0.,0.)
   if n is Gait: n.pose(b,Vector3.ZERO,dt,null)
   else: n.material_overlay=null
   if n.has_meta("martial"): n.get_meta("martial").update(n,b,sim.clock)''','''   n.visible=not b.has("carrier") and not (b.id==me and role==Roster.SHOOTER and not eagle)
   if n is Gait and n.champion_rig:
    n.position=pos(b.p)
    n.rotation=Vector3(0,b.face,0)
    n.fall(b.id,b.respawn_time-b.respawn+damage.between)
   else:
    n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
    n.rotation=Vector3(PI*.5,0.,0.)'''),
 ('   var footfall=n.pose','   n.last_site=b.p\n   var footfall=n.pose'),
 ('''   passenger.rotation=Vector3(0.,yaw,-PI*.5)
   passenger.position=helper.position+Vector3(-1.16,1.87,-.46).rotated(Vector3.UP,yaw)''','''   if passenger is Gait and passenger.collapse:
    passenger.fall(id,1.)
    passenger.rotation=Vector3(0.,yaw+PI*.5,0.)
    passenger.position=helper.position+Vector3(0.,1.55,-.46).rotated(Vector3.UP,yaw)
   else:
    passenger.rotation=Vector3(0.,yaw,-PI*.5)
    passenger.position=helper.position+Vector3(-1.16,1.87,-.46).rotated(Vector3.UP,yaw)'''),
 ('flash.albedo_color=Color("ffb78966")','flash.albedo_color=Color("ffb78938")'))
