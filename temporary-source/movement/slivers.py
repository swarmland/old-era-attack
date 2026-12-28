from edit import edit
edit("hud_canvas.gd",('func bar(x,y,w,h,value,c):','''# A positive subpixel sliver can round both corners to the same
# screen coordinate. Reserve one pixel until the bar is actually empty.
static func bar_width(w,value):
 if w<=0. or not is_finite(value) or value<=0.: return 0.
 return minf(w,maxf(1.,w*value))

func bar(x,y,w,h,value,c):'''),(' var fill=w*clampf(value,0,1)',' var fill=bar_width(w,value)'))
edit('test_graphics.gd',('func check_hud(g):\n var h=g.hud','''func check_hud(g):
 var h=g.hud
 check(h.bar_width(65.,.00000001)==1. and h.bar_width(42.,0.)==0.,"Near-empty health stays visible without a degenerate polygon")
 check(h.bar_width(65.,.5)==32.5 and h.bar_width(42.,1.5)==42.,"Health fills preserve fractional widths and cap at the frame")'''))
