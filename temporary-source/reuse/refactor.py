from pathlib import Path
import re
for p in Path('.tmp/reuse').glob('*.gd'):
 n=p.stem
 s=p.read_text()
 if n.startswith('test'):
  if n=='test_map': Path(p.name).write_text(s.replace('g.wizard_race=2','g.choose_lineage(2)'))
  continue
 def sub(a,b):
  global s
  s=s.replace(a,b)
 def block(a,b,r):
  global s
  start=s.index(a)
  s=s[:start]+r+s[s.index(b,start):]
 if n=='game':
  block('var wizard_race','var last_hit','''var choices=[0,0,0,0]
var player_role:
 get: return Roster.role(me)
''')
  sub('pick+side*4,[warrior_race,shooter_race,wizard_race,race][pick]','Roster.slot(side,pick),selection()')
  sub('  pick=int(args[1])%4\n  side=int(args[1])/4','''  var slot=int(args[1])
  if not Roster.valid(slot):
   status="Invalid player slot"
   return
  pick=Roster.role(slot)
  side=Roster.team(slot)''')
  sub(' return [warrior_race,shooter_race,wizard_race,race][pick]',''' return choices[pick]

func choose_lineage(choice:int):
 if choice>=0 and choice<Loadouts.count(pick): choices[pick]=choice''')
  sub('create_server(PORT,7)','create_server(PORT,Roster.SIZE-1)')
  block(' if pick==2: sim.Wizard.claim','func start_tutorial',''' var slot=Roster.slot(side,pick)
 if not Loadouts.take_seat(sim,slot,selection()):
  reset("Invalid team or lineage")
  return
 if pick==Roster.KING:
  sim.crowns[1-side].race=(selection()+1)%Loadouts.count(pick)
 begin(slot)

''')
  block(' if slot<0 or slot>=8',' peers[peer]=slot',''' if not Loadouts.take_seat(sim,slot,choice):
  accept_slot.rpc_id(peer,-1)
  return
''')
  block(' sim.Bots.handoff(sim,slot,true)',' accept_slot.rpc_id(peer,slot)','')
  sub('slot<4 else PI/2','Roster.team(slot)==0 else PI/2')
  sub('slot%4==1','player_role==Roster.SHOOTER')
  sub('slot%4 in [1,2]','Roster.mouse_look(player_role)')
  sub('me%4','player_role')
  sub('KEY_DOWN else -1),4)','KEY_DOWN else -1),Roster.TEAM_SIZE)')
  block('     var choice=posmod','    KEY_ENTER','''     choose_lineage(posmod(selection()+(1 if e.keycode==KEY_RIGHT else -1),Loadouts.count(pick)))
''')
 if n in ['game','comms']:
  sub('game.me%4','game.player_role')
  prefix='game.' if n=='comms' else ''
  sub(prefix+'player_role in [1,2]','Roster.mouse_look('+prefix+'player_role)')
  sub(prefix+'player_role in [0,3]','not Roster.mouse_look('+prefix+'player_role)')
  for role,job in enumerate(['WARRIOR','SHOOTER','WIZARD','KING']): sub('player_role=='+str(role),'player_role==Roster.'+job)
 if n=='world':
  sub(' var menu = me<0',' var menu = me<0\n var role=-1 if menu else sim.u[me].role')
  for role,job in enumerate(['WARRIOR','SHOOTER','WIZARD','KING']): sub('me%4=='+str(role),'role==Roster.'+job)
 if n=='match':
  sub('race not in [0,1,2]','race<0 or race>=Loadouts.count(Roster.KING)')
  sub('const ROLES = ["warrior","shooter","wizard","king"]','const ROLES=Roster.ROLES')
  block('const SKILLS =','const STATS','')
  sub('TIMES[3][0]','Loadouts.KING_TIMES[0]')
  sub('TIMES[a.role][i]','Loadouts.cooldown(a.role,Loadouts.lineage(self,a),i)')
  sub('money[3]>=15+','money[3]>=Kingdoms.WATER+')
  sub('a.mana>=20','a.mana>=Wizard.COST')
  sub('a.mana>=60','a.mana>=3*Wizard.COST')
  sub('id<0 or id>=8','not Roster.valid(id)')
  sub('serial<8','serial<Roster.SIZE')
  sub('serial%4==3','Roster.role(serial)==Roster.KING')
  sub('role=serial%4','role=Roster.role(serial)')
  sub('for i in 4:\n   spawn(ROLES','for i in Roster.TEAM_SIZE:\n   spawn(ROLES')
 if n=='hud':
  block('  elif i>=11 and game.pick','  elif i<4:', '  elif i>=11: game.choose_lineage(i-11)\n')
  sub('var n=4 if r in [0,2] else 3','var n=Loadouts.count(r)')
  sub('[W.TITLES,S.TITLES,Z.TITLES,["High King","Grove King","Forge King"]][r]','Loadouts.TITLES[r]')
  sub('sim.crowns[a.t].race if role==3 else a.lineage','Loadouts.lineage(sim,a)')
  sub('sim.crowns[team].race if role==3 else b.lineage','Loadouts.lineage(sim,b)')
  sub('[W.TITLES,S.TITLES,Z.TITLES,K.POWERS][role][race]','K.POWERS[race] if role==Roster.KING else Loadouts.TITLES[role][race]')
  block(' var skills=sim.SKILLS',' for i in 4:\n  var row=y+171','')
  sub('skills[i],16,IVORY,bold','Loadouts.skill(role,race,i),16,IVORY,bold')
  sub('var text=details[i]','var text=Loadouts.description(role,race,i)')
  sub(' for j in 4:\n  var x = mid-116',' var race=Loadouts.lineage(sim,a)\n for j in 4:\n  var x = mid-116')
  block('  var duration=S.COOLDOWNS','  box(x,bottom-57','  var duration=Loadouts.cooldown(r,race,j)\n')
  block('  var skill=Z.SKILLS','   if a.cd[j]<=0:', '''  var skill=Loadouts.skill(r,race,j)
  if r==Roster.WARRIOR and j==0 and a.momentum==W.MAX_STACKS:
   draw_rect(Rect2(x,bottom-125,144,69),W.COLORS[a.lineage],false,2)
  if royal:
''')
  sub('a.mana>=20','a.mana>=Z.COST')
  sub('sim.banks[a.t][3]>=15','sim.banks[a.t][3]>=K.WATER')
  sub('bottom-98,"15"','bottom-98,str(K.WATER)')
  sub('else "20 MP"','else "%d MP"%Z.COST')
  sub('7-4*sim.winner','Roster.king(1-sim.winner)')
  sub('game.me/4','Roster.team(game.me)')
  sub('line.slot/4','Roster.team(line.slot)')
  sub('for slot in 4: kills+=sim.u[team*4+slot].kills','for slot in Roster.members(team): kills+=sim.u[slot].kills')
 if n=='snapshot':
  sub('slot<0 or slot>=8','not Roster.valid(slot)')
  sub('slot/4','Roster.team(slot)')
  sub('!=id/4','!=Roster.team(id)')
  sub('!=id%4','!=Roster.role(id)')
 if n in ['comms','voice']:
  sub('slot/4==game.me/4','Roster.allies(slot,game.me)')
  sub('slot/4==game.peers[peer]/4','Roster.allies(slot,game.peers[peer])')
  sub('target/4==slot/4','Roster.allies(slot,target)')
 if n=='warrior':
  sub('const NAMES=["Humans","Elves","Dwarves","Orcs"]','const NAMES=Roster.RACES')
  sub('const COLORS=[Color("ffcb69"),Color("82e8ae"),Color("ffa374"),Color("d7a0ff")]','const COLORS=Roster.COLORS')
 if n=='kingdoms':
  sub('const NAMES=["Humans","Elves","Dwarves"]','const NAMES=[Roster.RACES[0],Roster.RACES[1],Roster.RACES[2]]')
  sub('const COLORS=[Color("ffcb69"),Color("82e8ae"),Color("ffa374")]','const COLORS=Roster.COLORS')
 if n=='stronghold':
  sub('sim.u[t*4].level+sim.u[t*4+2].level','sim.u[Roster.slot(t,Roster.WARRIOR)].level+sim.u[Roster.slot(t,Roster.WIZARD)].level')
 if n in ['bots','match','stronghold','population','hud','vale','world','snapshot','tactical_map','balance']:
  sub('for id in 8:', 'for id in Roster.SIZE:')
  sub('.id<8','.id<Roster.SIZE')
  sub('.id>=8','.id>=Roster.SIZE')
  sub('["Tide","Ember"][','Roster.TEAMS[')
  s=re.sub(r'\("Tide" if ([.\w]+)==0 else "Ember"\)',r'Roster.TEAMS[\1]',s)
  sub('("TIDE" if t==0 else "EMBER")','Roster.TEAMS[t].to_upper()')
  for var in ['caller','line.slot','slot','b.escort']: sub('NAMES['+var+'%4]','NAMES[Roster.role('+var+')]')
  for var in ['team','a.t','t']:
   sub(f'range({var}*4,{var}*4+3)',f'Roster.heroes({var})')
   sub(f'range({var}*4,{var}*4+4)',f'Roster.members({var})')
   sub(f'range(4*{var},4*{var}+3)',f'Roster.heroes({var})')
   for expr in [f'{var}*4+3',f'4*{var}+3',f'3+{var}*4']:
    sub('['+expr+']',f'[Roster.king({var})]')
    sub('('+expr+')',f'(Roster.king({var}))')
  sub('[team*4+role]','[Roster.slot(team,role)]')
 for group in ['Loadouts','Roster']:
  if group+'.' in s:
   head,rest=s.split('\n',1)
   s=head+'\nconst '+group+'=preload("res://'+group.lower()+'.gd")\n'+rest
 if s!=p.read_text(): Path(p.name).write_text(s)
