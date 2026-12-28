extends SceneTree
const Match=preload("res://match.gd")
func _initialize(): run.call_deferred()
func run():
 var failures=0
 var tests=0
 var m=Match.new()
 for a in m.u.values():
  if a.has("camp"): a.hp=0
 m.indexing=true
 for a in m.u.values():
  if m.solid(a) or a.k=="villager": m.index_unit(a)
 for t in 2:
  var king=m.Roster.king(t)
  m.humans[king]=true
  var workers=m.u.values().filter(func(a):return a.k=="villager" and a.t==t)
  for b in m.u.values():
   if b.k!="water" or not b.rich: continue
   tests+=1
   m.navigation.routes.clear()
   var ids=PackedInt32Array()
   for w in workers:
    w.p=w.home
    w.job=-1
    w.manual=false
    w.cargo=0
    ids.append(w.id)
    m.positions[m.body_index[w.id]]=w.p
   b.owner=-1
   m.crowns[t].fort.sites.clear()
   var begin=m.clock
   m.RTS.order(m,king,ids,m.RTS.WORK,b.p,b.id)
   for i in 10000:
    m.clock+=.05
    m.navigation.begin_turn()
    m.Vale.refresh(m,b)
    for w in workers:
     m.tick_unit(w,.05)
     m.positions[m.body_index[w.id]]=w.p
     var index=int(m.body_index[w.id]/m.RUN_SIZE)
     m.runs[index]=m.runs[index].expand(w.p)
    if i%20==0:
     m.Pop.update(m,t)
     if m.Pop.capacity(m,t)==60: break
   if m.Pop.capacity(m,t)!=60:
    failures+=1
    print("STUCK ",t," ",b.p," ",workers.map(func(a):return [a.p,a.job,a.p.distance_to(b.p)])," ",b.id)
   else: print("OK ",t," ",b.p," ",roundi(m.clock-begin))
 print("SUMMARY water crews ",tests," failed ",failures)
 quit(int(failures>0))
