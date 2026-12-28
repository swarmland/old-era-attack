s=open('.tmp/preking/match.gd').read().replace('const ROLES', '''const Kingdoms=preload("res://kingdoms.gd")
var crowns=[Kingdoms.create(0),Kingdoms.create(1)]

func claim_crown(team,race):
 if team not in [0,1] or race not in [0,1,2] or crowns[team].locked: return false
 crowns[team].race=race
 crowns[team].locked=true
 return true

func troop_stats(a):
 if a.t>=2: return STATS[a.k]
 return Kingdoms.stats(a,crowns[a.t].race,STATS[a.k])

func open_space(p,radius):
 for b in u.values():
  if b.hp>0 and b.p.distance_to(p)<b.r+radius+.4: return false
 return true

func placement_error(t,i,p):
 if p.distance_to(Vector2(-41+82*t,0))>17: return "Build within 17 m of your palace"
 if not open_space(p,STATS[ORDERS[i]][5]): return "Choose open ground"
 return ""

func give_order(t,index,p,defend):
 Kingdoms.set_order(crowns[t],index,p,defend)
 if index==0: march[t]=p

const ROLES''')
s=s.replace('[1,1,1,15]','[1,1,1,20]')
s=s.replace('  if p.distance_to(city)>17: return note(a,"Build within 17 m of your palace")\n  for b in u.values():\n   if b.hp>0 and b.p.distance_to(p)<b.r+STATS[k][5]+.4: return note(a,"Choose open ground")','  var error=placement_error(t,i,p)\n  if error!="": return note(a,error)')
s=s.replace(' var single=i==12 and a.role==3',''' var group_index=0
 var defend=false
 if a.role==3 and i>=30 and i<38:
  group_index=(i-30)%4
  defend=i>=34
  i=1
 var single=i==12 and a.role==3''')
s=s.replace(' if i>=20 and a.role==3:', ' if i>=20 and i<30 and a.role==3:')
s=s.replace('    1: march[a.t]=p','''    1:
     give_order(a.t,group_index,p,defend)
     note(a,Kingdoms.GROUPS[group_index]+("   ·   Guard position" if defend else "   ·   Advance"))''')
s=s.replace('     march[a.t]=a.home','     give_order(a.t,0,Vector2(-35+70*a.t,0),true)')
a=s.index('     if banks[a.t][3]<15')
b=s.index(' a.cd[i]=TIMES',a)
s=s[:a]+'''     if not Kingdoms.decree(self,a,p): return
'''+s[b:]
s=s.replace('  var s = STATS[a.k]','  var s = troop_stats(a)')
s=s.replace('  if a.k=="king" or player: dest=a.goal','''  var group_index=Kingdoms.group(a.k)
  var guarding=false
  if group_index>0 and a.t<2 and a.job!=-2:
   dest=crowns[a.t].orders[group_index]
   guarding=crowns[a.t].guard[group_index]
   if guarding:
    var offset=Vector2.from_angle(a.id*2.4)*(1.+a.id%3)
    dest=clamp_map(dest+offset)
  if a.k=="king" or player: dest=a.goal''')
s=s.replace('      banks[a.t][SITES.find(site.k)]+=6','      var index=SITES.find(site.k)\n      banks[a.t][index]+=Kingdoms.yield_for(crowns[a.t].race,index)')
s=s.replace('  if a.t<2 and not has(1-a.t,"palace") and not player','  if not guarding and a.t<2 and not has(1-a.t,"palace") and not player')
s=s.replace('   if runner and b.p.distance_to(shrine.p)>','   if guarding and b.p.distance_to(dest)>maxf(7.,s[2]): continue\n   if runner and b.p.distance_to(shrine.p)>')
s=s.replace('  if a.job==-2 and has(1-a.t,"palace"):', '  if a.job==-2 and has(1-a.t,"palace"):')
open('match.gd','w').write(s)
