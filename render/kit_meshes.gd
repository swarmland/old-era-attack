extends RefCounted
const Architecture=preload("res://render/architecture.gd")
const Veyra=preload("res://render/veyra.gd")

# Builds the coloured runtime meshes for one Blender kit model. All palette
# variants share geometry and are stored in the world's kit dictionary.
const COLORS = [Color("156981"),Color("982e31"),Color("794890")]
const FIGHTERS=["warrior","sun_knight","stonewarden","reaver"]
const MAGES=["wizard","archon","geomancer","stormbinder"]
const REALMS=["shooter","king","palace","soldier","archer","cavalry","villager","scout","tower","armory","academy","stable","siege"]
const PALETTES=[
 {},
 {"e5cc9f":"cfddad","c3afa0":"a6b88b","d2c2ac":"c6d7ab","dfcbb2":"dce4bd","ffb733":"94f4ac","bc743a":"418960","30344b":"253e38","46526a":"426a55","8ea5b6":"96c795"},
 {"e5cc9f":"887672","c3afa0":"645661","d2c2ac":"7b6b6c","dfcbb2":"94807a","ffb733":"ff903d",
  "bc743a":"b6542c","fff0c6":"dda366","30344b":"382c39","46526a":"604451","8ea5b6":"ce834d"},
 {"ffb733":"c478fc","bc743a":"824589","46526a":"473253","8ea5b6":"a7ba86","1e2a40":"282036"}]
# Average adjacent faces at curved edges, keeping sharp corners and caps crisp.
static func smooth_edges(faces,normals,threshold):
 var adjacent={}
 var indices=PackedInt32Array()
 for tri in faces:
  for corner in [1,3,2]:
   var idx=int(tri[corner])
   if not adjacent.has(idx): adjacent[idx]=[]
   adjacent[idx].append(normals[indices.size()])
   indices.append(idx)
 for i in indices.size():
  var n=normals[i]
  var total=Vector3.ZERO
  for other in adjacent[indices[i]]:
   if n.dot(other)>threshold: total+=other
  if total.length_squared()>.001: normals[i]=total.normalized()

# Store surface type in unused vertex alpha before applying faction palettes.
# Negative UV2.y selects a wardrobe swatch or a face atlas quadrant.
# Four rows of the court atlas. Keep fallback pigments for distant formations.
const COURT=["154251","f3ddb4","504541","503a32","354325","1f324f","784933","273f59",
 "772530","e0d4bc","235562","364863","787573","cc9756","70432e","585558"]
const CRESTS={"warrior":0,"sun_knight":1,"stonewarden":2,"reaver":3,
 "wizard":4,"archon":5,"geomancer":6,"stormbinder":7,"king":8,"shooter":11,"tidecaller":7}
const WARDROBE={
 "757471":-1., "team":-2., "741f29":-2., "623a31":-3., "845035":-3.,
 "75818a":-4., "46526a":-4., "8ea5b6":-4., "576473":-4., "bc743a":-4., "ffb733":-4.,
 "bd8462":-5., "cf996f":-6., "a26b4d":-7., "79814f":-8.
}

static func surface_type(k,key):
 if key in ["757471","75818a"]: return .8
 if (k in FIGHTERS or k in ["king","archer","scout","shooter"]) and WARDROBE.get(key,0.)<=-5.:
  return .961
 if (k in ["king","tidecaller"] or k in MAGES or k in FIGHTERS) and key in ["452a21","d3bda4","274140","161418","f8eccd"]: return .77
 if k in ["king","villager","tidecaller","archer","scout"] or k in MAGES or k in FIGHTERS:
  if key in ["bd8462","cf996f","a26b4d","79814f"]: return .97
  if key in ["948776","a18a54","713c24","393133","755242","c6a968","5c3724"]: return .84
 if (k in MAGES or k=="tidecaller") and key in ["a8fff5","ceff8b","ffd77e","f4aaff"]: return .73
 if k=="shooter" and key in ["77ffdf","5fded6"]: return .73
 if k in ["cavalry","scout"] and key in ["714132","49332d","2d2525"]: return .84
 if k.begins_with("scaffold") and key not in ["353534","a99385"]: return .6
 if k=="wall": return 0.
 if (k=="tower" and key in ["fff0c6","46526a"]) or (k=="palace" and key=="fff0c6"): return .4
 if k=="farm":
  if key=="bd6134": return .66
  if key=="79462a": return .03
  if key=="326c74": return .1
 if k=="hoard" and key in ["be691b","ffdd67","de8c1c","ffbc38"]: return .2
 if k=="dragon": return Veyra.SURFACES.get(key,1.)
 if key in ["534f4a","68524a","824a36","304654","3b5261","425866","344959","3c5463"] or Architecture.ROOFS.values().has(key): return .66
 # Reserve separate stone finishes for wall caps and bridge paving.
 if k in ["curtain","bridge"]:
  var trim="fff0c6" if k=="curtain" else "c3afa0"
  if key==trim or key in ["a99385","ab9689","d2c2ac","e5cc9f"]:
   return .415 if k=="curtain" else .45
 if key in ["ffbb56","ffea85"]: return .925 if k in Architecture.BUILDINGS else .94
 if key=="ffe965": return .9
 if key in ["ffb733","bc743a","ffe6a4","ffda54","ed9429"]: return .2
 if k=="golem": return .045
 # Tag only the spring rim for the damp stone finish.
 if k=="water" and key!="39d5de":
  return .063 if key in ["746d61","67665a","576152"] else 0.
 if k in ["crags","mountain","gold"]: return 0.
 if key=="39d5de": return .114
 if key=="623a31" and k!="bridge": return 1.
 if key in ["e5cc9f","a99385","d2c2ac","dfcbb2","c3afa0","ab9689"]:
  return .38 if key=="e5cc9f" and k in Architecture.HALLS else .4
 if key in ["864734","623a31","544038"]: return .6
 if key in ["353534","46526a","8ea5b6","30344b","576473"]: return .8
 return 1.

# Pairs of triangles join successive cross-sections of limbs and
# roots. Average the rails around each ring to remove its taper
# from the grain direction. Negative U distinguishes wood from leaves.
static func bark_axes(points,faces):
 var axes={}
 for i in range(faces.size()-1):
  var a=faces[i]
  if a[4]!=0: continue
  var b=faces[i+1]
  var span=int(a[2]-a[1])
  # The continuous trunk uses one vertical projection across all
  # rings. Only the smaller, independent limb segments need an axis.
  if span not in [4,6] or b[4]!=0 or a[1]!=b[1] or a[3]!=b[2] or a[3]-b[3]!=span: continue
  var origin=int(a[1])
  if axes.has(origin): continue
  if origin+span*2>points.size(): continue
  var axis=Vector3.ZERO
  for j in span: axis+=points[origin+j+span]-points[origin+j]
  axis=axis.normalized()
  if axis.y<0.: axis=-axis
  var grain=Vector2(-3.+axis.x,axis.z-1.)
  for j in span: axes[origin+j]=grain
 return axes

# Split a broadleaf spray into a leading shoot and a shorter lateral
# shoot, both attached to the same twig. Keep the distant meshes small.
static func fork_leaves(points,faces):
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
  var spread=wing.rotated(axis,.61*seed)*.84
  # Lift sunward shoots and let longer lateral branches droop.
  # Twist the tips independently to break the flat card silhouette.
  var lift=sin(base*.711)
  # Keep the leading shoot proportional to its supporting twig.
  # A fixed extension made the shortest sprays into narrow spikes.
  var lead=root+(tip-root)*(.94+.16*lift)-wing*side*.48
  lead.y+=.19*lift+.035
  # Align each pair of edges across its own stem. A lateral shoot can
  # turn almost parallel to the old wing, collapsing its leaves to a line.
  # Keep the silhouette irregular without paying for broad overlapping
  # sheets throughout the crown. Shorten the stem with the leaf span.
  # A heavy lateral hangs below the twig. Short upright leaders fill
  # the spaces between the larger fans without another layer of cards.
  var exposure=smoothstep(2.6,5.8,root.y)
  var outward=Vector3(root.x,0.,root.z).normalized()
  var droop=(.5+.5*sin(base*.376))*(1.-.73*exposure)
  lead+=outward*(.055+.105*droop)-Vector3.UP*(.23*droop)
  var size=.86+.14*sin(base*1.317)
  lead=root.lerp(lead,size)
  spread*=size*.94
  var stem=root.direction_to(lead)
  # Bound the span against the new stem after bending. A downward
  # turn can shorten a shoot almost to its own width.
  # Long stems would stretch the scanned leaves into thin ribbons.
  # Let the terminal shoots spread apart instead of stretching the tips.
  lead=root+(lead-root).limit_length(.79)
  var length=root.distance_to(lead)
  spread=spread.slide(stem).normalized()*clampf(spread.length(),.34*length,.66*length)
  var fan=spread.rotated(stem,.32*lift)
  points[base]=root+spread*.69
  points[base+1]=root-spread*.69
  points[base+2]=lead-fan
  points[base+3]=lead+fan
  var origin=points.size()
  var across=wing.rotated(axis,side*(.87+.48*absf(seed)))*.77
  var end=root+(tip-root)*(.62+.22*cos(base*.76))+wing*side*1.09
  end.y-=.08+.19*seed+.12*lift
  end+=outward*(.11+.17*droop)-Vector3.UP*(.27*droop)
  size=.86+.14*cos(base*1.167)
  end=root.lerp(end,size)
  across*=size
  stem=root.direction_to(end)
  end=root+(end-root).limit_length(.68)
  length=root.distance_to(end)
  across=across.slide(stem).normalized()*clampf(across.length(),.34*length,.66*length)
  points.append(root+across*.63)
  points.append(root-across*.63)
  across=across.rotated(stem,-.29*seed)
  points.append(end-across)
  points.append(end+across)
  extra.append([tri[0],origin,origin+1,origin+2,4,0,1,2])
  extra.append([tri[0],origin,origin+2,origin+3,4,0,2,3])
 faces.append_array(extra)

# All palettes share geometry. Split the body and leg pivots and calculate
# face normals once per Blender model, then only recolor each variant.
static func build(kit,k,data,material):
 if k=="bridge": Architecture.wear_bridge(data)
 if k in Architecture.BUILDINGS:
  data=Architecture.new().finish(k,data)
 # Keep the same runtime key for both palette-only and sculpted lineages.
 var first_variant=0
 if k.ends_with("_elf") or k.ends_with("_dwarf"):
  first_variant=2 if k.ends_with("_elf") else 4
  k=k.get_slice("_",0)
 var points=PackedVector3Array()
 for v in data[0]: points.append(Vector3(v[0],v[1],v[2]))
 # Open the silhouette by varying the length and spread of each spray.
 # The two lower corners stay fixed to the twig. Every triangle that
 # shares a tip gets exactly the same position before normal generation.
 if k in ["tree","maple","grove","autumn","coppice","copper"]:
  for tri in data[1]:
   if tri[4]!=4 or tri[5]!=0 or tri[6]!=1 or tri[7]!=2: continue
   var base=int(tri[1])
   var root=(points[base]+points[base+1])*.5
   var tip=(points[base+2]+points[base+3])*.5
   var wing=(points[base+3]-points[base+2])*.5
   var seed=sin(base*2.39996)
   var growth=.88+.32*seed
   var bough=(tip-root)*growth
   var spread=.72+.17*cos(base*1.543)
   var reach=Vector3(root.x,0.,root.z).normalized()
   tip=root+bough+reach*(.067+.159*seed)-Vector3.UP*.096*growth*growth
   points[base+2]=tip-wing*spread
   points[base+3]=tip+wing*spread
 var source_faces=data[1]
 var hardwood=k in ["tree","maple","coppice","copper"]
 if hardwood:
  source_faces=source_faces.duplicate()
  fork_leaves(points,source_faces)
 var parts={}
 for tri in source_faces:
  # Replace the decorative spire above the watch platform with an open parapet.
  if k=="tower":
   var lip=preload("res://sim/garrison.gd").DECK-.101
   if points[int(tri[1])].y>=lip and points[int(tri[2])].y>=lip and points[int(tri[3])].y>=lip: continue
  var part=0 if int(tri[4]) in [3,4] else int(tri[4])
  if not parts.has(part): parts[part]=[]
  parts[part].append(tri)
 var neutral=k.begins_with("scaffold") or k in ["tree","maple","peak","mountain","gold","water","wall",
  "bridge","grove","autumn","coppice","copper","cottage","guildhall","curtain","belfry","dragon","crags","hoard","grain","wheat"]
 var variants=6 if k in REALMS else (2 if k in FIGHTERS or (k in MAGES and k!="archon") else 3)
 if k in ["king","shooter"]: variants=2
 if k in ["warden","tidecaller"]:
  variants=1
  first_variant=2
 if neutral: variants=1
 var playable=k in FIGHTERS or k in MAGES or k in ["king","shooter","tidecaller"]
 var dressed=playable or k in ["guard","warden","villager","soldier","archer","scout","cavalry"]
 var fabrics=WARDROBE.duplicate()
 if dressed:
  for i in COURT.size(): fabrics[COURT[i]]=-10.-i
  fabrics["623a31"]=-24.
  fabrics["75818a"]=-22.
  fabrics["46526a"]=-22.
  if k=="warden": fabrics["46526a"]=-23.
  if k=="shooter": fabrics["30404a"]=-13.
  if k=="warden": fabrics["787573"]=-23.
  if k=="tidecaller": fabrics["team"]=-20.
 for part in parts:
  var verts=PackedVector3Array()
  var normals=PackedVector3Array()
  var faces=parts[part]
  for tri in faces:
   var a=points[int(tri[1])]
   var b=points[int(tri[2])]
   var c=points[int(tri[3])]
   var normal=(b-a).cross(c-a).normalized()
   verts.append(a)
   verts.append(c)
   verts.append(b)
   for j in 3: normals.append(normal)
  var tree=k in ["tree","maple","grove","autumn","coppice","copper","treant"]
  if k=="mountain": smooth_edges(faces,normals,.86)
  elif k!="peak": smooth_edges(faces,normals,.18 if tree or (part==8 and playable) else .61)
  var arrays=[]
  arrays.resize(Mesh.ARRAY_MAX)
  arrays[Mesh.ARRAY_VERTEX]=verts
  arrays[Mesh.ARRAY_NORMAL]=normals
  # UV2 holds local occlusion and the crop wind mask. Preserve UV for cloth.
  if data.size()>2 or k=="wheat" or dressed:
   var environment=PackedVector2Array()
   for tri in faces:
    var channel=fabrics.get(tri[0],0.) if dressed else float(k=="wheat")
    if tri[4]==3 and CRESTS.has(k) and tri[0] in ["team","30404a"]:
     channel=-10.-CRESTS[k]
    for corner in [1,3,2]:
     var shadow=data[2][int(tri[corner])]/255. if data.size()>2 else 0.
     if k=="dragon":
      # +1 torso, 0 wings, -1 skull, -2 jaw, -3 flexible mouth corners.
      channel=1. if part==0 else (-1. if part==8 else (-2. if part==9 else 0.))
      if tri[0]==Veyra.CORNER: channel=-3.
     environment.append(Vector2(shadow,channel))
   arrays[Mesh.ARRAY_TEX_UV2]=environment
  var flags=0
  if k=="dragon" and abs(part)==7:
   # Upload the sculpted rest pose once. Keep the flight coordinates
   # in VERTEX for skin mapping and share the buffers with the brood.
   var folded=PackedVector3Array()
   var resting_normals=PackedVector3Array()
   for tri in faces:
    for corner in [1,3,2]:
     var point=data[4][int(tri[corner])-int(data[3])]
     folded.append(Vector3(point[0],point[1],point[2]))
    var index=folded.size()-3
    var edge=folded[index+2]-folded[index]
    var normal=edge.cross(folded[index+1]-folded[index]).normalized()
    for j in 3: resting_normals.append(normal)
   smooth_edges(faces,resting_normals,.61)
   arrays[Mesh.ARRAY_CUSTOM0]=folded.to_byte_array().to_float32_array()
   arrays[Mesh.ARRAY_CUSTOM1]=resting_normals.to_byte_array().to_float32_array()
   flags=(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
  if tree:
   # The same material draws ivy and living guardians. Only woodland
   # trees should inherit the asymmetry of the trunk and its branches.
   if k!="treant":
    var canopy_mask=PackedVector2Array()
    canopy_mask.resize(verts.size())
    canopy_mask.fill(Vector2.DOWN)
    arrays[Mesh.ARRAY_TEX_UV2]=canopy_mask
   var grain=bark_axes(points,faces) if k!="treant" else {}
   var tex=PackedVector2Array()
   var corners=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
   for tri in faces:
    for j in [5,7,6]:
     if tri[4]==4:
      var pt=verts[tex.size()]
      normals[tex.size()]=Vector3(pt.x*.52,.65+(pt.y-4.)*.29,pt.z*.52).normalized()
      tex.append(corners[int(tri[j])])
     else: tex.append(grain.get(int(tri[1]),Vector2(-1,-1)))
   arrays[Mesh.ARRAY_NORMAL]=normals
   arrays[Mesh.ARRAY_TEX_UV]=tex
  if k in Architecture.HALLS or k=="palace" or k.begins_with("scaffold"):
   var banner_uv=PackedVector2Array()
   for tri in faces:
    # Reserve -1 for wall pennants. Roof cloth already carries its
    # own wind coordinates below -1.5. Both go up after construction.
    var hanging=k in Architecture.HALLS and tri[0] in ["team","ffb733","bc743a"]
    for j in [1,3,2]:
     var point=data[0][int(tri[j])]
     banner_uv.append(point[3] if point.size()==4 else (Vector2.LEFT if hanging else Vector2.ZERO))
   arrays[Mesh.ARRAY_TEX_UV]=banner_uv
  if part==0 and parts.has(2):
   var cloth=PackedVector2Array()
   for tri in faces:
    var mark=Vector2.RIGHT if tri[4]==3 else Vector2.ZERO
    if playable and mark==Vector2.ZERO:
     for j in 3:
      var height=verts[cloth.size()].y
      cloth.append(Vector2(0.,1.-smoothstep(.18,.96,height)))
    else:
     for j in 3: cloth.append(mark)
   arrays[Mesh.ARRAY_TEX_UV]=cloth
  for variant in range(first_variant,first_variant+variants):
   var team=variant%2 if k in REALMS else variant
   var race=int(variant/2) if k in REALMS else 0
   if k in FIGHTERS: race=FIGHTERS.find(k)
   if k in MAGES: race=MAGES.find(k)
   var palette={"team":COLORS[team]}
   if k=="tidecaller": palette.team=Color("228991")
   if k=="warden": palette.team=Color("184655")
   var colors=PackedColorArray()
   for tri in faces:
    var key=tri[0]
    if not palette.has(key):
     var pigment=Color(PALETTES[race].get(key,key))
     if key in ["304654","3b5261","425866","344959","3c5463"]:
      pigment=pigment.lerp(COLORS[team],.14)
     pigment.a=surface_type(k,key)
     palette[key]=pigment
    var tint:Color=palette[key]*(.96+.04*normals[colors.size()].y)
    tint.a=palette[key].a
    colors.append(tint)
    colors.append(tint)
    colors.append(tint)
   arrays[Mesh.ARRAY_COLOR]=colors
   var mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},flags)
   if flags==0 and (hardwood or k=="dragon" or playable or k in Architecture.BUILDINGS or k.begins_with("scaffold")):
    # Reuse matching corners within each joint without welding UV seams,
    # material changes, rig boundaries or hard edges.
    var indexed=SurfaceTool.new()
    indexed.create_from(mesh,0)
    indexed.index()
    indexed.optimize_indices_for_cache()
    mesh=indexed.commit()
   mesh.surface_set_material(0,material)
   kit[k+str(variant)+("" if part==0 else str(part))]=mesh
 if neutral:
  kit[k+"1"]=kit[k+"0"]
  kit[k+"2"]=kit[k+"0"]
