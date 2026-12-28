import json,numpy as np,sys,struct
from pathlib import Path
for name in sys.argv[1:]:
 f=Path('art/champions')/name
 buf=f.with_suffix('.glb').read_bytes()
 l=struct.unpack_from('<I',buf,12)[0];doc=json.loads(buf[20:20+l]);p=doc['meshes'][0]['primitives'][0]
 def view(i):
  v=doc['bufferViews'][i];start=l+28+v.get('byteOffset',0);return buf[start:start+v['byteLength']]
 def read(i):
  a=doc['accessors'][i]
  return np.frombuffer(view(a['bufferView']),{5126:'f',5125:'I',5123:'H'}[a['componentType']],offset=a.get('byteOffset',0)).reshape(a['count'],-1)
 mat=doc['materials'][p['material']];mr=mat['pbrMetallicRoughness']
 for k,t in zip(['dye','tooling','finish'],[mr['baseColorTexture'],mat['normalTexture'],mr['metallicRoughnessTexture']]):
  im=doc['images'][doc['textures'][t['index']]['source']]
  Path('.tmp/cast-review/'+name+k+'.bin').write_bytes(view(im['bufferView']))
 data=[read(p['attributes'][k]) for k in ['POSITION','NORMAL','TEXCOORD_0','TANGENT']]
 shade=np.frombuffer(f.with_suffix('.shade').read_bytes(),dtype='B',offset=12,count=len(data[0]))[:,None]/255.
 np.hstack(data+[shade]).astype('f').tofile('.tmp/cast-review/'+name+'.bin')
 read(p['indices']).astype('I').tofile('.tmp/cast-review/'+name+'ix.bin')
