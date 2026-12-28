from pathlib import Path
p=Path('world.gd')
s=p.read_text()
a=s.index('# All palettes share')
s=s[:a]+'''# Split a broadleaf spray into a leading shoot and a shorter lateral
# shoot, both attached to the same twig. Keep the distant meshes small.
func fork_leaves(points,faces):
 var extra=[]
 for tri in faces:
  if tri[4]!=4 or tri[5]!=0 or tri[6]!=1 or tri[7]!=2: continue
  var base=int(tri[1])
  var root=(points[base]+points[base+1])*.5
  var tip=(points[base+2]+points[base+3])*.5
  var wing=(points[base+3]-points[base+2])*.5
  var axis=(tip-root).normalized()
  var seed=sin(base*2.39996)
  var side=1. if seed>0. else -1.
  var spread=wing.rotated(axis,.42*seed)*.69
  var lead=tip-wing*side*.27
  points[base]=root+spread*.43
  points[base+1]=root-spread*.43
  points[base+2]=lead-spread
  points[base+3]=lead+spread
  var origin=points.size()
  var across=wing.rotated(axis,side*(.74+.46*absf(seed)))*.64
  var end=root+(tip-root)*(.58+.19*cos(base*.76))+wing*side*.87
  end.y-=.09+.12*seed
  points.append(root+across*.38)
  points.append(root-across*.38)
  points.append(end-across)
  points.append(end+across)
  extra.append([tri[0],origin,origin+1,origin+2,4,0,1,2])
  extra.append([tri[0],origin,origin+2,origin+3,4,0,2,3])
 faces.append_array(extra)

'''+s[a:]
s=s.replace(' var parts={}\n for tri in data[1]:',''' var source_faces=data[1]
 var hardwood=k in ["tree","maple","coppice","copper"]
 if hardwood:
  source_faces=source_faces.duplicate()
  fork_leaves(points,source_faces)
 var parts={}
 for tri in source_faces:''')
s=s.replace('if flags==0 and (k=="dragon" or playable','if flags==0 and (hardwood or k=="dragon" or playable')
s=s.replace('   arrays[Mesh.ARRAY_TEX_UV]=tex\n','   arrays[Mesh.ARRAY_NORMAL]=normals\n   arrays[Mesh.ARRAY_TEX_UV]=tex\n')
p.write_text(s)
p=Path('canopy.gdshader')
s=p.read_text().replace('float flutter=max(UV.y,0.)*.041*gust*sin(wind*3.6+VERTEX.z*3.);','float flutter=max(UV.y,0.)*.029*gust*sin(wind*3.6+VERTEX.z*4.2+VERTEX.y*2.1);').replace('float cutoff=mix(.446,.56,near_cut);','float cutoff=mix(.414,.505,near_cut);')
s=s.replace('NORMAL=normalize(NORMAL+.51*up+.42*spray_axis+lit_side*(.38+.22*near_cut));','NORMAL=normalize(NORMAL+.39*up+.56*spray_axis+lit_side*(.27+.12*near_cut));')
p.write_text(s)
