p='game.gd'
s=open(p).read().replace('const Match =','const Snapshot=preload("res://snapshot.gd")\nconst TICK_SECONDS=1.0/20.0\nconst TICKS_PER_SNAPSHOT=2\nconst MAX_CATCH_UP_TICKS=4\nconst Match =')
i=s.index(' if mode!="join" or me<0 or length')
j=s.index(' if seq==0:',i)
s=s[:i]+''' if mode!="join" or me<0: return
 if not Snapshot.install(sim,Snapshot.decode(data,length),me,orders): return
'''+s[j:]
s=s.replace('var data = var_to_bytes([sim.u,sim.banks,sim.clock,sim.winner,pending,sim.notices,sim.humans,sim.shrine,sim.strikes,sim.feed,sim.crowns,sim.raid])','var data=Snapshot.encode(sim,pending)')
s=s.replace(' if mode=="host": pending.append_array(sim.effects.slice(first))',''' queue_effects(first)

func queue_effects(first:int):
 if mode=="host" and not peers.is_empty() and first<sim.effects.size():
  pending.append_array(sim.effects.slice(first))''')
i=s.index('func _process(dt):')
j=s.index('  acc+=',i)
k=s.index(' if sim.winner>=0:',j)
l=s.index(' if me>=0:\n  if me%4==1',k)
m=s.index(' world.preview_race=',l)
n=s.index(' world.spell_preview={}',m)
o=s.index(' if me>=0: world.adapt',n)
s=s[:i]+'''func step_match():
 var movement=input_dir().rotated(-yaw)
 var aim=-Basis.from_euler(Vector3(pitch,yaw,0)).z
 var fire=wants_fire()
 if mode=="join":
  controls.rpc_id(1,movement,aim,fire)
  return
 apply_controls(me,movement,aim,fire)
 var first=sim.effects.size()
 var previous_wait=sim.u[me].wait
 sim.tick(TICK_SECONDS)
 if tutorial:
  var hero=sim.u[me]
  tutorial.movement(hero,focus)
  if tutorial.step==Tutorial.SECOND and hero.role==1 and fire and hero.wait>previous_wait:
   tutorial.step=Tutorial.BACKUP
 queue_effects(first)
 seq+=1
 if mode=="host" and seq%TICKS_PER_SNAPSHOT==0: send_state()

func play_effects():
'''+''.join(t[1:] for t in s[l:m].splitlines(True)[1:])+'''
func preview_spell():
'''+s[n:o]+'\n'+s[i:j]+'''  acc+=minf(dt,TICK_SECONDS*MAX_CATCH_UP_TICKS)
  while acc>=TICK_SECONDS:
   acc-=TICK_SECONDS
   step_match()
'''+s[k:l]+''' if me>=0: play_effects()
'''+s[m:n]+''' preview_spell()
'''+s[o:]
open(p,'w').write(s)
p='match.gd'
s=open(p).read().replace(' if index==0: march[t]=p\n','').replace('var march = [Fort.point(1,Fort.KEEP),Fort.point(0,Fort.KEEP)]\n','').replace('else march[a.t]','else crowns[a.t].orders[0]')
open(p,'w').write(s)
