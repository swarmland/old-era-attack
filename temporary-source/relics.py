from pathlib import Path
def edit(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('commands',('const ITEM_LIMIT=4','const ITEM_LIMIT=4\nconst BLAST_RADIUS=.85'),('static func vitality_hp','static func power_percent(items) -> int:\n return 10 if "Power" in items else 20\n\nstatic func vitality_hp'))
edit('match',('.20 if "Power" not in a.items else .10','Cmd.power_percent(a.items)*.01'),('a.items.count("Blast")*.85','a.items.count("Blast")*Cmd.BLAST_RADIUS'))
s=Path('hud_art.gd').read_text()
edit('hud_art',('# Base sheets follow Roster order. Variant sheets reserve the last row\n# for the four alternate royal/shooter powers and the four shop items.','# Base sheets follow Roster order. Relics and alternate spells share a separate sheet.'),('static func sheet','''var relics:Array[AtlasTexture]=[]
var spells:Array[AtlasTexture]=[]

func _init():
 var atlas=sheet("res://ui/relics.webp")
 for row in 2:
  for column in 4:
   var tile=AtlasTexture.new()
   tile.atlas=atlas
   tile.region=cell(atlas,row,column)
   tile.filter_clip=true
   if row==0: relics.append(tile)
   else: spells.append(tile)

static func sheet'''),('  spell_icon(h,card,j,hue if ready else h.FAINT)','  h.draw_texture_rect(spells[j],card,false,Color.WHITE if ready else Color("6a7382"))'),(s[s.index('func spell_icon'):s.index('func aura_badge')],''))
edit('hud_canvas',('var tip_rect','var tip_image:Texture2D\nvar tip_rect'),('heading:String,detail:String="")','heading:String,detail:String="",preview:Texture2D=null)'),(' tip_rect=rect',' tip_rect=rect\n tip_image=preview'),(' var width=352.',' var inset=84. if tip_image else 0.\n var width=352.+inset'),('width-32,16','width-32-inset,16'),(' var x=clampf(pointer',' if tip_image: height=maxf(100.,height)\n var x=clampf(pointer'),(' label(x+16,y+28,tip_title',''' if tip_image:
  var icon_rect=Rect2(x+14,y+(height-72.)*.5,72,72)
  draw_texture_rect(tip_image,icon_rect,false)
  draw_rect(icon_rect,BRASS,false,1.)
 label(x+16+inset,y+28,tip_title'''),('Vector2(x+16,y+52)','Vector2(x+16+inset,y+52)'))
s=Path('hud.gd').read_text()
edit('hud',('const OFFER_NAMES=["Power","Vitality","Blast radius","Prism"]','''const Shooter=preload("res://shooter.gd")
const OFFER_NAMES=["Ember Gauntlet","Heart of Dawn","Echo Orb","Star Prism"]
const OFFER_STATS=["power","max HP","area radius","to charge passive"]

func offer_bonus(item:int,prior:Array) -> String:
 match item:
  0: return "+%d%%"%Cmd.power_percent(prior)
  1: return "+%d"%Cmd.vitality_hp(prior)
  2: return "+%.2f m"%Cmd.BLAST_RADIUS
  _: return "2 hits"

func offer_effect(item:int,prior:Array,role:int) -> String:
 var effect=offer_bonus(item,prior)+" "+OFFER_STATS[item]
 if role==Roster.SHOOTER: effect+="   ·   +%d gear HP"%Cmd.SHOOTER_GEAR_HP
 return effect
'''),(next(l for l in s.splitlines() if 'var bonuses=' in l)+'\n',''),('var cost=100 if i==3','var cost=Shooter.PRISM_COST if i==3'),('  art.icon(self,Rect2(x-18,122,36,36),44+i,Color.WHITE if ready or owned else FAINT)','''  var icon_rect=Rect2(x-21,120,42,42)
  draw_texture_rect(art.relics[i],icon_rect,false,Color.WHITE if ready or owned else FAINT)
  draw_rect(icon_rect,hue,false,1.)'''),('label(x,175,bonuses[i]','label(x,177,offer_bonus(i,a.items)'),(s[s.index('   var change=["attack'):s.index(' for i in (0 if a.items')],'''   explain(tile_box,OFFER_NAMES[i]+"   ·   "+key,offer_effect(i,a.items,a.role)+"   ·   "+requirement,art.relics[i])
'''),('    art.icon(self,Rect2(x+13,217,30,30),44+item)\n    explain(Rect2(x,216,56,32),OFFER_NAMES[item],"Equipped   ·   Slot %d"%(i+1))','''    var slot=Rect2(x,216,56,32)
    draw_texture_rect(art.relics[item],Rect2(x+13,217,30,30),false)
    draw_rect(slot,Color(OFFER_COLORS[item],.65),false,1.)
    if hovered(slot):
     explain(slot,OFFER_NAMES[item]+"   ·   Slot %d"%(i+1),offer_effect(item,a.items.slice(0,i),a.role),art.relics[item])'''))
