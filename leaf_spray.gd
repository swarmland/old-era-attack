extends RefCounted

# One mipmapped branch mask for every canopy. Red is coverage and green
# holds leaf brightness. Build the veins in the same space as the stems.
static func stroke(im,a,b,width,tone,blade=false):
 var d=b-a
 var axis=d.normalized()
 var side=axis.orthogonal()
 var length=d.length()
 for j in range(ceili(length)+1):
  var t=float(j)/length
  var w=width
  if blade: w*=pow(maxf(0.,sin(t*PI)),.75)*(.8+.2*cos(t*PI))*(1.+.12*sin(t*29.))
  var mid=a+axis*j+side*(w*.24)
  for k in range(-int(w),int(w)+1):
   var p=Vector2i(mid+side*k)
   if p.x<1 or p.x>254 or p.y<1 or p.y>254: continue
   var val=tone
   if blade: val+=.09*signf(k)+.13*t+(.11 if k==0 else 0.)
   im.set_pixelv(p,Color(1.,val,0.))

static func make():
 var im=Image.create(256,256,false,Image.FORMAT_RG8)
 var random=RandomNumberGenerator.new()
 random.seed=128
 var root=Vector2(128,1)
 stroke(im,root,Vector2(128,226),1.6,.25)
 for j in 11:
  var side=1 if j%2 else -1
  var a=root+Vector2(0,15+j*18)
  var b=a+Vector2(side*(87.-j*4.+random.randf_range(-8,8)),random.randf_range(35,60))
  if j==10: b=Vector2(130,229)
  stroke(im,a,b,1.,.29)
  for k in 8:
   var base=a.lerp(b,.13+.105*k)
   var dir=a.direction_to(b).rotated((1 if k%2 else -1)*random.randf_range(.62,1.25))
   var end=base+dir*random.randf_range(22,36)
   stroke(im,base,end,random.randf_range(5,11),random.randf_range(.49,.74),true)
 im.generate_mipmaps()
 return ImageTexture.create_from_image(im)

static func fir():
 var im=Image.create(256,256,false,Image.FORMAT_RG8)
 var rng=RandomNumberGenerator.new()
 rng.seed=100
 stroke(im,Vector2(128,0),Vector2(128,251),3.,.29)
 for j in 70:
  var side=-1 if j%2 else 1
  var t=j/70.
  var a=Vector2(128,22+j*3.19)
  var width=pow(1.-t,.79)*rng.randf_range(39,106)
  var b=a+Vector2(width*side,rng.randf_range(-.25,.066)*width)
  var value=rng.randf_range(.31,.79)
  stroke(im,a,b,2.,value)
  for k in 10:
   var stem=a.lerp(b,k/10.)
   var tip=stem+Vector2(side*rng.randf_range(2.,11.),rng.randf_range(4.,17.)*(1.-.47*t))
   stroke(im,stem,tip,rng.randf_range(2,5),value,true)
 im.generate_mipmaps()
 return ImageTexture.create_from_image(im)
