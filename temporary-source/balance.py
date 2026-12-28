p='match.gd'
s=open(p).read()
s=s[:s.index(' # After three')]+s[s.index(' if clock>=income:'):]
s=s.replace('var next_wave = 8.0','var next_wave = 8.0\nvar relief = 120.')
s=s.replace(' if clock>=next_wave:', ''' if clock>=relief:
  for t in 2:
   if has(t,"palace") and has(1-t,"palace"):
    var ram = spawn("siege",t,Vector2(-35+70*t,0))
    ram.cap=clock*4
    ram.hp=ram.cap
    ram.job=-2
  relief+=40
 if clock>=next_wave:''')
s=s.replace('  if enemy:\n   var gap','''  if a.job==-2 and has(1-a.t,"palace"):
   for b in u.values():
    if b.k=="palace" and b.t!=a.t: enemy=b
  if enemy:
   var gap''')
s=s.replace('func shoot(a):','''func blocked(a,b):
 for o in u.values():
  if o.id==a.id or o.id==b.id or not solid(o): continue
  var q = Geometry2D.get_closest_point_to_segment(o.p,a.p,b.p)
  if q.distance_to(o.p)<o.r*.9: return true
 return false

func shoot(a):''')
s=s.replace('   if score<best:\n','   if score<best and s[2]>6 and d<s[2] and blocked(a,b): continue\n   if score<best:\n')
s=s.replace('   if gap<=s[2] and a.wait<=0:', '   if gap<=s[2] and a.wait<=0 and (a.job!=-2 or not blocked(a,enemy)):')
s=s.replace('dest=enemy.p if gap>s[2] else a.p','dest=enemy.p if gap>s[2] or (a.job==-2 and blocked(a,enemy)) else a.p')
s=s.replace('   var score = d-', '   var score = d-')
s=s.replace('  if a.t<2 and not has(1-a.t,"palace")','  if a.t<2 and not has(1-a.t,"palace")')
open(p,'w').write(s)
