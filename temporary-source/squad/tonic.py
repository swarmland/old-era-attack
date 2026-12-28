from pathlib import Path
def patch(name,*pairs):
 p=Path(name+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s
  s=s.replace(a,b,1)
 p.write_text(s)
patch('commands',('CANCEL_CAST=56,','CANCEL_CAST=56,\n EMBER_TONIC=57, OAK_TONIC=58, GALE_TONIC=59,'),(' if action>=POWER and action<=BLAST: return true',' if action>=EMBER_TONIC and action<=GALE_TONIC: return true\n if action>=POWER and action<=BLAST: return true'))
patch('match',('const Rescue=','const Tonics=preload("res://tonics.gd")\nconst Rescue='),(' d=Warrior.damage(self,a,b,d)',' d*=Tonics.damage(self,a,b)\n d=Warrior.damage(self,a,b,d)'),(' if action>=Cmd.POWER and action<=Cmd.FORTITUDE:\n  return purchase(a,action)',''' if action>=Cmd.EMBER_TONIC and action<=Cmd.GALE_TONIC:
  return Tonics.buy(self,a,action)
 if action>=Cmd.POWER and action<=Cmd.FORTITUDE:
  purchase(a,action)
  # Swapping the shop must never turn a double click into another purchase.
  if a.items.size()==Cmd.ITEM_LIMIT and not a.has("tonic_ready"):
   a.tonic_ready=clock+1.
  return'''),(' if a.get("slow_until",0.)>clock:', ' if hero and Tonics.active(a,clock)==2: speed=maxf(speed,stats[1]*1.15)\n if a.get("slow_until",0.)>clock:'))
patch('game',(' if tutorial_paused() or stalled() or leaving: return\n if tutorial:', ''' if tutorial_paused() or stalled() or leaving: return
 if me>=0 and i>=Cmd.POWER and i<=Cmd.BLAST and Match.Tonics.unlocked(sim.u[me]):
  i=Cmd.EMBER_TONIC+i-Cmd.POWER
 if tutorial:'''))
patch('hud',('func draw_shop(a):','const Tonics=preload("res://tonics.gd")\n\nfunc draw_shop(a):'),(' label(69,105,"%d / 4"%a.items.size(),15,FAINT,bold)',' var tonics=Tonics.unlocked(a)\n label(69,105,"Tonics" if tonics else "%d / 4"%a.items.size(),15,FAINT,bold)'),(' explain(Rect2(18,78,259,40),"Shop   ·   Four item slots","Use the number keys to purchase an upgrade. Bought items fill the slots below.")\n for i in (4 if a.role==Roster.SHOOTER else 3):',''' if tonics:
  Tonics.draw(self,a)
  explain(Rect2(18,78,259,40),"Tonics","Choose one temporary boost. Your four equipped items stay in place.")
 else: explain(Rect2(18,78,259,40),"Shop   ·   Four item slots","Use the number keys to purchase an upgrade. Bought items fill the slots below.")
 for i in (0 if tonics else (4 if a.role==Roster.SHOOTER else 3)):'''))
patch('replication',('const VERSION=16','const VERSION=17'))
