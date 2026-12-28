extends SceneTree
const Reader=preload("res://.tmp/pov/reader.gd")
func _initialize():
 var m=preload("res://match.gd").new()
 var file=FileAccess.open("res://.tmp/pov/game.bin",FileAccess.READ)
 var f=0
 var status=-1
 var last_h=0.
 var medals=[0,0]
 var shoots=[0,0]
 var waits=[0.,0.]
 var first=[-1,-1]
 var max_ammo=[0,0]
 var low_ammo=[24,24]
 var last=0
 var last_spell=0
 var old=Vector2.ZERO
 while file.get_position()<file.get_length()-4:
  if f==24000: print("chapter 5 loaded")
  var p=file.get_var()
  if not p or not Reader.install(m,4,f,p):
   push_error("bad frame "+str(f))
   break
  if f%6000==0:
   print("anchor ",f," ",p[0]," ",m.clock)
  if m.u[2].p!=old:
   if f-last>200: print("immobile ",last*.1," to ",f*.1," ",old)
   old=m.u[2].p
   last=f
  for t in 2:
   var a=m.u[t*4+1]
   if a.wait>waits[t]+.01:
    if first[t]==-1: first[t]=m.clock
    shoots[t]+=1
   waits[t]=a.wait
   low_ammo[t]=mini(low_ammo[t],a.ammo[0])
   max_ammo[t]=maxi(max_ammo[t],a.ammo[0])
   if a.shot_at>0: medals[t]+=1
  if m.raid.owner!=status:
   status=m.raid.owner
   print("DRAGON ",m.clock," ",status)
  if m.winner!=-1:
   print("victory ",m.winner," t ",m.clock," frame ",f," keep ",m.u[m.crowns[1-m.winner].fort.keep].hp," king ",m.u[7-4*m.winner].hp)
  m.effects.clear()
  f+=1
 print("checked ",f," shoot timers ",shoots," first ",first," shot_at ",medals," ammo ",low_ammo," ",max_ammo)
 quit()
