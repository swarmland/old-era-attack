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
 for x0 in np.arange(-.9,1,.1):
  q=p[np.abs(p[:,0 if 'arc' in str(path) else 1]-x0)<.05]
  if len(q):print(round(x0,1),np.round((q.min(0)+q.max(0))*.5,3),np.round(np.ptp(q,0),3))
