from concurrent.futures import ThreadPoolExecutor
import subprocess,pathlib,sys
P=pathlib.Path
def run(f):
 args=['/Applications/Godot-4.7.2.app/Contents/MacOS/Godot','--headless','--script',f.name]
 if f.name=='test.gd':args+=['--','full']
 log=P('.tmp/tune/final',f.stem+'.log')
 with log.open('w') as out:
  r=subprocess.run(args,stdout=out,stderr=subprocess.STDOUT,timeout=600)
 data=log.read_text().splitlines()
 count=sum(x.startswith('PASS ') for x in data)
 failed=r.returncode or not count or any(('SCRIPT ERROR:' in x or 'SHADER ERROR:' in x or x.startswith('ERROR:')) for x in data)
 print('FAIL' if failed else 'PASS',f,count,flush=True)
 return count,bool(failed)
with ThreadPoolExecutor(3) as pool:
 suites=sorted(P('.').glob('test*.gd'),key=lambda f:(f.name not in ['test.gd','test_comms.gd','test_bots.gd'],f.name))
 results=list(pool.map(run,suites))
errors=sum(e for n,e in results)
print(len(results),'suites',sum(n for n,e in results),'passed checks',errors,'failed suites')
sys.exit(bool(errors))
