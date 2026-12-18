extends RefCounted
const Cmd=preload("res://sim/commands.gd")
const Roster=preload("res://sim/roster.gd")
const PRICE=120
const DURATION=45.
const COOLDOWN=120.
const NAMES=["Ember","Oak","Gale"]
const BONUS=["+10%","−12%","+15%"]
const DESCRIPTION=["Damage to enemy units","Damage taken","Travel speed"]
const COLORS=[Color("ff985f"),Color("ff7484"),Color("77d9ff")]

static func unlocked(a):
 return a.has("tonic_ready") and a.items.size()==Cmd.ITEM_LIMIT

static func active(a,clock):
 return a.get("tonic",-1) if a.get("tonic_until",0.)>clock else -1

static func buy(sim,a,action):
 if a.role==Roster.KING or a.hp<=0 or not unlocked(a) or sim.clock<a.tonic_ready: return
 if a.gold<PRICE: return sim.note(a,"Need %d gold"%PRICE)
 a.gold-=PRICE
 a.tonic=action-Cmd.EMBER_TONIC
 a.tonic_until=sim.clock+DURATION
 a.tonic_ready=sim.clock+COOLDOWN
 sim.note(a,"%s tonic   ·   %ds"%[NAMES[a.tonic],int(DURATION)])
 sim.fx(a.p,a.p,COLORS[a.tonic],1.5)

static func damage(sim,a,b):
 var factor=1.
 if a.id<Roster.SIZE and active(a,sim.clock)==0 and not sim.solid(b): factor*=1.10
 if b.id<Roster.SIZE and active(b,sim.clock)==1: factor*=.88
 return factor

static func draw(h,a):
 var now=h.game.sim.clock
 var current=active(a,now)
 var cooldown=maxi(0,ceili(a.tonic_ready-now))
 var ready=cooldown==0 and a.gold>=PRICE
 for i in 3:
  var rect=Rect2(29+i*80,119,76,89)
  var center=rect.get_center()
  var x=center.x
  var tint=COLORS[i] if ready or i==current else h.FAINT
  var key=str(i+(5 if a.role==Roster.SHOOTER else 1))
  h.gradient(rect,Color(tint,.17),Color(tint,.02))
  h.draw_rect(rect,Color(tint,.6),false)
  h.label(x-32,135,key,13,h.IVORY,h.bold)
  h.glyph(["power","heart","flag"][i],x,138,tint,1.)
  h.label(x,165,["Power","Guard","Speed"][i],14,h.IVORY,h.bold,true)
  h.label(x,182,BONUS[i],14,tint,h.bold,true)
  if cooldown:
   var remaining=ceili(a.tonic_until-now) if i==current else cooldown
   h.label(x,200,"%ds"%remaining,14,tint,h.bold,true)
  else:
   h.atlas.resource(Vector2(x-17,195),0,.8)
   h.label(x+8,200,str(PRICE),14,h.GOLD if ready else h.FAINT,h.bold,true)
  var hint="%s %s for %ds. All tonics share a %ds cooldown."%[DESCRIPTION[i],BONUS[i],int(DURATION),int(COOLDOWN)]
  h.explain(rect,NAMES[i]+" tonic   ·   "+key,hint)
