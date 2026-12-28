import pathlib,subprocess,concurrent.futures,os,sys
root=pathlib.Path.cwd()
base=root/'.tmp/pace'
def run(case):
 name,points,wake,idx=case.split(',')
 home=base/(name+idx)
 home.mkdir(exist_ok=True)
 for file in [root/'project.godot',*root.glob('*.gd')]:
  s=file.read_text()
  if file.name=='stronghold.gd':s=s.replace('RESEARCH=3060.',f'RESEARCH={points}.')
  if file.name=='dragon.gd':s=s.replace('WAKE=34.*60.+30.',f'WAKE={wake}.')
  if file.name=='balance.gd':
   s=s.replace('for step in 54000:', 'for step in 90000:').replace('  m.tick(.05)','  if step%2400==0: print("AT ",int(m.clock)," ",m.u.size()," ",m.navigation.searches," ",[m.crowns[0].fort.study,m.crowns[1].fort.study]," ",[m.crowns[0].fort.supply,m.crowns[1].fort.supply]," ",[m.crowns[0].fort.held,m.crowns[1].fort.held]," ",[m.Fort.levels(m,0),m.Fort.levels(m,1)])\n  m.tick(.05)').replace('for side in sides: play(i,side)','play(i,int(args[1]))')
  (home/file.name).write_text(s)
 with open(home/'log','w') as log:
  subprocess.run(['/Applications/Godot-4.7.2.app/Contents/MacOS/Godot','--headless','--script','balance.gd','--',idx[:-1],idx[-1]],cwd=home,stdout=log,stderr=subprocess.STDOUT,env=dict(os.environ,HOME=str(home)))
with concurrent.futures.ThreadPoolExecutor(12) as pool:list(pool.map(run,sys.argv[1:]))
