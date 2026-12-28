from pathlib import Path
def read(k):return Path(k+'.gd').read_text()
def save(k,s):Path(k+'.gd').write_text(s)
def cut(s,a,b,new=''):return s[:s.index(a)]+new+s[s.index(b,s.index(a)):]
s=read('commands').replace('BOARD=53,','BOARD=53,\n GATHER=54, HOME_GUARD=55,').replace('[PRIMARY,SECONDARY,ULTIMATE,GATHER_ONE,FARM]','[GATHER,GATHER_ONE,FARM]').replace('action<=ULTIMATE: return true','action<=ULTIMATE: return role!=Roster.KING').replace('if action in [RECALL,BACKUP,RALLY]', 'if action==RECALL: return role!=Roster.KING\n if action in [BACKUP,RALLY]').replace('[GATHER_ONE,AUTO_GATHER,REINFORCE]','[GATHER,GATHER_ONE,AUTO_GATHER,REINFORCE,HOME_GUARD]')
save('commands',s)
save('replication',read('replication').replace('VERSION=12','VERSION=13'))
s=read('kingdoms').split('static func decree_targets')[0].rstrip()+'\n'
save('kingdoms',''.join(line for line in s.splitlines(True) if not line.startswith(('const POWERS','const DECREE','const RADIUS','const WATER'))))
s=cut(read('bots'),' var ally=null\n var need=0.\n for b in sim.u.values():\n  if b.t!=t or b.hp<=0: continue\n  if b.k=="villager"', ' if not sim.has(t,"armory"):', ''' for b in sim.u.values():
  if b.t!=t or b.hp<=0: continue
  if b.k=="villager": workers+=1
  if b.k=="farm": farms+=1
''')
save('bots',s)
s=read('match').replace(' if a.hp<=0: return\n p=clamp_map(p)\n if action', ' if a.hp<=0 or (a.role==Roster.KING and not Cmd.allowed(a.role,action)): return\n p=clamp_map(p)\n if action')
s=cut(s,'   return cast(a,Cmd.SECONDARY',' elif action>=Cmd.POWER','''   give_order(a.t,group,p,defend)
   note(a,Kingdoms.GROUPS[group]+("   ·   Guard position" if defend else "   ·   Advance"))
   return true
  if action in [Cmd.GATHER,Cmd.GATHER_ONE]: return gather(a,p,action==Cmd.GATHER_ONE)
  if action==Cmd.HOME_GUARD:
   give_order(a.t,0,Fort.point(a.t,Fort.MUSTER),true)
   Fort.call_home(self,a.t)
   move_order(a,a.home)
   note(a,"All groups   ·   Defend the castle")
  return
''')
s=s.replace(' if a.blind>0 or a.cd[0]>0: return\n Bots.cancel_worker',' Bots.cancel_worker').replace(' if count>0: a.cd[0]=Loadouts.KING_TIMES[0]\n return note(a,"Auto gather   ·   %d workers"%count)',' note(a,"Auto gather   ·   %d workers"%count)\n return count>0')
s=cut(s,'  3:\n   match i:\n    0:\n     if not gather',' a.cd[i]=Loadouts.cooldown').replace('func cast(a,i,p,group_index=0,defend=false,single=false):','func cast(a,i,p):\n if a.role==Roster.KING: return')
save('match',s)
s=cut(read('loadouts'),'const KING_SKILLS','static func count','\n').replace('const Kingdoms=preload("res://kingdoms.gd")\n','').replace('return Kingdoms.POWERS[race] if index==3 else KING_SKILLS[index]','return ""').replace('return KING_TIMES[index]','return 0.')
save('loadouts',cut(s,'  Roster.KING:\n   if index==3:', '  Roster.SHOOTER:', '  Roster.KING: return ""\n'))
s=read('hud_art').split('func decree_preview')[0].rstrip()+'\n'
s=cut(s,'   Roster.KING:', ' return role*4+slot').replace(' var royal=a.role==Roster.KING and j==3\n','').replace('h.K.WATER if royal else ','').replace('elif royal or not ready:', 'elif not ready:').replace('  if royal: h.atlas.resource(Vector2(x+50,card.end.y-12),3,.84)\n','')
save('hud_art',s)
s=read('game').replace(' sim.command(id,i,p)\n # Dedicated',' var accepted=sim.command(id,i,p)\n # Dedicated').replace('if not dedicated: queue_effects(first)\n\nfunc queue_effects','if not dedicated: queue_effects(first)\n return accepted\n\nfunc queue_effects').replace('  local_command(me,i,p)\n  var old_step','  var accepted=local_command(me,i,p)\n  var old_step').replace('tutorial.command(sim,a,i,p,cd,call_ready)','tutorial.command(sim,a,i,p,cd,call_ready,accepted)')
s=s.replace('elif atlas.expanded and player_role==Roster.KING and e.button_index==2:', 'elif player_role==Roster.KING and e.button_index==2:').replace('var site=atlas.site_at(e.position)\n     if site:', 'var site=atlas.site_at(e.position) if atlas.expanded else null\n     if site:').replace('elif atlas.filter_index<0 and sim.Vale.Isles.walkable(p):','elif (not atlas.expanded or atlas.filter_index<0) and sim.Vale.Isles.walkable(p):')
s=s.replace(' if hud.action_bounds().has_point(e.position):',''' if player_role==Roster.KING:
  if e.button_index==2 and placement>=0:
   placement=-1
   return true
  if e.button_index==1 and hud.sidebar_click(e.position,player_role): return true
  if hud.king_panel_at(e.position): return true
  var p=world.point(e.position)
  if placement>=0 and e.button_index==1:
   issue(placement,p)
   placement=-1
   return true
  if e.button_index==2:
   issue(Cmd.march(army,e.shift_pressed),p)
   return true
  if e.button_index==1:
   var nearest=INF
   var group=0
   for b in sim.u.values():
    if b.t!=side or b.hp<=0 or b.has("royal") or b.job==-2: continue
    var index=sim.Kingdoms.group(b.k)
    if index==0: continue
    var d=b.p.distance_to(p)
    if d<nearest and d<b.r+zoom*.022:
     nearest=d
     group=index
   if group: army=group
   elif sim.Fort.inside(side,p): issue(Cmd.MOVE,p)
   return true
  return false
 if hud.action_bounds().has_point(e.position):''')
s=s.replace('  if e.keycode==KEY_Q and atlas.expanded:', '''  if e.keycode==KEY_F:
   placement=-1
   issue(Cmd.HOME_GUARD,Vector2.ZERO)
   return
  if e.keycode==KEY_Q and not atlas.expanded:
   issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER)
   return
  if e.keycode==KEY_Q and atlas.expanded:''').replace('else 0,spring.p','else Cmd.GATHER,spring.p').replace('else Cmd.PRIMARY,','else Cmd.GATHER,')
s=s.replace('  else: hero_key(e)','''  elif player_role==Roster.KING:
   if e.keycode==KEY_SPACE: focus=sim.u[me].p
   if e.keycode>=KEY_0 and e.keycode<=KEY_9:
    hud.production_click(posmod(e.keycode-KEY_1,10))
  else: hero_key(e)''').replace('elif i>=0: issue(Cmd.GATHER_ONE if i==0 and e.shift_pressed and player_role==Roster.KING else i)','elif i>=0: issue(i)').replace('if j>=0 and (player_role==Roster.KING or j<5):','if j>=0 and j<5:').replace('issue(Cmd.production(j) if player_role==Roster.KING else Cmd.POWER+j)','issue(Cmd.POWER+j)')
save('game',s)
s=read('tutorial').replace('[-1,Cmd.SECONDARY,Cmd.PRIMARY]','[-1,-1,-1]').replace('hud.skill_box(i)','hud.inspect_box(i)').replace('old_cd,old_call):','old_cd,old_call,accepted):').replace(' if a.role==Roster.KING:\n  match step:', ' if a.role==Roster.KING:\n  if not accepted: return\n  match step:').replace(' and a.cd[0]>old_cd[0]','').replace(' and a.cd[1]>old_cd[1]','').replace('[Cmd.PRIMARY,Cmd.GATHER_ONE]','[Cmd.GATHER,Cmd.GATHER_ONE]').replace('   if role==Roster.SHOOTER: return ["F1"', '   if role==Roster.KING: return ["F1","Inspect a training order","Hold F1 over a unit to see its cost and requirements."]\n   if role==Roster.SHOOTER: return ["F1"').replace('Tab changes groups. Shift + E orders them to guard.', 'Click a unit to select its group. Right-click to advance.')
save('tutorial',cut(s,'  if a.cd[0]>0: return ["Q"','  return ["Q","Aim'))
save('tutorial_hud',read('tutorial_hud').replace('inspect your skills','inspect your controls').replace('h.skill_box(i)','h.inspect_box(i)').replace('elif lesson.step==Tutorial.BACKUP:', 'elif lesson.step==Tutorial.BACKUP and a.role!=Roster.KING:'))
for k in ('test','test_population','test_vale','test_stronghold','test_tutorial','test_roster','test_menu','test_king'):
 s=read(k).replace('m.command(3,0,','m.command(3,m.Cmd.GATHER,').replace('m.command(king.id,2,','m.command(king.id,m.Cmd.HOME_GUARD,').replace('g.issue(g.Cmd.PRIMARY,','g.issue(g.Cmd.GATHER,').replace('g.hud.skill_box(1)','g.hud.inspect_box(1)').replace('   check(not skill.is_empty()', '''   if role==Roster.KING:
    check(skill.is_empty() and duration==0 and Loadouts.description(role,race,i).is_empty(),title+" has no active skills")
    continue
   check(not skill.is_empty()''').replace(' for role in 4:\n  for race in h.Loadouts.count(role):',' for role in 3:\n  for race in h.Loadouts.count(role):').replace('role in [h.Roster.SHOOTER,h.Roster.KING]','role==h.Roster.SHOOTER').replace('ids.size()==44','ids.size()==38')
 if k=='test_king':
  s=cut(s,'  m.command(3,3,',' var m=Match.new()\n check(not m.claim','''  var before=hash([m.banks,m.u,m.crowns])
  for action in [0,1,2,3,m.Cmd.RECALL]:
   check(not m.Cmd.allowed(3,action),name+" refuses hero command "+str(action))
   m.command(3,action,king.p)
  check(before==hash([m.banks,m.u,m.crowns]),name+" ignores hero actions in local play")
''').replace(' m.u[3].cd[1]=0\n','').replace('m.command(3,2,','m.command(3,m.Cmd.HOME_GUARD,')
 save(k,s)
