extends Control

const Roster=preload("res://roster.gd")
var game
# Direct launches can run before the editor has imported the fonts.
static func typeface(path:String) -> FontFile:
 if ResourceLoader.exists(path,"FontFile"): return load(path)
 var font=FontFile.new()
 font.load_dynamic_font(path)
 return font

static func weight(font:FontFile,value:int) -> FontVariation:
 var face=FontVariation.new()
 face.base_font=font
 var axis=TextServerManager.get_primary_interface().name_to_tag("wght")
 face.variation_opentype={axis:value}
 return face

var display=weight(typeface("res://ui/fonts/Cinzel.ttf"),700)
var title=weight(typeface("res://ui/fonts/Alegreya.ttf"),650)
var body=typeface("res://ui/fonts/BarlowMedium.ttf")
var bold=typeface("res://ui/fonts/BarlowSemiBold.ttf")
const INK = Color("1b0f0a")
const PANEL = Color("38231a")
const IVORY = Color("fff2d2")
const GOLD = Color("ffda88")
const FAINT = Color("e0ccb0")
const TEAMS = [Color("49d8d2"),Color("ff7764"),Color("d79aff")]
const BRASS=Color("cc9e5b")
const LINE=Color("94704e")
const BASE=Color("190f0c")

var icons=preload("res://.tmp/detail/hud_icons.gd").new()
var tip_title=""
var tip_body=""
var tip_image:Texture2D
var tip_rect=Rect2()
var can_hover=false
var pointer=Vector2.ZERO

func glyph(key,x,y,c=IVORY,scale_factor=1.):
 icons.paint(self,key,Vector2(x,y),c,scale_factor)

func hovered(rect:Rect2) -> bool:
 return can_hover and rect.has_point(pointer)

func explain(rect:Rect2,heading:String,detail:String="",preview:Texture2D=null):
 if not hovered(rect): return
 tip_title=heading
 tip_body=detail
 tip_rect=rect
 tip_image=preview

func draw_tip():
 if not can_hover: return
 if game.comms.inspecting and tip_title.is_empty():
  frame(size.x*.5-218,size.y-192,436,38)
  label(size.x*.5,size.y-167,"Hover an icon    ·    Release F1 to resume controls",16,GOLD,bold,true)
 if tip_title.is_empty(): return
 log_rect(tip_rect,GOLD,false,1.5)
 var inset=84. if tip_image else 0.
 var width=352.+inset
 var flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
 var lines=body.get_multiline_string_size(tip_body,HORIZONTAL_ALIGNMENT_LEFT,width-32-inset,16,flags).y
 var height=44. if tip_body.is_empty() else 53.+lines
 if tip_image: height=maxf(100.,height)
 var x=clampf(pointer.x-width*.5,12.,size.x-width-12.)
 var y=tip_rect.end.y+12.
 if tip_rect.end.x<=280:
  x=292.
  y=pointer.y-height*.5
 elif tip_rect.position.x>=size.x-358:
  x=size.x-375.-width
  y=pointer.y-height*.5
 elif y+height>size.y-12: y=tip_rect.position.y-height-12.
 y=clampf(y,12.,size.y-height-12.)
 frame(x,y,width,height)
 box(x+1,y+1,width-2,height-2,Color(BASE,.46))
 box(x,y,3,height,GOLD)
 if tip_image:
  var icon_rect=Rect2(x+14,y+(height-72.)*.5,72,72)
  log_texture_rect(tip_image,icon_rect,false)
  log_rect(icon_rect,BRASS,false,1.)
 label(x+16+inset,y+28,tip_title,fit(tip_title,title,20,width-32-inset),GOLD,title)
 if not tip_body.is_empty():
  log_multiline_string(body,Vector2(x+16+inset,y+52),tip_body,HORIZONTAL_ALIGNMENT_LEFT,width-32-inset,16,-1,IVORY,flags)

# Keep CanvasItem commands between identical simulation samples. Input,
# moving cameras, targeting and menus always get a fresh draw. A deadline
# still refreshes chat, voice activity and timeouts during network stalls.
var drawn_tick=-INF
var drawn_at=-INF
var drawn_view=Transform3D.IDENTITY
var drawn_zoom=0.
var drawn_slot=-1
var dirty=true

func _input(_event):
 dirty=true

func refresh_frame():
 var cam=game.world.cam
 var live=game.me<0 or game.options or game.roster or game.tutorial or game.lobby.staging
 live=live or (game.result_time>=0. and game.elapsed-game.result_time<.7)
 live=live or game.placement>=0 or game.marker>0. or game.comms.busy()
 if not live and not dirty and drawn_slot==game.me and drawn_tick==game.sim.clock:
  if game.elapsed-drawn_at<game.TICK_SECONDS and cam.transform==drawn_view and cam.size==drawn_zoom:
   return
 drawn_slot=game.me
 drawn_tick=game.sim.clock
 drawn_at=game.elapsed
 drawn_view=cam.transform
 drawn_zoom=cam.size
 dirty=false
 queue_redraw()

func _ready():
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 mouse_filter=MOUSE_FILTER_IGNORE

func box(x,y,w,h,c):
 log_rect(Rect2(x,y,w,h),c)

func game_title(x,y,width,points,center=false):
 var caption=ProjectSettings.get_setting("application/config/name")
 var n=fit(caption,display,points,width)
 label(x,y+2,caption,n,INK,display,center)
 label(x,y,caption,n,Color("ffe0a0"),display,center)

func fit(text:String,font:Font,points:int,width:float) -> int:
 while points>12 and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x>width:
  points-=1
 return points

func label(x,y,s,n=18,c=IVORY,f=body,center=false):
 var align = f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n).x*.5 if center else 0.
 log_string(f,Vector2(x-align,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,n,c)

func diamond(x,y,r,c):
 icons.stamp(self,"diamond",Vector2(x,y),c,r*4./3.)

func crest(p,race,scale_factor=1.):
 var c=Roster.COLORS[race]
 log_set_transform(p,0,Vector2.ONE*scale_factor)
 log_colored_polygon(PackedVector2Array([Vector2(-20,-19),Vector2(20,-19),Vector2(17,10),Vector2(0,24),Vector2(-17,10)]),c)
 log_colored_polygon(PackedVector2Array([Vector2(-18,-17),Vector2(18,-17),Vector2(15,9),Vector2(0,21),Vector2(-15,9)]),INK)
 match race:
  0:
   log_colored_polygon(PackedVector2Array([Vector2(-12,-8),Vector2(-5,-2),Vector2(0,-12),Vector2(5,-2),Vector2(12,-8),Vector2(9,5),Vector2(-9,5)]),c)
   box(-8,7,16,2,c)
  1:
   log_colored_polygon(PackedVector2Array([Vector2(-8,5),Vector2(-7,-4),Vector2(9,-13),Vector2(8,1),Vector2(-3,9)]),c)
   log_line(Vector2(-8,11),Vector2(5,-7),INK,2.5,true)
   log_line(Vector2(-10,13),Vector2(2,-3),c,1.5,true)
  2:
   for i in [-1,1]:
    log_polyline(PackedVector2Array([Vector2(-12,5),Vector2(-3,-10),Vector2(8,7)])*Transform2D(0,Vector2(i,1),0,Vector2.ZERO),c,3,true)
   diamond(0,8,4,c)
  3:
   for i in [-1,1]:
    log_polyline(PackedVector2Array([Vector2(12*i,-11),Vector2(10*i,0),Vector2(3*i,7),Vector2(0,-4)]),c,3,true)
   diamond(0,10,3,c)
 log_set_transform(Vector2.ZERO)

func gradient(rect,top,bottom,horizontal=false):
 var p=rect.position
 log_polygon(PackedVector2Array([p,p+Vector2(rect.size.x,0),rect.end,p+Vector2(0,rect.size.y)]),
  PackedColorArray([top,bottom if horizontal else top,bottom,top if horizontal else bottom]))

func ornament(x,y,w,c):
 box(x-w*.5,y,w,1,Color(c,.5))
 diamond(x,y,7,c)
 diamond(x,y,4,BASE)

func crown(p,c,r):
 log_set_transform(p,0,Vector2.ONE*r)
 log_colored_polygon(PackedVector2Array([Vector2(-20,-9),Vector2(-9,0),Vector2(0,-15),Vector2(9,0),Vector2(20,-9),Vector2(15,10),Vector2(-15,10)]),c)
 box(-15,13,30,3,c)
 diamond(0,3,4,BASE)
 for j in [-1,0,1]: diamond(j*21,-14 if j else -20,2.4,c)
 log_set_transform(Vector2.ZERO)

func role_icon(p,role,c):
 if role==3:
  crown(p,c,.86)
  return
 if role==1:
  log_arc(p,9,0,TAU,32,c,2,true)
  for j in 4:
   var dir=Vector2.from_angle(j*PI/2.)
   log_line(p+dir*4,p+dir*15,c,2,true)
  return
 log_set_transform(p)
 if role==0:
  log_colored_polygon(PackedVector2Array([Vector2(-16,-13),Vector2(0,-18),Vector2(16,-13),Vector2(13,6),Vector2(0,18),Vector2(-13,6)]),c)
  log_colored_polygon(PackedVector2Array([Vector2(-12,-10),Vector2(0,-14),Vector2(12,-10),Vector2(9,4),Vector2(0,13),Vector2(-9,4)]),BASE)
  diamond(0,-1,7,c)
 else:
  for i in 4:
   var v=Vector2.from_angle(i*PI*.5)
   log_colored_polygon(PackedVector2Array([v*21,v.orthogonal()*5,-v.orthogonal()*5]),c)
  for j in [-1,1]:
   for k in [-1,1]: diamond(j*10,k*10,2.5,c)
  diamond(0,0,3,BASE)
 log_set_transform(Vector2.ZERO)

func section(x,y,w,text):
 label(x,y,text,16,GOLD,bold)
 var left=x+bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+17
 box(left,y-5,x+w-left,1,LINE)
 diamond(x+w,y-5,3,BRASS)

# A positive subpixel sliver can round both corners to the same
# screen coordinate. Reserve one pixel until the bar is actually empty.
static func bar_width(w,value):
 if w<=0. or not is_finite(value) or value<=0.: return 0.
 return minf(w,maxf(1.,w*value))

func bar(x,y,w,h,value,c):
 box(x-1,y-1,w+2,h+2,INK)
 box(x,y,w,h,Color("4a362a"))
 var fill=bar_width(w,value)
 if fill<=0: return
 if h<5: box(x,y,fill,h,c)
 else:
  gradient(Rect2(x,y,fill,h),c.lightened(.08),c.darkened(.34))
  box(x,y,fill,1,Color(Color.WHITE,.25))

var finish=preload("res://.tmp/detail/ui_finish.gd").new()

func frame(x,y,w,h):
 finish.frame(self,Rect2(x,y,w,h))

func keycap(x,y,key,c=GOLD):
 var rect=Rect2(x,y,24,22)
 log_rect(rect.grow(1),Color("130904"))
 gradient(rect,Color("603522"),Color("200e09"))
 log_rect(rect,Color("ab835c"),false,1.)
 box(x+1,y+1,22,1,Color("ebcd8677"))
 box(x+1,y+19,22,2,Color("180a06"))
 label(x+12,y+16,key,12 if key=="Tab" else 16,c,bold,true)

func wheat(p,c,s=1.):
 log_set_transform(p,0,Vector2.ONE*s)
 log_line(Vector2(0,11),Vector2(0,-9),c,2,true)
 for i in 3:
  for side in [-1,1]:
   var y=6-i*5
   log_colored_polygon(PackedVector2Array([Vector2(0,y),Vector2(6*side,y-2),Vector2(7*side,y-7),Vector2(2*side,y-5)]),c)
 diamond(0,-10,3,c)
 log_set_transform(Vector2.ZERO)

var commands=[]
var sheets={}
func xy(v): return [v.x,v.y]
func rr(v): return xy(v.position)+xy(v.size)
func col(c): return "#"+c.to_html()
func pathlist(p):
 var a=[]
 for v in p:a.append(xy(v))
 return a
func pic(t):
 if not sheets.has(t):
  var file="tex%d.png"%sheets.size()
  t.get_image().save_png("res://.tmp/detail/"+file)
  sheets[t]=file
 return sheets[t]
func log_rect(r,c,f=true,w=1.,_aa=false):commands.append(["rect",rr(r),col(c),f,w])
func log_arc(p,r,a,b,_s,c,w=1.,_aa=false):commands.append(["arc",xy(p),r,a,b,col(c),w])
func log_circle(p,r,c,f=true,w=1.,_aa=false):commands.append(["circle",xy(p),r,col(c),f,w])
func log_line(a,b,c,w=1.,_aa=false):log_polyline([a,b],c,w)
func log_polyline(v,c,w=1.,_aa=false):commands.append(["line",pathlist(v),col(c),w])
func log_set_transform(p,a=0,s=Vector2.ONE):commands.append(["transform",xy(p),a,xy(s)])
func log_texture_rect(t,r,_tile,c=Color.WHITE):log_texture_rect_region(t,r,Rect2(Vector2.ZERO,t.get_size()),c)
func log_texture_rect_region(t,r,s,c=Color.WHITE):commands.append(["image",pic(t),rr(r),rr(s),col(c)])
func log_colored_polygon(p,c,uv=[],t=null):commands.append(["poly",pathlist(p),col(c),pathlist(uv),pic(t) if t else ""])
func log_polygon(p,c):commands.append(["grad",pathlist(p),col(c[0]),col(c[2]),c[0]!=c[1]])
func log_string(f,p,s,_a,_w,n,c):
 var font="title" if f==title else ("display" if f==display else ("bold" if f==bold else "body"))
 commands.append(["text",xy(p),s,n,col(c),font,f.get_string_size(s,_a,-1,n).x])
func log_dashed_line(p,q,c,w,d):commands.append(["dash",pathlist([p,q]),col(c),w,d])
func log_string_outline(_f,_p,_s,_a,_w,_n,_size,_c):pass
func log_multiline_string(f,p,s,a,w,n,limit,c,flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND):
 for line in [s]:
  log_string(f,p,line,a,w,n,c)
