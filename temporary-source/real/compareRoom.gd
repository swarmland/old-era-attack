extends SceneTree
func _initialize():
 var before=load("res://.tmp/real/final346/formation.gd").new()
 var after=preload("res://formation.gd").new()
 seed(676)
 var worst=0.
 var tests=0
 for trial in 25:
  var troops=[]
  var centre=Vector2(randf_range(-170.,170.),randf_range(-170.,170.))
  for i in 32:
   troops.append({p=centre+Vector2(randf_range(-6.,6.),randf_range(-6.,6.)),k="cavalry",hp=100.,t=1})
  for model in [before,after]:
   model.index_saddles(troops,1,null,[{summit={p=centre}}])
  for b in troops:
   var heroes=[b.p+Vector2(randf_range(-2.,2.),randf_range(-2.,2.))]
   for j in 8:
    var forward=Vector2.from_angle(randf_range(-PI,PI))
    for turn in [-1.,0.,.5,1.]:
     var old=before.file_room(b.p,forward,j!=0,heroes)
     if turn>=0.: old+=before.turning_room(b.p,forward,turn)
     var current=after.file_room(b.p,forward,j!=0,heroes,turn)
     worst=maxf(worst,current.distance_to(old))
     tests+=1
 print(tests," spacing vectors, maximum difference in metres ",worst)
 quit(0 if worst<.00001 else 1)
