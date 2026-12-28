from pathlib import Path
def edit(file,a,b):
 p=Path(file)
 s=p.read_text()
 assert s.count(a)==1,a
 p.write_text(s.replace(a,b))
edit('gait.gd','champion_rig.mount(world,self,key)','champion_rig.mount(world,self,key,id)')
edit('champion.gd','func mount(world,actor,model_key):','func mount(world,actor,model_key,identity=0):')
edit('champion.gd','  dress(world,team,steed.body,"horse")','  dress(world,team,steed.body,"horse",1+posmod(hash(identity),5))')
edit('champion.gd','func dress(world,team,target,model):','''# Shared finishes for bay, seal brown, sorrel, grey and dun.
# Stable unit identities keep the same coat after visibility changes.
const COATS=[Vector3.ZERO,Vector3(1.,1.,1.),Vector3(.39,.43,.54),
 Vector3(1.37,.83,.6),Vector3(1.66,1.67,1.72),Vector3(1.65,1.39,.96)]

func dress(world,team,target,model,coat=0):''')
edit('champion.gd','  var key=source.get_instance_id()*2+team','  var key=Vector3i(source.get_instance_id() & 0xffffffff,team,coat)')
edit('champion.gd','   world.champion_materials[key]=finish(world,team,source,model)','''   var fresh=finish(world,team,source,model)
   if coat: fresh.set_shader_parameter("coat",COATS[coat])
   world.champion_materials[key]=fresh''')
edit('champion.gd','Vector3i(source.get_instance_id() & 0xffffffff,team,coat)','[source.get_instance_id(),team,coat]')
edit('cast_shading.gd','  if Profiles.LIVERY.has(model):','''  if model=="horse":
   # Protect the saddle and tack in rest coordinates. Encode a broken
   # edge for socks on the two diagonal legs in the spare blue channel.
   var positions=arrays[Mesh.ARRAY_VERTEX]
   for j in size:
    var p=positions[j]
    var tack=smoothstep(.83,1.03,p.y)*(1.-smoothstep(.42,.56,absf(p.z+.094)))
    colors[j].g=1.-tack
    var edge=(.28 if p.z>0. else .39)+.02*sin(p.x*45.+p.z*36.)
    colors[j].b=1.-smoothstep(edge-.04,edge+.04,p.y) if p.x*p.z>0. and absf(p.z)<.94 and p.y>.105 else 0.
  elif Profiles.LIVERY.has(model):''')
edit('champion.gdshader','uniform bool ember;','uniform bool ember;\nuniform vec3 coat=vec3(0.);')
edit('champion.gdshader',' float pixel=length(fwidth(UV2));',''' if(coat.r>0.){
  float chestnut=smoothstep(.08,.36,(pigment.r-pigment.b)/max(.025,pigment.r));
  float fur=COLOR.g*chestnut*(1.-metal)*(1.-textile);
  float pale=step(1.5,coat.r);
  vec3 hair=mix(pigment,value*vec3(1.14,1.06,1.),pale*.94)*coat;
  paint=mix(paint,hair,fur);
  vec3 cream=vec3(1.,.94,.84)*(.24+value*.91);
  paint=mix(paint,cream,COLOR.b*step(1.26,coat.r)*(1.-metal)*.8);
 }
 float pixel=length(fwidth(UV2));''')
edit('test_champion.gd',' var actors=[]',''' var finishes={}
 for id in 15:
  var rider=world.Gait.new()
  world.add_child(rider)
  rider.assemble(world,"cavalry0",id)
  var finish=rider.champion_rig.steed.body.get_active_material(0)
  var coat=finish.get_shader_parameter("coat")
  if finishes.has(coat): check(finish==finishes[coat],"Repeated coats share their material")
  finishes[coat]=finish
  rider.free()
 check(finishes.size()==5,"Mounted units vary within the same team")
 var actors=[]''')
