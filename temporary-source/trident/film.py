import subprocess as sp,os,sys,time,pathlib
wd=pathlib.Path(__file__).resolve().parent
os.chdir(wd)
for name in sys.argv[1:]:
 assert name in ['opening','finish','end','lane','battle','clash','pickup','tour','duel','army','siege','water','atlas','raid','trail']
 path=wd/(name+'.avi')
 assert not path.exists()
 print('Recording',name,flush=True)
 log=wd/(name+'.log')
 with open(log,'w') as out:
  proc=sp.Popen(['/Applications/Godot-4.7.2.app/Contents/MacOS/Godot','--path',str(wd/'game'),'--position','3200,1200','--write-movie',str(path),'--fixed-fps','30','--script',name+'.gd'],stdout=out,stderr=sp.STDOUT)
  start=time.time()
  while proc.poll() is None:
   if 'SCRIPT ERROR' in log.read_text() or time.time()-start>800 or path.exists() and path.stat().st_size>1700000000:
    proc.terminate()
    break
   time.sleep(.75)
  print(name,proc.wait(),flush=True)
