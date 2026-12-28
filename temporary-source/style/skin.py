from pathlib import Path
def sub(file,start,end,repl):
 p=Path(file)
 s=p.read_text()
 a=s.index(start)
 b=s.index(end,a)
 p.write_text(s[:a]+repl+s[b:])
sub('hud_canvas.gd','func frame(x,y,w,h):','func keycap','''var finish=preload("res://ui_finish.gd").new()

func frame(x,y,w,h):
 finish.frame(self,Rect2(x,y,w,h))

''')
sub('hud_canvas.gd',' gradient(rect,Color("304958")',' label(x+12,y+16',''' draw_rect(rect.grow(1),Color("050b13"))
 gradient(rect,Color("35495a"),Color("12212d"))
 draw_rect(rect,Color("758797"),false,1.)
 box(x+1,y+1,22,1,Color("9badba77"))
 box(x+1,y+19,22,2,Color("090f17"))
''')
sub('hud.gd',' var fill=GOLD if primary',' var ink=INK',''' if primary: finish.gold(self,rect,hover)
 else: finish.face(self,rect,hover,selected,accent)
''')
sub('hud.gd',' var fill=Color("1c3547")','  diamond(rect.end',''' finish.face(self,rect,hover,selected,c)
 if selected:
''')
sub('field_hud.gd',' h.gradient(r,Color("162b38ef")','static func fleet_at',''' h.finish.frame(h,r)

''')
