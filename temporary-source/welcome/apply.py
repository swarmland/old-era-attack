from pathlib import Path
p=Path('hud.gd')
s=p.read_text().replace('  if i==36:\n','  if i==Welcome.CUSTOMIZE:\n   customizing=not customizing\n   return\n  if i==36:\n')
s=s.replace('var lobby_mode=0','const Welcome=preload("res://welcome.gd")\nvar customizing=false\nvar lobby_mode=0')
i=s.index(' label(mid,39,["W A R')
j=s.index(' for sign_x in [-1,1]:\n  ornament',i)
s=s[:i]+''' if customizing:
  gradient(Rect2(532,0,size.x-532,207),Color("061524e6"),Color("06152400"))
  label(mid,64,titles[race],43,IVORY,title,true)
  Welcome.team(self,mid)
 else:
  label(mid,39,"YOUR ROLE",16,GOLD,bold,true)
  label(mid,95,role_names[r],52,IVORY,title,true)
  var team=TEAMS[game.side]
  var banner="%s   ·   %s   ·   Team %s"%[titles[race],Roster.RACES[race],Roster.TEAMS[game.side]]
  var width_tag=bold.get_string_size(banner,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+52
  box(mid-width_tag*.5,110,width_tag,30,Color("071621ed"))
  label(mid,131,banner,15,team,bold,true)
'''+s[j:]
s=s.replace('  ornament(mid+sign_x*175,34,104,BRASS)','  if not customizing: ornament(mid+sign_x*158,34,104,BRASS)')
i=s.index(' section(x,y+25,848,"03')
j=s.index(' var width=(848.',i)
s=s[:i]+''' if not customizing:
  Welcome.overview(self,x,y)
  return
 section(x,y+25,848,"CHOOSE A RACE")
 box(x+482,y,366,39,BASE)
 label(x+584,y+25,"←   Switch race   →",15,FAINT,bold,true)
 button(x+694,y,154,36,Welcome.CUSTOMIZE,"Done")
'''+s[j:]
i=s.index(' gradient(Rect2(0,0,532,size.y)')
j=s.index(' game.address.position=',i)
s=s[:i]+' Welcome.sidebar(self,y)\n'+s[j:]
s=s.replace('"Tutorial    /    "+role_names[game.pick]','"Learn to play   ·   "+role_names[game.pick]+" tutorial"').replace('"PLAY WITH BOTS","CREATE LOBBY","FIND A SEAT"','"PLAY WITH 7 BOTS","CREATE LOBBY","CHOOSE A ROLE"')
p.write_text(s)
p=Path('game.gd')
s=p.read_text().replace(' mode="menu"\n',' mode="menu"\n hud.customizing=false\n').replace('  elif mode!="menu": reset()','  elif mode!="menu": reset()\n  elif hud.customizing: hud.customizing=false').replace('    KEY_LEFT,KEY_RIGHT:\n     choose_lineage','    KEY_LEFT,KEY_RIGHT:\n     hud.customizing=true\n     choose_lineage')
p.write_text(s)
