import subprocess,pathlib,os,sys,concurrent.futures
def game(index):
 name=sys.argv[1]+index
 folder=pathlib.Path('.tmp/pace')/name
 folder.mkdir(exist_ok=True)
 with open(folder/'log','w') as log:
  r=subprocess.run(['/Applications/Godot-4.7.2.app/Contents/MacOS/Godot','--headless','--script','balance.gd','--','pace',index[:-1],index[-1]],env=dict(os.environ,HOME=str(folder.resolve())),stdout=log,stderr=subprocess.STDOUT)
  print(name,r.returncode,flush=True)
with concurrent.futures.ThreadPoolExecutor(6) as pool:list(pool.map(game,sys.argv[2:]))
