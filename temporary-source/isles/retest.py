import subprocess,glob,sys,concurrent.futures
def one(n):
 p='.tmp/isles/'+n+'.log'
 with open(p,'w') as f:
  try:subprocess.run(['/Applications/Godot-4.7.2.app/Contents/MacOS/Godot','--headless','--script',n+'.gd'],stdout=f,stderr=subprocess.STDOUT,timeout=70)
  except subprocess.TimeoutExpired:print('timeout',n,flush=True)
 errors=[x.strip() for x in open(p) if 'ERROR:' in x and 'noErr' not in x]
 print(n,errors[:3],flush=True)
with concurrent.futures.ThreadPoolExecutor(3) as e:
 list(e.map(one,sys.argv[1:] or [x[:-3] for x in sorted(glob.glob('test*.gd')) if 'comms' not in x]))
