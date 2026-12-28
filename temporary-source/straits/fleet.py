from pathlib import Path
p=Path('navy.gd')
s=p.read_text().replace('const CELL=3','const CELL=3\nconst REACH=12.').replace(' ship.aboard=0',' ship.aboard=0\n ship.heavy=false')
s=s.replace('func sail(ship,p,anchors):\n var cell=destination(p,anchors)\n var path=sea.get_point_path(Vector2i((ship.p/CELL).round()),cell)','''func passage(ship,cell):
 chart()
 return sea.get_point_path(Vector2i((ship.p/CELL).round()),cell)

func sail(ship,p,anchors):
 var path=passage(ship,destination(p,anchors))''')
i=s.index(' if before==0:')
j=s.index('  for i in range(3,12):',i)
s=s[:i]+''' if before==0:
  # A player-trained engine needs the whole deck. Reserve it before
  # loading infantry so the embarkation order never depends on unit IDs.
  for b in sim.u.values():
   if b.t!=ship.t or b.hp<=0 or b.has("royal") or b.job==-2 or b.life>=0.: continue
   if ship.p.distance_squared_to(b.p)>REACH*REACH: continue
   if b.k=="siege":
    hold.assign([b])
    break
   if hold.size()<BERTHS and b.k in ["soldier","archer","scout","cavalry"]: hold.append(b)
  for b in hold:
   sim.navigation.routes.erase(b.id)
   sim.u.erase(b.id)
 else:
''' +s[j:]
s=s.replace('  for i in range(3,12):','  for i in range(3,int(REACH)+1):').replace(' ship.aboard=hold.size()',' sync_manifest(ship,hold)').replace('func tick(sim,ship,dt):','''# Population counts people. Fleet UI counts deck space.
static func sync_manifest(ship,hold):
 ship.aboard=hold.size()
 ship.heavy=not hold.is_empty() and hold[0].k=="siege"

static func occupied_seats(ship):
 return BERTHS if ship.get("heavy",false) else ship.aboard

func tick(sim,ship,dt):''')
p.write_text(s)
p=Path('population.gd')
p.write_text(p.read_text().replace('sim.u[id].aboard=manifest.size()','sim.navy.sync_manifest(sim.u[id],manifest)'))
p=Path('fleet_hud.gd')
p.write_text(p.read_text().replace('Carries six soldiers, archers, scouts or cavalry.','Carries six troops or one trained siege engine. Siege boards first.').replace('loaded+=b.aboard','loaded+=Navy.occupied_seats(b)').replace('"%d/%d"%[b.aboard,Navy.BERTHS] if b.k=="transport"','("Siege" if b.get("heavy",false) else "%d/%d"%[b.aboard,Navy.BERTHS]) if b.k=="transport"'))
p=Path('tactical_map.gd')
s=p.read_text().replace('var hover_distance=INF','''var hover_distance=INF
var sail_key=Vector4i()
var passage=PackedVector2Array()
var sailing_metres=0.''')
s=s.replace(' var end=project(Vector2(navy.destination(game.sim.clamp_map(unproject(cursor))))*navy.CELL)',''' var ships=navy.fleet(game.sim,a.t)
 if ships.is_empty(): return
 var ship=ships[0]
 var from=Vector2i((ship.p/navy.CELL).round())
 var cell=navy.destination(game.sim.clamp_map(unproject(cursor)))
 var end=project(Vector2(cell)*navy.CELL)
 var key=Vector4i(from.x,from.y,cell.x,cell.y)
 if key!=sail_key:
  sail_key=key
  passage=navy.passage(ship,cell)
  sailing_metres=0.
  for i in range(1,passage.size()): sailing_metres+=passage[i-1].distance_to(passage[i])
 for i in range(1,passage.size()):
  var start=project(passage[i-1])
  var next=project(passage[i])
  line(start,next,INK,4.)
  line(start,next,WATER,2.)''').replace(' hover_text="Lead ship anchorage   ·   Click to sail"',''' var seconds=ceili(sailing_metres/game.sim.STATS[ship.k][1])
 hover_text="Lead ship   ·   %d m   ·   ~%d s"%[roundi(sailing_metres),seconds] if not passage.is_empty() else "No sea route"''')
s=s.replace('if expanded: tag(p,b.k.capitalize()+("   ·   %d aboard"%b.aboard if b.t==a.t and b.k=="transport" else ""))','''if expanded:
    var cargo=""
    if b.t==a.t and b.k=="transport":
     cargo="   ·   Siege" if b.get("heavy",false) else "   ·   %d aboard"%b.aboard
    tag(p,b.k.capitalize()+cargo)''')
p.write_text(s)
