p="match.gd"
s=open(p).read().replace('var winner = -1','''const MAX_LEVEL=10
const STREAK_GOLD=15
var reverse_turn=false
var winner = -1''')
s=s.replace(' if a.role not in [0,2]: return\n a.xp+=xp',' if a.role not in [0,2] or a.level>=MAX_LEVEL: return\n a.xp+=xp').replace(' a.cap+=25\n if a.hp>0: a.hp=minf(a.cap,a.hp+50)\n a.power+=.13',' if a.level==MAX_LEVEL: a.xp=0\n a.cap+=20\n if a.hp>0: a.hp=minf(a.cap,a.hp+30)\n a.power+=.07')
i=s.index('func credit(a,b):')
j=s.index(' var team=1-b.t',i)
s=s[:i]+'''func bounty(a):
 return clampi(a.streak-2,0,3)*STREAK_GOLD

func credit(a,b):
 if b.k=="wall": return
 var hero=b.id<8
 var bonus=bounty(b) if hero else 0
 if hero: b.streak=0
 if a.t in [0,1]: banks[a.t][0]+=8
 if a.id<8 and a.role!=3:
  if hero:
   a.streak+=1
   reward(a,45+bonus,50)
  else:
   reward(a,22,20)
 elif a.k=="king": banks[a.t][0]+=45+bonus if hero else 22
 if not hero: return
 if bonus>0 and a.id<8: note(a,"Shutdown   +%d bonus gold"%bonus)
''' +s[j:]
s=s.replace('role=serial%4,cd=', 'role=serial%4,streak=0,cd=')
s=s.replace(' if b.get("mark_end",0.)>clock', ''' if b.k in BASES and a.k=="shooter":
  d*=.3 if a.p.distance_to(b.p)>18.+b.r else .65
 if b.get("mark_end",0.)>clock''')
s=s.replace('  if i==5: a.power+=.27','  if i==5: a.power+=.20 if a.items.count("Power")==1 else .10').replace('   a.hp+=70\n   a.cap+=70','   var gain=60 if a.items.count("Vitality")==1 else 35\n   a.hp+=gain\n   a.cap+=gain').replace('  if i==8: a.power+=.18','  if i==8: a.power+=.07').replace('   a.cap+=55\n   a.hp+=55','   a.cap+=30\n   a.hp+=30')
s=s.replace('  var damage=', '  var damage=')
s=s.replace('func tick(dt):','''# Buy with earned gold only. Leave a player's inventory alone on disconnect.
func equip_bot(a):
 if a.claimed or a.hp<=0: return
 var build=[[6,5,7,6],[5,8,6,5],[5,6,7,5]][a.role]
 if a.items.size()<4:
  var item=build[a.items.size()]
  if a.gold>=(Shooter.PRISM_COST if item==8 else 60): command(a.id,item,a.p)
 if a.points>0: command(a.id,8 if a.level%2==0 else 9,a.p)

func tick(dt):''')
s=s.replace('    ram.cap=clock*10','    ram.cap=minf(2400.,clock*10)').replace('   if not humans.has(t*4+3): govern(t)\n for a in u.values():','''   if not humans.has(t*4+3): govern(t)
   for slot in range(4*t,4*t+3):
    if not humans.has(slot): equip_bot(u[slot])
 # Vary initiative so one team does not always resolve attacks first.
 var turns=u.values()
 reverse_turn=not reverse_turn
 if reverse_turn: turns.reverse()
 for a in turns:''')
open(p,'w').write(s)
p='warrior.gd'
s=open(p).read().replace('Reduce damage by 68% for 5s.', 'Reduce damage by 68% for 3s.').replace('a.shield=maxf(a.shield,5.)','a.shield=maxf(a.shield,3.)').replace('Strike twice as fast for 4s.', 'Double attack speed and leech 25% for 4s.')
open(p,'w').write(s)
p='match.gd'
s=open(p).read().replace('     if a.frenzy>clock: a.wait*=.5','''     if a.frenzy>clock:
      a.wait*=.5
      if enemy.k not in BASES and enemy.k!="wall":
       a.hp=minf(a.cap,a.hp+(before-enemy.hp)*.25)''')
open(p,'w').write(s)
p='balance.gd'
s=open(p).read()
i=s.index('  m.Warrior.claim')
j=s.index('  m.claim_crown',i)
s=s[:i]+'''  for role in 3: m.u[4*t+role].lineage=int(roles[role])
'''+s[j:]
open(p,'w').write(s)
