import numpy as np, json,struct,pathlib
for path in pathlib.Path('.tmp/relics').glob('*.glb'):
 d=path.read_bytes()
 n=struct.unpack_from('<I',d,12)[0]
 j=json.loads(d[20:20+n])
 print(path,j['nodes'][:2],j['meshes'][0]['primitives'][0],j['materials'][0],[(m.get('mimeType'),m.get('bufferView')) for m in j['images']])
 a=j['accessors'][j['meshes'][0]['primitives'][0]['attributes']['POSITION']]
 print(a)
 v=j['bufferViews'][a['bufferView']]
 p=np.frombuffer(d,dtype='<f4',count=3*a['count'],offset=28+n+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,3)
 for i,k in [(0,1),(2,1),(0,2)]:
  x=p[:,i]; y=p[:,k]; scale=max(np.ptp(x)/66,np.ptp(y)/14)
  mat=np.zeros((15,67),bool);mat[((y.max()-y)/scale).astype(int),((x-x.min())/scale).astype(int)]=1
  print(i,k); print('\n'.join(''.join('#' if b else ' ' for b in r).rstrip() for r in mat if r.any()))
