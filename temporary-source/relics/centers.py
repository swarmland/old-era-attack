exec(open('.tmp/relics/inspect_glb.py').read().split(' for i,k')[0].replace(' print(path',' # print(path'))
 for x0 in np.arange(-.9,1,.1):
  q=p[np.abs(p[:,0 if 'arc' in str(path) else 1]-x0)<.05]
  if len(q):print(round(x0,1),np.round((q.min(0)+q.max(0))*.5,3),np.round(np.ptp(q,0),3))
