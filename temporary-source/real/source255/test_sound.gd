extends SceneTree
const Sound=preload("res://sound.gd")
const Sight=preload("res://sight.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 run.call_deferred()

func run():
 var bank=Sound.new()
 root.add_child(bank)
 bank.enabled=true
 for name in bank.CUES:
  var sample=bank.samples[name]
  check(sample and not sample.loop and sample.get_length()>.05,"Decodes one-shot "+name)
 for family in ["bolt","clash","step","road","wade","hoof","clop"]:
  var last=bank.variant(family)
  var ok=true
  for i in 20:
   var key=bank.variant(family)
   ok=ok and last!=key and bank.samples.has(key)
   last=key
  check(ok,"No immediate repeat for "+family)
 var p=Vector2.ZERO
 var sight=Sight.new()
 sight.observers.append(p)
 sight.radii.append(35.*35.)
 sight.cells[Vector2i.ZERO]=[0]
 var trace=[p,Vector2.RIGHT,Color.YELLOW,0.]
 var hidden=[p,Vector2.LEFT*40,Color.CYAN,0.]
 var impacts=[trace,[p,p,Color.GOLD,2.],[p,p,Color.ORANGE,5.],[p,p,Color.AQUAMARINE,4.],
  [p,p,Color("83e5ff"),.6],[p,p,Color("ae7aff"),4.],[p,p,Color("ff652a"),7.],
  [p,p,Color("ff652a"),2.],[p,p,Color("ffc560"),0.],[p,p,Color("be94ff"),0.]]
 check(bank.nearby([hidden],sight,p,0.).is_empty(),"Unseen endpoint stays silent")
 check(bank.nearby([trace],sight,Vector2.RIGHT*40,0.).is_empty(),"Distant attack stays silent")
 var right=[Vector2.RIGHT*5.,Vector2.RIGHT*6.,Color.YELLOW,0.]
 bank.battle([right],sight,p)
 var voice=bank.voices[bank.LOCAL]
 var center=bank.get_viewport().get_visible_rect().size*.5
 check(voice.position.x>center.x,"East pans right from north-facing camera")
 bank.reset()
 bank.battle([right],sight,p,Vector2.LEFT)
 check(voice.position.x<center.x,"Reversing the camera reverses the stereo bearing")
 bank.reset()
 var horse=bank.voices.back()
 var boots=bank.voices[bank.TOTAL-2]
 var crowd=PackedVector2Array()
 crowd.resize(150)
 crowd.fill(Vector2(8.,2.))
 crowd.append(Vector2(4.,1.))
 var hidden_steps=PackedVector2Array([Vector2(-1.,1.),Vector2(20.,0.)])
 bank.march(hidden_steps,true,sight,p,Vector2.RIGHT)
 check(not horse.playing,"Distant or unseen cavalry stays silent")
 bank.march(crowd,true,sight,p,Vector2.RIGHT)
 var bearing=horse.position.x
 check(horse.playing and bearing>center.x and bank.voices.filter(func(v): return v.playing).size()==1,"Mounted ranks share one spatial voice")
 var gait=bank.footing(crowd[-1],true)
 check(horse.stream==bank.samples[gait+str(bank.variants[gait])],"The nearest animated contact selects the hoof surface")
 bank.march(crowd,true,sight,p,Vector2.LEFT)
 check(horse.position.x==bearing,"Simultaneous contacts preserve the first sound")
 bank.march(crowd,false,sight,p,Vector2.LEFT)
 check(boots.playing and boots.position.x<center.x,"Foot soldiers pan with the camera independently of hoofbeats")
 check(bank.footing(Vector2(-1.4,-6.),true)=="wade" and bank.footing(Vector2.ZERO,true)=="hoof","Water and grass replace the hard hoof sound")
 bank.battle(impacts,sight,p)
 check(not bank.march_slots.has(1) and bank.voices.filter(func(v): return v.playing).size()==8,"A full battle reclaims both movement voices")
 bank.next.clear()
 var combat=horse.stream
 bank.march(crowd,true,sight,p,Vector2.RIGHT)
 check(horse.stream==combat,"A passing rider cannot interrupt battle audio")
 bank.reset()
 var volley=[]
 volley.resize(150)
 volley.fill(trace)
 bank.battle(volley,sight,p)
 check(bank.voices.filter(func(v): return v.playing).size()==1,"150 simultaneous shots use one voice")
 check(bank.nearby(volley,sight,p,0.).is_empty(),"Cooldown suppresses repeat shots")
 bank.battle(impacts,sight,p)
 check(bank.voices.filter(func(v): return v.playing).size()==8,"Combat voices stay bounded")
 bank.cue("level")
 for i in 8: bank.cue("hit")
 check(bank.voices[bank.LOCAL-1].stream==bank.samples.level,"Rewards survive combat and hit feedback")
 bank.muted=true
 bank.battle(impacts,sight,p)
 check(bank.voices.all(func(v): return not v.playing),"Mute silences current and future voices")
 bank.muted=false
 bank.reset()
 var hero={hp=100,role=1,p=p,weapon=0,loading=0.,prone=false,lift=0.,duck=0.}
 bank.movement(hero)
 hero.p=Vector2.RIGHT*10
 bank.movement(hero)
 check(bank.voices.all(func(v): return not v.playing),"Teleports skip footsteps")
 hero.lift=.2
 bank.footstep(hero)
 hero.lift=0.
 hero.prone=true
 bank.footstep(hero)
 check(bank.voices.all(func(v): return not v.playing),"Airborne and prone motion stay quiet")
 hero.prone=false
 bank.footstep(hero)
 check(bank.voices.filter(func(v): return v.playing).size()==1,"Stride triggers a footstep")
 for key in ["wade","road"]:
  hero.p=Vector2(-1.4,-6.) if key=="wade" else Vector2(24.,15.*(1.-smoothstep(9.,69.,24.)))
  var channel=bank.voices[bank.cursor]
  bank.footstep(hero)
  check(channel.stream==bank.samples[key+str(bank.variants.get(key,-1))],"Footstep matches "+key)
 var last=bank.voices[bank.cursor]
 bank.footstep(hero)
 var next_step=bank.voices[bank.cursor]
 bank.footstep(hero)
 check(absf(last.volume_db-next_step.volume_db)>.8,"Alternating steps carry different accents")
 hero.loading=.8
 bank.movement(hero)
 check(bank.voices.any(func(v): return v.stream==bank.samples.reload),"Reload begins once")
 bank.muted=true
 await create_timer(.1).timeout
 bank.queue_free()
 await create_timer(.25).timeout
 quit(int(failures>0))
