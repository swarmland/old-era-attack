import struct,json
for n in ['guard','vanguard','warden','king','sun_knight','stonewarden']:
 f=open('art/champions/'+n+'.glb','rb');f.seek(12);d=json.loads(f.read(struct.unpack('<II',f.read(8))[0])); f.read(8); data=f.read()
 def read(i,fmt):
  a=d['accessors'][i]; start=d['bufferViews'][a['bufferView']].get('byteOffset',0)+a.get('byteOffset',0)
  return list(struct.iter_unpack(fmt,data[start:start+a['count']*struct.calcsize(fmt)]))
 print(n)
 for j,m in zip(d['skins'][0]['joints'],read(d['skins'][0]['inverseBindMatrices'],'16f')):
  name=d['nodes'][j]['name'].split(':')[-1]
  if name in ['Head','HeadTop_End','Neck','Spine2']:print(name,[round(-sum(m[4*axis+k]*m[12+k] for k in range(3)),3) for axis in range(3)])
 pos=read(0,'fff')
 for i in range(31,42):
  pts=[(x,z) for x,y,z in pos if i*.05<=y<(i+1)*.05 and abs(x)<.31]
  if pts:print(round(i*.05,2),*[round(op(a),2) for a in zip(*pts) for op in (min,max)])
