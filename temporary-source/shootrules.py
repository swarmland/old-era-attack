s=open('.tmp/preshooter/match.gd').read().replace('const Kingdoms=', 'const Shooter=preload("res://shooter.gd")\nconst Kingdoms=')
s=s.replace(' u[serial]=a',' if k=="shooter": Shooter.setup(a)\n u[serial]=a')
s=s.replace('func seen(p,t):','''func sight_radius(b):
 if b.k=="shooter": return 55 if b.scope else 38
 return 25 if b.k=="scout" else 18

func seen(p,t):''').replace('pow(38 if b.k=="shooter" else (25 if b.k=="scout" else 18),2)','pow(sight_radius(b),2)')
s=s.replace(' b.hp=maxf(0,b.hp-d*(.32 if b.shield>0 else 1))',''' if b.get("mark_end",0.)>clock and b.mark_team==a.t: d*=1.2
 d*=.32 if b.shield>0 else 1.
 if b.k=="shooter" and b.barrier_until>clock:
  var absorbed=minf(d,b.barrier)
  b.barrier-=absorbed
  d-=absorbed
 b.hp=maxf(0,b.hp-d)''')
s=s.replace('  b.scope=false','  b.scope=false\n  b.mark_end=0.\n  if b.k=="shooter": Shooter.clear_streak(b)')
s=s.replace(' if i in [8,9] and a.role',' if i==8 and a.role==1: return Shooter.buy_prism(self,a)\n if i in [8,9] and a.role')
s=s.replace('    3: a.boost=3','    3: return Shooter.activate(self,a,p)')
s=s.replace('  hurt(a,target,(73', '  var before=target.hp\n  hurt(a,target,(73').replace('  note(a,"CRITICAL" if head else "HIT")','  Shooter.impact(self,a,target,before,head)')
s=s.replace(' resolve_strikes()',' for slot in [1,5]: Shooter.tick(self,u[slot])\n resolve_strikes()')
s=s.replace('    if a.role==1 and gap<16: command(a.id,0,enemy.p)','''    if a.role==1:
     if gap<16: command(a.id,0,enemy.p)
     if a.cd[3]<=0 and gap<12 and a.hp<a.cap*.65:
      command(a.id,3,a.p+(a.p-enemy.p).normalized()*7.)''')
s=s.replace('    hurt(a,enemy,s[3]', '    var before=enemy.hp\n    hurt(a,enemy,s[3]').replace('    a.wait=s[4] if a.k', '    if a.k=="shooter" and before>0: Shooter.impact(self,a,enemy,before,false)\n    a.wait=s[4] if a.k')
s=s.replace('["Grenade","Flash","Scope","Sprint"]','["Grenade","Flash","Scope","Power"]')
open('match.gd','w').write(s)
s=open('.tmp/preshooter/game.gd').read().replace('var race=0','var race=0\nvar shooter_race=0\nvar last_hit=0')
s=s.replace('request_slot.rpc_id(1,pick+side*4,alt,race)','request_slot.rpc_id(1,pick+side*4,alt,shooter_race if pick==1 else race)')
s=s.replace(' if pick==3:\n  sim.claim_crown',' if pick==1: sim.Shooter.claim(sim.u[side*4+1],shooter_race)\n if pick==3:\n  sim.claim_crown')
s=s.replace(' me=slot\n',' me=slot\n last_hit=0\n')
s=s.replace(' if slot%4==3: sim.claim_crown',''' if slot%4==1:
  var a=sim.u[slot]
  if not sim.Shooter.claim(a,choice) and a.lineage!=choice:
   sim.note(a,"Inherited "+sim.Shooter.TITLES[a.lineage]+" Shooter")
 if slot%4==3: sim.claim_crown''')
s=s.replace(' sim.humans.erase(peers[peer])',''' var a=sim.u[peers[peer]]
  a.move=Vector2.ZERO
  a.fire=false
  a.scope=false
  sim.humans.erase(peers[peer])''')
s=s.replace('   var aim = -world.cam.global_basis.z','   var aim = -Basis.from_euler(Vector3(pitch,yaw,0)).z')
s=s.replace('  for effect in sim.effects:', '''  if me%4==1 and sim.u[me].hit_seq!=last_hit:
   var a=sim.u[me]
   last_hit=a.hit_seq
   if a.hit_until>sim.clock: sound.cue(3 if a.critical or a.finish else 2,-16)
  for effect in sim.effects:''')
open('game.gd','w').write(s)
