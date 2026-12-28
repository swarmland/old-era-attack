from pathlib import Path
def patch(file,*pairs):
 p=Path(file)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
def block(file,a,b,value):
 p=Path(file)
 s=p.read_text()
 p.write_text(s[:s.index(a)]+value+s[s.index(b,s.index(a)):])
block('hud_canvas.gd','var title=weight','const TEAMS', '''var display=weight(typeface("res://ui/fonts/Cinzel.ttf"),700)
var title=weight(typeface("res://ui/fonts/EBGaramond.ttf"),650)
var body=typeface("res://ui/fonts/BarlowMedium.ttf")
var bold=typeface("res://ui/fonts/BarlowSemiBold.ttf")
const INK = Color("1b0f0a")
const PANEL = Color("38231a")
const IVORY = Color("fff2d2")
const GOLD = Color("ffd381")
const FAINT = Color("ddc9ab")
''')
patch('hud_canvas.gd',('Color("385064")','Color("816044")'),('Color("081624")','Color("190f0c")'),
(' label(x,y,caption,fit(caption,title,points,width),IVORY,title,center)',''' var n=fit(caption,display,points,width)
 label(x,y+2,caption,n,INK,display,center)
 label(x,y,caption,n,Color("ffe0a0"),display,center)'''),
('Color("35495a"),Color("12212d")','Color("54392b"),Color("231511")'),('758797','ab835c'),('9badba77','ebcd8677'),('090f17','180a06'),('050b13','130904'),('35414a','4a362a'),
(' box(x+1,y+1,wid',' box(x+1,y+1,wid') if False else (' box(x+1,y+1,width-2,height-2,BASE)',' box(x+1,y+1,width-2,height-2,Color(BASE,.46))'))
block('ui_finish.gd','# Reuse',' var svg=', '''const Art=preload("res://hud_art.gd")
enum { LEATHER, DAMASK, WALNUT, BRASS }
var materials=Art.sheet("res://ui/bindings.webp")
var book=Art.sheet("res://ui/codex.webp")
var corner:ImageTexture

func _init():
''')
block('ui_finish.gd','func wash','func frame','''# Crop a matching aspect from the atlas so tooling keeps its proportions.
func surface(h,r,index,opacity=1.):
 var side=materials.get_width()*.5
 var span=r.size*minf((side-8.)/maxf(r.size.x,r.size.y),1.)
 var center=Vector2(index%2+.5,index/2+.5)*side
 h.draw_texture_rect_region(materials,r,Rect2(center-span*.5,span),Color(1,1,1,opacity))

''')
patch('ui_finish.gd',('0c1623','240e08'),('516574','916a49'),
(' h.gradient(r,Color("182c3afb"),Color("080f1bfa"))',''' surface(h,r,LEATHER)
 h.gradient(r,Color("44261952"),Color("090404ad"))'''),('  wash(h,r)','  surface(h,r.grow(-4),DAMASK,.17)'),('49668322','b47c4822'),('49668300','b47c4800'),
(' var tint=accent.darkened(.69) if selected else Color("213647")',' var tint=Color("ac3c204d") if selected else Color("89552c33")'),
('Color("405468")','Color("85603d")'),(' h.gradient(r,tint.lightened(.09) if hover else tint,Color("101925"))',''' h.draw_rect(r.grow(1),Color("100804"))
 surface(h,r,DAMASK if selected else WALNUT)
 h.gradient(r,tint.lightened(.18) if hover else tint,Color("14070388"))'''),
(' wash(h,r)',' surface(h,r,BRASS,.32)'),('030910','1d1009'))
patch('welcome.gd',(' h.gradient(Rect2(0,0,532,h.size.y),Color("112a3b"),Color("07121f"))\n h.finish.wash(h,Rect2(0,0,532,h.size.y))',''' var rail=Rect2(0,0,532,h.size.y)
 h.finish.surface(h,rail,h.finish.LEATHER)
 h.finish.surface(h,Rect2(0,0,532,252+y),h.finish.DAMASK)
 h.gradient(rail,Color("1304012a"),Color("0b0503bd"))
 h.gradient(Rect2(0,176+y,532,76),Color("1b0c0700"),h.BASE)
 for edge in [9,521]: h.box(edge,0,1,h.size.y,Color(h.BRASS,.6))'''),
('06152688','1c0a0488'),('06152600','1c0a0400'),(' h.label(x,y+35,"Your first match",29,h.IVORY,h.title)',' h.label(x,y+39,"Your first match",26,h.GOLD,h.display)'),
(' h.label(114,top+27,h.role_names[j],23,h.IVORY,h.title)',' h.label(114,top+27,h.role_names[j],20,h.IVORY,h.display)'))
patch('hud.gd',('061524','170805'),(' box(532,y,size.x-532,324,BASE)',''' finish.surface(self,Rect2(532,y,size.x-532,324),finish.LEATHER)
 box(532,y,size.x-532,324,Color(BASE,.57))
 box(532,y,size.x-532,1,BRASS)'''),
('role_names[r],52,IVORY,title','role_names[r],50,IVORY,display'),('titles[race],39,IVORY,title','titles[race],36,IVORY,display'),
('16222df8','392219f8'),('060e18fa','140905fa'),('071824dc','28150bdc'),('142838','2c1b12'),('091824ed','230f08ed'),('061321ef','200e07ef'),
(' box(x+2,y+2,328,488,BASE)',' finish.surface(self,Rect2(x+4,y+4,324,484),finish.DAMASK)'),
(' label(x+w/2,y+h/2+6,txt,fit(txt,bold,19 if primary else 17,w-14),ink,bold,true)',''' var font=display if primary else bold
 label(x+w/2,y+h/2+6,txt,fit(txt,font,19 if primary else 17,w-14),ink,font,true)'''))
patch('shooter_hud.gd',('101c2b','2d1910'),('06101a','150905'),('203748','45271a'),('030911ce','100805ce'),('33,h.IVORY,h.title','30,h.IVORY,h.display'))
patch('battle_hud.gd',('081522f5','20100af5'))
patch('field_hud.gd',('071624ed','20110aed'))
patch('game.gd',('11293a','24150e'),('486275','95724d'))
